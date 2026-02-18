import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
import '../../db_starry_brush/data.dart';
import '../../db_starry_brush/db_starry_brush_entity.dart';
class StarryCropLogic extends GetxController {
  final _db = StarryBrushDatabase();
  Rx<File?> originalImage = Rx<File?>(null);
  Rx<File?> currentImage = Rx<File?>(null);
  Rx<File?> croppedImage = Rx<File?>(null);
  final List<File> _historyStack = [];
  final imageWidth = 0.obs;
  final imageHeight = 0.obs;
  final imageSizeKB = 0.0.obs;
  final selectedRatio = '1:1'.obs;
  final isProcessing = false.obs;
  final hasChanges = false.obs;
  final hasCropped = false.obs;
  late TransformationController transformationController;
  final cropBoxLeft = 0.0.obs;
  final cropBoxTop = 0.0.obs;
  final cropBoxWidth = 0.0.obs;
  final cropBoxHeight = 0.0.obs;
  final containerWidth = 0.0.obs;
  final containerHeight = 0.0.obs;
  final imageDisplayLeft = 0.0.obs;
  final imageDisplayTop = 0.0.obs;
  final imageDisplayWidth = 0.0.obs;
  final imageDisplayHeight = 0.0.obs;
  final rotationAngle = 0.obs;
  final isFlippedH = false.obs;
  final isFlippedV = false.obs;
  bool _isInitialLoad = true;
  @override
  void onInit() {
    super.onInit();
    transformationController = TransformationController();
    final imagePath = Get.arguments as String?;
    if (imagePath != null) {
      _loadImageFromPath(imagePath);
      _isInitialLoad = false;
    }
  }
  Future<void> _loadImageFromPath(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        await _loadImage(file);
      }
    } catch (e) {
      errorToast('Failed to load image');
    }
  }
  Future<void> onSelectTap() async {
    try {
      final pickedFile = await ImagePickerHelper.pickImage();
      if (pickedFile != null) {
        await _loadImage(pickedFile);
        _isInitialLoad = false;
      } else {
        if (_isInitialLoad && originalImage.value == null) {
          errorToast('No image selected');
          Get.back();
        }
      }
    } catch (e) {
      errorToast('Failed to select image');
      if (_isInitialLoad && originalImage.value == null) {
        Get.back();
      }
    }
  }
  Future<void> _loadImage(File file) async {
    try {
      _historyStack.clear();
      hasChanges.value = false;
      hasCropped.value = false;
      rotationAngle.value = 0;
      isFlippedH.value = false;
      isFlippedV.value = false;
      croppedImage.value = null;
      originalImage.value = file;
      currentImage.value = file;
      final info = await ImageProcessor.getImageInfo(file);
      if (info != null) {
        imageWidth.value = info['width'];
        imageHeight.value = info['height'];
        imageSizeKB.value = info['sizeKB'];
      }
      successToast('Image loaded successfully');
    } catch (e) {
      errorToast('Failed to load image');
    }
  }
  void initializeCropBox(double containerW, double containerH) {
    final width = calculateFixedCropWidth();
    cropBoxWidth.value = width;
    updateCropBoxHeightForRatio();
    cropBoxLeft.value = (containerW - cropBoxWidth.value) / 2;
    cropBoxTop.value = (containerH - cropBoxHeight.value) / 2;
    _constrainCropBoxToBounds();
  }
  void updateContainerSize(double width, double height) {
    if (containerWidth.value != width || containerHeight.value != height) {
      containerWidth.value = width;
      containerHeight.value = height;
    }
  }
  void updateImageDisplayRect(Rect displayRect) {
    imageDisplayLeft.value = displayRect.left;
    imageDisplayTop.value = displayRect.top;
    imageDisplayWidth.value = displayRect.width;
    imageDisplayHeight.value = displayRect.height;
    if (cropBoxWidth.value == 0 && imageDisplayWidth.value > 0) {
      initializeCropBox(containerWidth.value, containerHeight.value);
      _centerImageVertically();
    }
  }
  void _centerImageVertically() {
    if (containerHeight.value > 0 && imageDisplayHeight.value > 0) {
      final yOffset = (containerHeight.value - imageDisplayHeight.value) / 2;
      if (yOffset > 0) {
        final matrix = Matrix4.identity()..translate(0.0, yOffset);
        transformationController.value = matrix;
      }
    }
  }
  double calculateFixedCropWidth() {
    return containerWidth.value * 0.8;
  }
  void updateCropBoxHeightForRatio() {
    final width = cropBoxWidth.value > 0
        ? cropBoxWidth.value
        : calculateFixedCropWidth();
    cropBoxWidth.value = width;
    double aspectRatio = 1.0;
    switch (selectedRatio.value) {
      case '1:1':
        aspectRatio = 1.0;
        break;
      case '2:3':
        aspectRatio = 2.0 / 3.0;
        break;
      case '3:2':
        aspectRatio = 3.0 / 2.0;
        break;
      case '3:4':
        aspectRatio = 3.0 / 4.0;
        break;
      case '4:3':
        aspectRatio = 4.0 / 3.0;
        break;
      case '9:16':
        aspectRatio = 9.0 / 16.0;
        break;
      case '16:9':
        aspectRatio = 16.0 / 9.0;
        break;
      case '9:21':
        aspectRatio = 9.0 / 21.0;
        break;
      case '10:16':
        aspectRatio = 10.0 / 16.0;
        break;
    }
    cropBoxHeight.value = width / aspectRatio;
    if (cropBoxHeight.value > containerHeight.value) {
      cropBoxHeight.value = containerHeight.value;
      cropBoxWidth.value = cropBoxHeight.value * aspectRatio;
    }
  }
  void onRatioTap(String ratio) {
    selectedRatio.value = ratio;
    updateCropBoxHeightForRatio();
    cropBoxLeft.value = (containerWidth.value - cropBoxWidth.value) / 2;
    cropBoxTop.value = (containerHeight.value - cropBoxHeight.value) / 2;
    _constrainCropBoxToBounds();
  }
  Offset? _lastFocalPoint;
  void onCropBoxScaleStart(ScaleStartDetails details) {
    _lastFocalPoint = details.focalPoint;
  }
  void onCropBoxScaleUpdate(ScaleUpdateDetails details) {
    if (details.pointerCount == 1) {
      if (_lastFocalPoint != null) {
        final delta = details.focalPoint - _lastFocalPoint!;
        cropBoxLeft.value += delta.dx;
        cropBoxTop.value += delta.dy;
        _constrainCropBoxToBounds();
      }
      _lastFocalPoint = details.focalPoint;
    }
  }
  void onCropBoxDrag(DragUpdateDetails details) {
    cropBoxLeft.value += details.delta.dx;
    cropBoxTop.value += details.delta.dy;
    _constrainCropBoxToBounds();
  }
  void _constrainCropBoxToBounds() {
    if (containerWidth.value == 0 || containerHeight.value == 0) return;
    cropBoxLeft.value = cropBoxLeft.value.clamp(
      0.0,
      containerWidth.value - cropBoxWidth.value,
    );
    cropBoxTop.value = cropBoxTop.value.clamp(
      0.0,
      containerHeight.value - cropBoxHeight.value,
    );
  }
  Rect convertScreenToImageCoordinates() {
    final matrix = transformationController.value;
    final scale = matrix.getMaxScaleOnAxis();
    final translationX = matrix.getTranslation().x;
    final translationY = matrix.getTranslation().y;
    final cropScreenLeft = cropBoxLeft.value;
    final cropScreenTop = cropBoxTop.value;
    final relativeLeft = (cropScreenLeft - translationX) / scale;
    final relativeTop = (cropScreenTop - translationY) / scale;
    final relativeWidth = cropBoxWidth.value / scale;
    final relativeHeight = cropBoxHeight.value / scale;
    final scaleX = imageWidth.value / imageDisplayWidth.value;
    final scaleY = imageHeight.value / imageDisplayHeight.value;
    final pixelX = (relativeLeft * scaleX).clamp(0.0, imageWidth.value.toDouble());
    final pixelY = (relativeTop * scaleY).clamp(0.0, imageHeight.value.toDouble());
    final pixelWidth = (relativeWidth * scaleX).clamp(1.0, imageWidth.value.toDouble() - pixelX);
    final pixelHeight = (relativeHeight * scaleY).clamp(1.0, imageHeight.value.toDouble() - pixelY);
    return Rect.fromLTWH(
      pixelX,
      pixelY,
      pixelWidth,
      pixelHeight,
    );
  }
  Future<void> onRotateTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    try {
      isProcessing.value = true;
      _historyStack.add(currentImage.value!);
      final rotatedFile = await ImageProcessor.rotateImage(
        imageFile: currentImage.value!,
        angle: 90,
      );
      if (rotatedFile != null) {
        currentImage.value = rotatedFile;
        hasChanges.value = true;
        rotationAngle.value = (rotationAngle.value + 90) % 360;
        final tempWidth = imageWidth.value;
        imageWidth.value = imageHeight.value;
        imageHeight.value = tempWidth;
        final info = await ImageProcessor.getImageInfo(rotatedFile);
        if (info != null) {
          imageSizeKB.value = info['sizeKB'];
        }
        if (hasCropped.value) {
          croppedImage.value = null;
          hasCropped.value = false;
        }
        if (imageDisplayWidth.value > 0) {
          initializeCropBox(containerWidth.value, containerHeight.value);
        }
        successToast('Image rotated successfully');
      }
    } catch (e) {
      errorToast('Failed to rotate image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onFlipHTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    try {
      isProcessing.value = true;
      _historyStack.add(currentImage.value!);
      final flippedFile = await ImageProcessor.flipImage(
        imageFile: currentImage.value!,
        horizontal: true,
      );
      if (flippedFile != null) {
        currentImage.value = flippedFile;
        hasChanges.value = true;
        isFlippedH.value = !isFlippedH.value;
        final info = await ImageProcessor.getImageInfo(flippedFile);
        if (info != null) {
          imageSizeKB.value = info['sizeKB'];
        }
        if (hasCropped.value) {
          croppedImage.value = null;
          hasCropped.value = false;
        }
        successToast('Image flipped horizontally');
      }
    } catch (e) {
      errorToast('Failed to flip image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onFlipVTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    try {
      isProcessing.value = true;
      _historyStack.add(currentImage.value!);
      final flippedFile = await ImageProcessor.flipImage(
        imageFile: currentImage.value!,
        horizontal: false,
      );
      if (flippedFile != null) {
        currentImage.value = flippedFile;
        hasChanges.value = true;
        isFlippedV.value = !isFlippedV.value;
        final info = await ImageProcessor.getImageInfo(flippedFile);
        if (info != null) {
          imageSizeKB.value = info['sizeKB'];
        }
        if (hasCropped.value) {
          croppedImage.value = null;
          hasCropped.value = false;
        }
        successToast('Image flipped vertically');
      }
    } catch (e) {
      errorToast('Failed to flip image');
    } finally {
      isProcessing.value = false;
    }
  }
  void onResetTap() {
    if (originalImage.value == null) {
      errorToast('No image to reset');
      return;
    }
    if (!hasChanges.value && !hasCropped.value) {
      errorToast('Nothing to reset');
      return;
    }
    try {
      _historyStack.clear();
      currentImage.value = originalImage.value;
      hasChanges.value = false;
      hasCropped.value = false;
      croppedImage.value = null;
      rotationAngle.value = 0;
      isFlippedH.value = false;
      isFlippedV.value = false;
      transformationController.value = Matrix4.identity();
      ImageProcessor.getImageInfo(originalImage.value!).then((info) {
        if (info != null) {
          imageWidth.value = info['width'];
          imageHeight.value = info['height'];
          imageSizeKB.value = info['sizeKB'];
          if (imageDisplayWidth.value > 0) {
            initializeCropBox(containerWidth.value, containerHeight.value);
          }
        }
      });
      successToast('Reset to original');
    } catch (e) {
      errorToast('Failed to reset');
    }
  }
  Future<void> onCropTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    try {
      isProcessing.value = true;
      final cropRect = convertScreenToImageCoordinates();
      final x = cropRect.left.round();
      final y = cropRect.top.round();
      final width = cropRect.width.round();
      final height = cropRect.height.round();
      if (width < 10 || height < 10) {
        errorToast('Crop area is too small');
        isProcessing.value = false;
        return;
      }
      final cropped = await ImageProcessor.cropImage(
        imageFile: currentImage.value!,
        x: x,
        y: y,
        width: width,
        height: height,
        quality: 90,
      );
      if (cropped != null) {
        currentImage.value = cropped;
        croppedImage.value = null;
        hasCropped.value = false;
        hasChanges.value = true;
        final info = await ImageProcessor.getImageInfo(cropped);
        if (info != null) {
          imageWidth.value = info['width'];
          imageHeight.value = info['height'];
          imageSizeKB.value = info['sizeKB'];
        }
        transformationController.value = Matrix4.identity();
        await Future.delayed(Duration(milliseconds: 100));
        if (imageDisplayWidth.value > 0) {
          initializeCropBox(containerWidth.value, containerHeight.value);
          _centerImageVertically();
        }
        successToast('Image cropped successfully! You can continue editing.');
      }
    } catch (e) {
      errorToast('Failed to crop image: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onSaveTap() async {
    final imageToSave = currentImage.value;
    if (imageToSave == null || originalImage.value == null) {
      errorToast('No image to save');
      return;
    }
    try {
      isProcessing.value = true;
      final originalInfo = await ImageProcessor.getImageInfo(originalImage.value!);
      if (originalInfo == null) {
        errorToast('Failed to get original image info');
        isProcessing.value = false;
        return;
      }
      final info = await ImageProcessor.getImageInfo(imageToSave);
      if (info == null) {
        errorToast('Failed to get image info');
        isProcessing.value = false;
        return;
      }
      final savedFile = await ImageProcessor.saveImage(
        imageFile: imageToSave,
        width: info['width'],
        height: info['height'],
        extension: 'jpg',
      );
      if (savedFile != null) {
        await _saveProcessingHistory(
          originalInfo: originalInfo,
          processedInfo: info,
          savedFilePath: savedFile.path,
        );
        successToast('Image saved successfully');
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back(result: savedFile.path);
      }
    } catch (e) {
      errorToast('Failed to save image: $e');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> _saveProcessingHistory({
    required Map<String, dynamic> originalInfo,
    required Map<String, dynamic> processedInfo,
    required String savedFilePath,
  }) async {
    try {
      final originalThumbnail = await ImageProcessor.generateThumbnail(
        imageFile: originalImage.value!,
      );
      final processedThumbnail = await ImageProcessor.generateThumbnail(
        imageFile: currentImage.value!,
      );
      final operations = <Map<String, dynamic>>[];
      if (hasCropped.value) {
        operations.add({
          'type': 'crop',
          'params': {
            'ratio': selectedRatio.value,
            'width': processedInfo['width'],
            'height': processedInfo['height'],
          },
        });
      }
      if (rotationAngle.value != 0) {
        operations.add({
          'type': 'rotate',
          'params': {
            'angle': rotationAngle.value,
          },
        });
      }
      if (isFlippedH.value || isFlippedV.value) {
        operations.add({
          'type': 'flip',
          'params': {
            'horizontal': isFlippedH.value,
            'vertical': isFlippedV.value,
          },
        });
      }
      final summary = _buildSummary(operations);
      final history = ProcessingHistory(
        timestamp: DateTime.now().toIso8601String(),
        originalImagePath: originalImage.value!.path,
        originalImageThumbnail: originalThumbnail,
        originalImageSize: (originalInfo['sizeKB'] * 1024).toInt(),
        originalImageDimensions: '${originalInfo['width']}x${originalInfo['height']}',
        processedImagePath: savedFilePath,
        processedImageThumbnail: processedThumbnail,
        processedImageSize: (processedInfo['sizeKB'] * 1024).toInt(),
        processedImageDimensions: '${processedInfo['width']}x${processedInfo['height']}',
        operations: jsonEncode(operations),
        summary: summary,
      );
      await _db.insertProcessingHistory(history);
    } catch (e) {
      print('Failed to save processing history: $e');
    }
  }
  String _buildSummary(List<Map<String, dynamic>> operations) {
    if (operations.isEmpty) {
      return 'No operations';
    }
    final parts = <String>[];
    for (var op in operations) {
      final type = op['type'] as String;
      final params = op['params'] as Map<String, dynamic>;
      switch (type) {
        case 'crop':
          final ratio = params['ratio'];
          final width = params['width'];
          final height = params['height'];
          parts.add('Crop: $ratio (${width}x$height)');
          break;
        case 'rotate':
          final angle = params['angle'];
          parts.add('Rotate: ${angle}°');
          break;
        case 'flip':
          final horizontal = params['horizontal'];
          final vertical = params['vertical'];
          if (horizontal && vertical) {
            parts.add('Flip: Both');
          } else if (horizontal) {
            parts.add('Flip: Horizontal');
          } else if (vertical) {
            parts.add('Flip: Vertical');
          }
          break;
      }
    }
    return parts.join(' → ');
  }
  void onMoreTap() {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    final cropRect = convertScreenToImageCoordinates();
    final cropPixelWidth = cropRect.width.round();
    final cropPixelHeight = cropRect.height.round();
    Get.snackbar(
      'Image Info',
      'Size: ${imageWidth.value} x ${imageHeight.value} px\n'
          'File: ${imageSizeKB.value.toStringAsFixed(2)} KB\n'
          'Crop Area: $cropPixelWidth x $cropPixelHeight px',
      duration: const Duration(seconds: 3),
    );
  }
  @override
  void onClose() {
    _cleanupTempFiles();
    super.onClose();
  }
  void _cleanupTempFiles() {
    for (final file in _historyStack) {
      try {
        if (file.path.contains('temp_')) {
          file.deleteSync();
        }
      } catch (e) {
      }
    }
    try {
      if (croppedImage.value != null &&
          croppedImage.value!.path.contains('temp_')) {
        croppedImage.value!.deleteSync();
      }
    } catch (e) {
    }
  }
}
