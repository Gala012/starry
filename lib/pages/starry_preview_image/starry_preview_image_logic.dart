import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:share_plus/share_plus.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
class StarryPreviewImageLogic extends GetxController {
  Rx<File?> selectedImage = Rx<File?>(null);
  final imageWidth = 0.obs;
  final imageHeight = 0.obs;
  final imageSizeKB = 0.0.obs;
  final imageFormat = ''.obs;
  final fileName = ''.obs;
  final showInfo = true.obs;
  final isProcessing = false.obs;
  TransformationController transformationController = TransformationController();
  @override
  void onInit() {
    super.onInit();
    final imagePath = Get.arguments as String?;
    if (imagePath != null) {
      _loadImageFromPath(imagePath);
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
      }
    } catch (e) {
      errorToast('Failed to select image');
    }
  }
  Future<void> _loadImage(File file) async {
    try {
      isProcessing.value = true;
      selectedImage.value = file;
      transformationController.value = Matrix4.identity();
      fileName.value = path.basename(file.path);
      final extension = path.extension(file.path).toLowerCase();
      imageFormat.value = _formatExtension(extension);
      final info = await ImageProcessor.getImageInfo(file);
      if (info != null) {
        imageWidth.value = info['width'];
        imageHeight.value = info['height'];
        imageSizeKB.value = info['sizeKB'];
      }
      successToast('Image loaded successfully');
    } catch (e) {
      errorToast('Failed to load image');
    } finally {
      isProcessing.value = false;
    }
  }
  String _formatExtension(String extension) {
    final ext = extension.replaceAll('.', '').toUpperCase();
    if (ext == 'JPG') return 'JPEG';
    return ext;
  }
  String get formattedFileSize {
    if (imageSizeKB.value < 1024) {
      return '${imageSizeKB.value.toStringAsFixed(1)} kB';
    } else {
      return '${(imageSizeKB.value / 1024).toStringAsFixed(2)} MB';
    }
  }
  void toggleInfo() {
    showInfo.value = !showInfo.value;
  }
  void onResetZoom() {
    transformationController.value = Matrix4.identity();
  }
  void onDoubleTap(TapDownDetails details, BoxConstraints constraints) {
    final Matrix4 matrix = transformationController.value;
    final double currentScale = matrix.getMaxScaleOnAxis();
    if (currentScale > 1.0) {
      transformationController.value = Matrix4.identity();
    } else {
      final double scale = 2.0;
      final Offset tapPosition = details.localPosition;
      final double dx = -tapPosition.dx * (scale - 1);
      final double dy = -tapPosition.dy * (scale - 1);
      final Matrix4 newMatrix = Matrix4.identity()
        ..translate(dx, dy)
        ..scale(scale);
      transformationController.value = newMatrix;
    }
  }
  Future<void> onShareTap() async {
    if (selectedImage.value == null) {
      errorToast('No image to share');
      return;
    }
    try {
      await Share.shareXFiles(
        [XFile(selectedImage.value!.path)],
        text: 'Share image',
      );
    } catch (e) {
      errorToast('Failed to share image');
    }
  }
  Future<void> onSaveTap() async {
    if (selectedImage.value == null) {
      errorToast('No image to save');
      return;
    }
    try {
      isProcessing.value = true;
      String extension = imageFormat.value.toLowerCase();
      if (extension == 'jpeg') extension = 'jpg';
      final savedFile = await ImageProcessor.saveImage(
        imageFile: selectedImage.value!,
        width: imageWidth.value,
        height: imageHeight.value,
        extension: extension,
      );
      if (savedFile != null) {
        successToast('Image saved successfully');
      }
    } catch (e) {
      errorToast('Failed to save image');
    } finally {
      isProcessing.value = false;
    }
  }
  @override
  void onClose() {
    transformationController.dispose();
    super.onClose();
  }
}
