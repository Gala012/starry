import 'dart:io';
import 'package:get/get.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
class StarryResizeBatchLogic extends GetxController {
  final selectedImages = <File>[].obs;
  final originalInfoList = <Map<String, dynamic>>[].obs;
  final selectedPreset = '100%'.obs;
  final selectedFormat = 'JPEG'.obs;
  final qualityValue = 85.0.obs;
  final isProcessing = false.obs;
  final processedCount = 0.obs;
  int get selectedCount => selectedImages.length;
  @override
  void onInit() {
    super.onInit();
    final imagePaths = Get.arguments as List<String>?;
    if (imagePaths != null && imagePaths.isNotEmpty) {
      _loadImagesFromPaths(imagePaths);
    }
  }
  Future<void> _loadImagesFromPaths(List<String> paths) async {
    try {
      for (final path in paths) {
        final file = File(path);
        if (await file.exists()) {
          selectedImages.add(file);
          final info = await ImageProcessor.getImageInfo(file);
          if (info != null) {
            originalInfoList.add(info);
          }
        }
      }
      if (selectedImages.isNotEmpty) {
        successToast('${selectedImages.length} images loaded');
      }
    } catch (e) {
      errorToast('Failed to load images');
    }
  }
  Future<void> onAddMoreTap() async {
    try {
      final files = await ImagePickerHelper.pickMultipleImages();
      if (files.isNotEmpty) {
        for (final file in files) {
          selectedImages.add(file);
          final info = await ImageProcessor.getImageInfo(file);
          if (info != null) {
            originalInfoList.add(info);
          }
        }
        successToast('${files.length} images added');
      }
    } catch (e) {
      errorToast('Failed to add images');
    }
  }
  void onRemoveImage(int index) {
    if (index >= 0 && index < selectedImages.length) {
      selectedImages.removeAt(index);
      if (index < originalInfoList.length) {
        originalInfoList.removeAt(index);
      }
      successToast('Image removed');
    }
  }
  void onPresetTap(String preset) {
    selectedPreset.value = preset;
  }
  void onFormatTap(String format) {
    selectedFormat.value = format;
  }
  Future<void> onApplyToAllTap() async {
    if (selectedImages.isEmpty) {
      errorToast('Please select images first');
      return;
    }
    try {
      isProcessing.value = true;
      processedCount.value = 0;
      final percentage = int.tryParse(selectedPreset.value.replaceAll('%', '')) ?? 100;
      final scale = percentage / 100.0;
      OutputFormat format;
      switch (selectedFormat.value.toUpperCase()) {
        case 'PNG':
          format = OutputFormat.png;
          break;
        case 'WEBP':
          format = OutputFormat.webp;
          break;
        default:
          format = OutputFormat.jpeg;
      }
      final processedImages = <File>[];
      for (int i = 0; i < selectedImages.length; i++) {
        try {
          final originalFile = selectedImages[i];
          int originalWidth = 1920;
          int originalHeight = 1080;
          if (i < originalInfoList.length) {
            originalWidth = originalInfoList[i]['width'];
            originalHeight = originalInfoList[i]['height'];
          }
          final newWidth = (originalWidth * scale).round();
          final newHeight = (originalHeight * scale).round();
          final processedFile = await ImageProcessor.resizeImage(
            imageFile: originalFile,
            width: newWidth,
            height: newHeight,
            resizeType: ResizeType.force,
            quality: qualityValue.value.toInt(),
            format: format,
          );
          if (processedFile != null) {
            processedImages.add(processedFile);
            processedCount.value = i + 1;
          }
        } catch (e) {
          continue;
        }
      }
      selectedImages.value = processedImages;
      originalInfoList.clear();
      for (final file in processedImages) {
        final info = await ImageProcessor.getImageInfo(file);
        if (info != null) {
          originalInfoList.add(info);
        }
      }
      successToast('${processedImages.length} images processed');
    } catch (e) {
      errorToast('Failed to process images');
    } finally {
      isProcessing.value = false;
      processedCount.value = 0;
    }
  }
  Future<void> onSaveAllTap() async {
    if (selectedImages.isEmpty) {
      errorToast('No images to save');
      return;
    }
    try {
      isProcessing.value = true;
      processedCount.value = 0;
      String extension;
      switch (selectedFormat.value.toUpperCase()) {
        case 'PNG':
          extension = 'png';
          break;
        case 'WEBP':
          extension = 'webp';
          break;
        default:
          extension = 'jpg';
      }
      int savedCount = 0;
      for (int i = 0; i < selectedImages.length; i++) {
        try {
          final imageFile = selectedImages[i];
          int width = 1920;
          int height = 1080;
          if (i < originalInfoList.length) {
            width = originalInfoList[i]['width'];
            height = originalInfoList[i]['height'];
          }
          final savedFile = await ImageProcessor.saveImage(
            imageFile: imageFile,
            width: width,
            height: height,
            extension: extension,
          );
          if (savedFile != null) {
            savedCount++;
            processedCount.value = i + 1;
          }
        } catch (e) {
          continue;
        }
      }
      if (savedCount > 0) {
        successToast('$savedCount images saved successfully');
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back();
      } else {
        errorToast('No images were saved');
      }
    } catch (e) {
      errorToast('Failed to save images');
    } finally {
      isProcessing.value = false;
      processedCount.value = 0;
    }
  }
  @override
  void onClose() {
    _cleanupTempFiles();
    super.onClose();
  }
  void _cleanupTempFiles() {
    for (final file in selectedImages) {
      try {
        if (file.path.contains('temp_')) {
          file.deleteSync();
        }
      } catch (e) {
      }
    }
  }
}
