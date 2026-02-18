import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:palette_generator/palette_generator.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/index.dart';
class ColorData {
  final Color color;
  final String hex;
  final double percentage;
  final int pixelCount;
  ColorData({
    required this.color,
    required this.hex,
    required this.percentage,
    required this.pixelCount,
  });
}
class StarryColorPaletteLogic extends GetxController {
  Rx<File?> selectedImage = Rx<File?>(null);
  final colorsList = <ColorData>[].obs;
  final sortByDominance = true.obs;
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
      colorsList.clear();
      selectedImage.value = file;
      final generator = await PaletteGenerator.fromImageProvider(
        FileImage(file),
        size: const Size(200, 200),
        maximumColorCount: 20,
      );
      final Map<Color, int> colorCounts = {};
      int totalPixels = 0;
      for (final paletteColor in generator.paletteColors) {
        final color = paletteColor.color;
        final population = paletteColor.population;
        colorCounts[color] = population;
        totalPixels += population;
      }
      final List<ColorData> colors = [];
      colorCounts.forEach((color, count) {
        final percentage = (count / totalPixels * 100);
        final hex = '#${color.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
        colors.add(ColorData(
          color: color,
          hex: hex,
          percentage: percentage,
          pixelCount: count,
        ));
      });
      colors.sort((a, b) => b.percentage.compareTo(a.percentage));
      colorsList.value = colors;
      successToast('Analyzed ${colors.length} colors');
    } catch (e) {
      errorToast('Failed to analyze colors');
    } finally {
      isProcessing.value = false;
    }
  }
  void onSortTap() {
    sortByDominance.value = !sortByDominance.value;
    if (sortByDominance.value) {
      colorsList.sort((a, b) => b.percentage.compareTo(a.percentage));
    } else {
      colorsList.sort((a, b) {
        final hsvA = HSVColor.fromColor(a.color);
        final hsvB = HSVColor.fromColor(b.color);
        return hsvA.hue.compareTo(hsvB.hue);
      });
    }
  }
  Future<void> onColorItemTap(String hex) async {
    try {
      await Clipboard.setData(ClipboardData(text: hex));
      successToast('Color $hex copied');
    } catch (e) {
      errorToast('Failed to copy color');
    }
  }
  Future<void> onCopyAllTap() async {
    if (colorsList.isEmpty) {
      errorToast('No colors to copy');
      return;
    }
    try {
      final allColors = colorsList
          .map((c) => '${c.hex} (${c.percentage.toStringAsFixed(1)}%)')
          .join('\n');
      await Clipboard.setData(ClipboardData(text: allColors));
      successToast('All colors copied');
    } catch (e) {
      errorToast('Failed to copy colors');
    }
  }
}
