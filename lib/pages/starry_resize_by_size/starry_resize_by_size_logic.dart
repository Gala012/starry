import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
class StarryResizeBySizeLogic extends GetxController {
  Rx<File?> originalImage = Rx<File?>(null);
  Rx<File?> currentImage = Rx<File?>(null);
  final originalWidth = 0.obs;
  final originalHeight = 0.obs;
  final originalSizeKB = 0.0.obs;
  final targetSize = '100'.obs;
  final selectedFormat = 'JPEG'.obs;
  final keepExif = true.obs;
  final currentSize = '0 kB'.obs;
  final estimatedQuality = 75.obs;
  final estimatedSize = '100 KB'.obs;
  final isProcessing = false.obs;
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
      originalImage.value = file;
      currentImage.value = file;
      final info = await ImageProcessor.getImageInfo(file);
      if (info != null) {
        originalWidth.value = info['width'];
        originalHeight.value = info['height'];
        originalSizeKB.value = info['sizeKB'];
        _updateCurrentSizeDisplay(info['sizeKB']);
      }
      _estimateCompression();
      successToast('Image loaded successfully');
    } catch (e) {
      errorToast('Failed to load image');
    }
  }
  void _updateCurrentSizeDisplay(double sizeKB) {
    if (sizeKB < 1024) {
      currentSize.value = '${sizeKB.toStringAsFixed(1)} kB';
    } else {
      currentSize.value = '${(sizeKB / 1024).toStringAsFixed(2)} MB';
    }
  }
  void _estimateCompression() {
    if (originalImage.value == null) return;
    try {
      final target = double.tryParse(targetSize.value) ?? 100;
      if (originalSizeKB.value <= 0) {
        estimatedQuality.value = 85;
        estimatedSize.value = '${target.toStringAsFixed(0)} KB';
        return;
      }
      final ratio = target / originalSizeKB.value;
      if (ratio >= 1.0) {
        estimatedQuality.value = 100;
        estimatedSize.value = currentSize.value;
      } else {
        estimatedQuality.value = (ratio * 100).clamp(1, 100).round();
        estimatedSize.value = '~${target.toStringAsFixed(0)} KB';
      }
    } catch (e) {
      estimatedQuality.value = 75;
      estimatedSize.value = '${targetSize.value} KB';
    }
  }
  void onFormatTap(String format) {
    selectedFormat.value = format;
    _estimateCompression();
  }
  void showTargetSizeDialog() {
    Get.dialog(
      _TargetSizeDialog(
        initialValue: targetSize.value,
        onConfirm: (value) {
          targetSize.value = value;
          _estimateCompression();
        },
      ),
    );
  }
  Future<void> onApplyTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    final targetSizeKB = int.tryParse(targetSize.value);
    if (targetSizeKB == null || targetSizeKB <= 0) {
      errorToast('Please enter a valid target size');
      return;
    }
    try {
      isProcessing.value = true;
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
      final compressedFile = await ImageProcessor.compressToSize(
        imageFile: currentImage.value!,
        targetSizeKB: targetSizeKB,
        format: format,
        keepExif: keepExif.value,
      );
      if (compressedFile != null) {
        currentImage.value = compressedFile;
        final info = await ImageProcessor.getImageInfo(compressedFile);
        if (info != null) {
          _updateCurrentSizeDisplay(info['sizeKB']);
          estimatedSize.value = '${info['sizeKB'].toStringAsFixed(1)} KB';
        }
        successToast('Image compressed successfully');
      }
    } catch (e) {
      errorToast('Failed to compress image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onSaveTap() async {
    if (currentImage.value == null) {
      errorToast('No image to save');
      return;
    }
    try {
      isProcessing.value = true;
      final info = await ImageProcessor.getImageInfo(currentImage.value!);
      if (info == null) {
        errorToast('Failed to get image info');
        return;
      }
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
      final savedFile = await ImageProcessor.saveImage(
        imageFile: currentImage.value!,
        width: info['width'],
        height: info['height'],
        extension: extension,
      );
      if (savedFile != null) {
        successToast('Image saved successfully');
        await Future.delayed(const Duration(milliseconds: 500));
        Get.back();
      }
    } catch (e) {
      errorToast('Failed to save image');
    } finally {
      isProcessing.value = false;
    }
  }
  @override
  void onClose() {
    _cleanupTempFiles();
    super.onClose();
  }
  void _cleanupTempFiles() {
    try {
      if (currentImage.value != null &&
          currentImage.value!.path.contains('temp_')) {
        currentImage.value!.deleteSync();
      }
    } catch (e) {
    }
  }
}
class _TargetSizeDialog extends StatefulWidget {
  final String initialValue;
  final Function(String) onConfirm;
  const _TargetSizeDialog({
    required this.initialValue,
    required this.onConfirm,
  });
  @override
  State<_TargetSizeDialog> createState() => _TargetSizeDialogState();
}
class _TargetSizeDialogState extends State<_TargetSizeDialog> {
  late TextEditingController _controller;
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Target Size'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          hintText: 'Enter target size in KB',
          suffixText: 'KB',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Get.back();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final value = _controller.text.trim();
            if (value.isNotEmpty) {
              final size = int.tryParse(value);
              if (size != null && size > 0) {
                widget.onConfirm(value);
                Get.back();
              } else {
                errorToast('Please enter a valid size');
              }
            }
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
