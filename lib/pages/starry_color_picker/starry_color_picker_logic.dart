import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:share_plus/share_plus.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/index.dart';
class StarryColorPickerLogic extends GetxController {
  Rx<File?> selectedImage = Rx<File?>(null);
  final selectedColor = '#FBE4EC'.obs;
  final rgbColor = 'RGB(251, 228, 236)'.obs;
  img.Image? decodedImage;
  final pickerPosition = Offset.zero.obs;
  final showPicker = false.obs;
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
  Future<void> onSelectImageTap() async {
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
      final bytes = await file.readAsBytes();
      decodedImage = img.decodeImage(bytes);
      if (decodedImage != null) {
        final centerX = decodedImage!.width ~/ 2;
        final centerY = decodedImage!.height ~/ 2;
        _pickColorAtPosition(centerX, centerY);
        successToast('Image loaded successfully');
      }
    } catch (e) {
      errorToast('Failed to load image');
    } finally {
      isProcessing.value = false;
    }
  }
  void onImageTap(Offset localPosition, Size imageSize) {
    if (decodedImage == null) return;
    final x = (localPosition.dx / imageSize.width * decodedImage!.width).round();
    final y = (localPosition.dy / imageSize.height * decodedImage!.height).round();
    final clampedX = x.clamp(0, decodedImage!.width - 1);
    final clampedY = y.clamp(0, decodedImage!.height - 1);
    _pickColorAtPosition(clampedX, clampedY);
    pickerPosition.value = localPosition;
    showPicker.value = true;
  }
  void _pickColorAtPosition(int x, int y) {
    if (decodedImage == null) return;
    try {
      final pixel = decodedImage!.getPixel(x, y);
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      selectedColor.value = '#${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}'.toUpperCase();
      rgbColor.value = 'RGB($r, $g, $b)';
    } catch (e) {
      errorToast('Failed to pick color');
    }
  }
  Future<void> onCopyHexTap() async {
    try {
      await Clipboard.setData(ClipboardData(text: selectedColor.value));
      successToast('Color ${selectedColor.value} copied');
    } catch (e) {
      errorToast('Failed to copy color');
    }
  }
  Future<void> onCopyCodeTap() async {
    await onCopyHexTap();
  }
  Future<void> onShareColorTap() async {
    try {
      await Share.share(
        'Color: ${selectedColor.value}\n${rgbColor.value}',
        subject: 'Color from StarryBrush',
      );
    } catch (e) {
      errorToast('Failed to share color');
    }
  }
  Future<void> onSaveColorTap() async {
    successToast('Color saved: ${selectedColor.value}');
  }
  void onColorPaletteTap() {
    if (selectedImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    Get.toNamed(
      '/starry_color_palette',
      arguments: selectedImage.value!.path,
    );
  }
  @override
  void onClose() {
    decodedImage = null;
    super.onClose();
  }
}
