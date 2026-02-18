import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:native_exif/native_exif.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
import '../../db_starry_brush/data.dart';
import '../../db_starry_brush/db_starry_brush_entity.dart';
import '../../main.dart';
class StarryResizeSingleLogic extends GetxController {
  Rx<File?> originalImage = Rx<File?>(null);
  Rx<File?> currentImage = Rx<File?>(null);
  final List<File> _historyStack = [];
  final originalWidth = 0.obs;
  final originalHeight = 0.obs;
  final originalSizeKB = 0.0.obs;
  final currentSizeKB = 0.0.obs;
  final selectedPreset = '100%'.obs;
  final widthValue = '1920'.obs;
  final heightValue = '1080'.obs;
  final qualityValue = 85.0.obs;
  final selectedFormat = 'JPEG'.obs;
  final selectedResizeType = 'Force'.obs;
  final isProcessing = false.obs;
  final hasChanges = false.obs;
  final isCompareMode = false.obs;
  final compareSliderValue = 0.5.obs;
  final presetsList = <Preset>[].obs;
  final selectedPresetId = Rx<int?>(null);
  final _db = StarryBrushDatabase();
  final exifData = <String, String>{}.obs;
  final isLoadingExif = false.obs;
  @override
  void onInit() {
    super.onInit();
    _loadPresets();
    final arguments = Get.arguments;
    if (arguments != null) {
      if (arguments is String) {
        _loadImageFromPath(arguments);
      } else if (arguments is Map && arguments['imagePath'] != null) {
        _loadImageFromPath(arguments['imagePath'] as String);
      }
    }
  }
  Future<void> _loadPresets() async {
    try {
      final presets = await _db.getPresetsByType('resize');
      presetsList.value = presets;
    } catch (e) {
      errorToast('Failed to load presets');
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
      _historyStack.clear();
      hasChanges.value = false;
      originalImage.value = file;
      currentImage.value = file;
      final info = await ImageProcessor.getImageInfo(file);
      if (info != null) {
        originalWidth.value = info['width'];
        originalHeight.value = info['height'];
        originalSizeKB.value = info['sizeKB'];
        currentSizeKB.value = info['sizeKB'];
        widthValue.value = info['width'].toString();
        heightValue.value = info['height'].toString();
      }
      successToast('Image loaded successfully');
    } catch (e) {
      errorToast('Failed to load image');
    }
  }
  void onPresetTap(String preset) {
    selectedPreset.value = preset;
    final percentage = int.tryParse(preset.replaceAll('%', '')) ?? 100;
    final scale = percentage / 100.0;
    final newWidth = (originalWidth.value * scale).round();
    final newHeight = (originalHeight.value * scale).round();
    widthValue.value = newWidth.toString();
    heightValue.value = newHeight.toString();
    _estimateFileSize();
  }
  void _estimateFileSize() {
    if (originalImage.value == null) return;
    final originalPixels = originalWidth.value * originalHeight.value;
    final currentPixels =
        int.parse(widthValue.value) * int.parse(heightValue.value);
    if (originalPixels == 0) return;
    final pixelRatio = currentPixels / originalPixels;
    final qualityRatio = qualityValue.value / 100.0;
    currentSizeKB.value = originalSizeKB.value * pixelRatio * qualityRatio;
  }
  void onFormatTap(String format) {
    selectedFormat.value = format;
    _estimateFileSize();
  }
  void onResizeTypeTap(String type) {
    selectedResizeType.value = type;
  }
  void onQualityChange(double value) {
    qualityValue.value = value;
    _estimateFileSize();
  }
  Future<void> onApplyTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    try {
      isProcessing.value = true;
      if (currentImage.value != null) {
        _historyStack.add(currentImage.value!);
      }
      final width = int.tryParse(widthValue.value) ?? originalWidth.value;
      final height = int.tryParse(heightValue.value) ?? originalHeight.value;
      ResizeType resizeType;
      switch (selectedResizeType.value) {
        case 'Fit':
          resizeType = ResizeType.fit;
          break;
        case 'Scale':
          resizeType = ResizeType.scale;
          break;
        default:
          resizeType = ResizeType.force;
      }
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
      final processedFile = await ImageProcessor.resizeImage(
        imageFile: currentImage.value!,
        width: width,
        height: height,
        resizeType: resizeType,
        quality: qualityValue.value.toInt(),
        format: format,
      );
      if (processedFile != null) {
        currentImage.value = processedFile;
        hasChanges.value = true;
        final info = await ImageProcessor.getImageInfo(processedFile);
        if (info != null) {
          currentSizeKB.value = info['sizeKB'];
          widthValue.value = info['width'].toString();
          heightValue.value = info['height'].toString();
        }
        successToast('Image processed successfully');
      }
    } catch (e) {
      errorToast('Failed to process image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onSaveTap() async {
    if (currentImage.value == null || originalImage.value == null) {
      errorToast('No image to save');
      return;
    }
    try {
      isProcessing.value = true;
      final originalInfo = await ImageProcessor.getImageInfo(
        originalImage.value!,
      );
      if (originalInfo == null) {
        errorToast('Failed to get original image info');
        return;
      }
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
        await _saveProcessingHistory(
          originalInfo: originalInfo,
          processedInfo: info,
          savedFilePath: savedFile.path,
        );
        hasChanges.value = false;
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
      if (originalInfo['width'] != processedInfo['width'] ||
          originalInfo['height'] != processedInfo['height']) {
        operations.add({
          'type': 'resize',
          'params': {
            'width': processedInfo['width'],
            'height': processedInfo['height'],
            'resizeType': selectedResizeType.value.toLowerCase(),
            'quality': qualityValue.value.toInt(),
            'format': selectedFormat.value,
          },
        });
      }
      final summary = _buildSummary(operations);
      final history = ProcessingHistory(
        timestamp: DateTime.now().toIso8601String(),
        originalImagePath: originalImage.value!.path,
        originalImageThumbnail: originalThumbnail,
        originalImageSize: (originalInfo['sizeKB'] * 1024).toInt(),
        originalImageDimensions:
            '${originalInfo['width']}x${originalInfo['height']}',
        processedImagePath: savedFilePath,
        processedImageThumbnail: processedThumbnail,
        processedImageSize: (processedInfo['sizeKB'] * 1024).toInt(),
        processedImageDimensions:
            '${processedInfo['width']}x${processedInfo['height']}',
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
        case 'resize':
          final width = params['width'];
          final height = params['height'];
          final quality = params['quality'];
          final format = params['format'];
          parts.add('Resize: ${width}x$height, $format ${quality}%');
          break;
      }
    }
    return parts.join(' → ');
  }
  void onUndoTap() {
    if (_historyStack.isEmpty) {
      errorToast('Nothing to undo');
      return;
    }
    try {
      final previousFile = _historyStack.removeLast();
      currentImage.value = previousFile;
      ImageProcessor.getImageInfo(previousFile).then((info) {
        if (info != null) {
          currentSizeKB.value = info['sizeKB'];
          widthValue.value = info['width'].toString();
          heightValue.value = info['height'].toString();
        }
      });
      if (_historyStack.isEmpty) {
        hasChanges.value = false;
      }
      successToast('Undo successful');
    } catch (e) {
      errorToast('Failed to undo');
    }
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
        final tempWidth = widthValue.value;
        widthValue.value = heightValue.value;
        heightValue.value = tempWidth;
        final info = await ImageProcessor.getImageInfo(rotatedFile);
        if (info != null) {
          currentSizeKB.value = info['sizeKB'];
        }
        successToast('Image rotated successfully');
      }
    } catch (e) {
      errorToast('Failed to rotate image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onFlipTap() async {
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
        final info = await ImageProcessor.getImageInfo(flippedFile);
        if (info != null) {
          currentSizeKB.value = info['sizeKB'];
        }
        successToast('Image flipped successfully');
      }
    } catch (e) {
      errorToast('Failed to flip image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<Map<String, String>> _readExifData(File imageFile) async {
    try {
      if (!await imageFile.exists()) {
        return {};
      }
      final exif = await Exif.fromPath(imageFile.path);
      final attributes = await exif.getAttributes();
      await exif.close();
      if (attributes == null || attributes.isEmpty) {
        return {};
      }
      final commonEditableFields = [
        'DateTime',
        'DateTimeOriginal',
        'DateTimeDigitized',
        'Make',
        'Model',
        'Artist',
        'Copyright',
        'ImageDescription',
        'Software',
        'UserComment',
        'GPSLatitude',
        'GPSLongitude',
      ];
      final filteredData = <String, String>{};
      for (final field in commonEditableFields) {
        if (attributes.containsKey(field)) {
          final value = attributes[field].toString();
          if (value.isNotEmpty && value != 'null') {
            filteredData[field] = value;
          }
        }
      }
      return filteredData;
    } catch (e) {
      return {};
    }
  }
  Future<bool> _writeExifData(File imageFile, Map<String, String> data) async {
    try {
      final exif = await Exif.fromPath(imageFile.path);
      for (final entry in data.entries) {
        await exif.writeAttribute(entry.key, entry.value);
      }
      await exif.close();
      return true;
    } catch (e) {
      return false;
    }
  }
  Future<void> onEditExifTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    try {
      isLoadingExif.value = true;
      final data = await _readExifData(currentImage.value!);
      exifData.value = data;
      isLoadingExif.value = false;
      Get.dialog(_buildExifEditDialog(), barrierDismissible: true);
    } catch (e) {
      isLoadingExif.value = false;
      errorToast('Failed to read EXIF data');
    }
  }
  Widget _buildExifEditDialog() {
    final controllers = <String, TextEditingController>{};
    final tempData = Map<String, String>.from(exifData);
    for (final entry in tempData.entries) {
      controllers[entry.key] = TextEditingController(text: entry.value);
    }
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.w)),
      child: Container(
        constraints: BoxConstraints(maxHeight: 600.h, maxWidth: 340.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.w),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: primaryColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.w),
                  topRight: Radius.circular(16.w),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.label, size: 24.w, color: accentGold),
                  SizedBox(width: 8.w),
                  Text(
                    'Edit EXIF Data',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: tempData.isEmpty
                  ? Container(
                      padding: EdgeInsets.all(32.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 48.w,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 12.h),
                          Text(
                            'No EXIF data found',
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'This image does not contain EXIF metadata.\n\nEXIF data is only available in JPEG/JPG images taken by cameras or smartphones.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[500],
                              height: 1.5,
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: accentGold.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8.w),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.lightbulb_outline,
                                  size: 16.w,
                                  color: Colors.orange[700],
                                ),
                                SizedBox(width: 8.w),
                                Flexible(
                                  child: Text(
                                    'Tip: Try with a photo from your camera',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: Colors.orange[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.all(16.w),
                      itemCount: tempData.length,
                      itemBuilder: (context, index) {
                        final key = tempData.keys.elementAt(index);
                        final controller = controllers[key]!;
                        return Container(
                          margin: EdgeInsets.only(bottom: 16.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 4.w,
                                    height: 14.h,
                                    decoration: BoxDecoration(
                                      color: accentPurple,
                                      borderRadius: BorderRadius.circular(2.w),
                                    ),
                                  ),
                                  SizedBox(width: 6.w),
                                  Expanded(
                                    child: Text(
                                      _formatExifFieldName(key),
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w600,
                                        color: primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                              Container(
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(8.w),
                                  border: Border.all(
                                    color: accentPurple.withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: TextField(
                                  controller: controller,
                                  decoration: InputDecoration(
                                    hintText: 'Enter $key',
                                    hintStyle: TextStyle(
                                      fontSize: 13.sp,
                                      color: Colors.grey[400],
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    isDense: true,
                                  ),
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    color: Colors.black87,
                                  ),
                                  onChanged: (value) {
                                    tempData[key] = value;
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.w),
                  bottomRight: Radius.circular(16.w),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                        Future.delayed(Duration(milliseconds: 100), () {
                          for (var c in controllers.values) {
                            c.dispose();
                          }
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8.w),
                        ),
                        child: Text(
                          'Cancel',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (tempData.isNotEmpty) ...[
                    SizedBox(width: 12.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: () async {
                          for (final entry in controllers.entries) {
                            tempData[entry.key] = entry.value.text;
                          }
                          final success = await _writeExifData(
                            currentImage.value!,
                            tempData,
                          );
                          Get.back();
                          Future.delayed(Duration(milliseconds: 100), () {
                            for (var c in controllers.values) {
                              c.dispose();
                            }
                          });
                          if (success) {
                            exifData.value = tempData;
                            successToast('EXIF data updated successfully');
                          } else {
                            errorToast('Failed to update EXIF data');
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                primaryColor,
                                primaryColor.withOpacity(0.8),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8.w),
                          ),
                          child: Text(
                            'Save',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  String _formatExifFieldName(String fieldName) {
    final result = fieldName
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(0)}')
        .trim();
    return result;
  }
  Future<void> onCropTap() async {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    final result = await Get.toNamed(
      '/starry_crop',
      arguments: currentImage.value!.path,
    );
    if (result != null && result is String) {
      await _updateImageFromCrop(result);
    }
  }
  Future<void> _updateImageFromCrop(String path) async {
    try {
      final file = File(path);
      if (!await file.exists()) {
        errorToast('Cropped image not found');
        return;
      }
      if (currentImage.value != null) {
        _historyStack.add(currentImage.value!);
      }
      currentImage.value = file;
      hasChanges.value = true;
      final info = await ImageProcessor.getImageInfo(file);
      if (info != null) {
        currentSizeKB.value = info['sizeKB'];
        widthValue.value = info['width'].toString();
        heightValue.value = info['height'].toString();
      }
      successToast('Image updated from crop');
    } catch (e) {
      errorToast('Failed to update image');
    }
  }
  void onZoomTap() {
    if (currentImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    if (!hasChanges.value || originalImage.value == null) {
      Get.toNamed(
        '/starry_preview_image',
        arguments: currentImage.value!.path,
      );
    } else {
      toggleCompareMode();
    }
  }
  void toggleCompareMode() {
    isCompareMode.value = !isCompareMode.value;
    if (isCompareMode.value) {
      compareSliderValue.value = 0.5;
    }
  }
  void onCompareSliderChanged(double value) {
    compareSliderValue.value = value;
  }
  Future<void> applyPreset(Preset preset) async {
    try {
      final params = preset.paramsMap;
      widthValue.value = params['width'].toString();
      heightValue.value = params['height'].toString();
      qualityValue.value = (params['quality'] ?? 85).toDouble();
      selectedFormat.value = params['format'] ?? 'JPEG';
      selectedResizeType.value = params['resizeType'] ?? 'Force';
      selectedPresetId.value = preset.id;
      _estimateFileSize();
      successToast('Preset "${preset.name}" applied');
    } catch (e) {
      errorToast('Failed to apply preset');
    }
  }
  Future<void> saveAsPreset(String name) async {
    try {
      final params = {
        'width': int.parse(widthValue.value),
        'height': int.parse(heightValue.value),
        'quality': qualityValue.value.toInt(),
        'format': selectedFormat.value,
        'resizeType': selectedResizeType.value,
      };
      final preset = Preset(
        name: name,
        type: 'resize',
        params: jsonEncode(params),
        createdAt: DateTime.now().toIso8601String(),
      );
      await _db.insertPreset(preset);
      await _loadPresets();
      successToast('Preset "$name" saved');
      await Future.delayed(const Duration(milliseconds: 500));
      Get.back();
    } catch (e) {
      errorToast('Failed to save preset');
    }
  }
  Future<void> deletePreset(int presetId) async {
    try {
      await _db.deletePreset(presetId);
      if (selectedPresetId.value == presetId) {
        selectedPresetId.value = null;
      }
      await _loadPresets();
      successToast('Preset deleted');
    } catch (e) {
      errorToast('Failed to delete preset');
    }
  }
  void showSavePresetDialog() {
    if (originalImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    Get.dialog(
      AlertDialog(
        title: const Text('Save Preset'),
        content: TextField(
          decoration: const InputDecoration(
            hintText: 'Enter preset name',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              saveAsPreset(value.trim());
              Get.back();
            }
          },
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final name = 'Preset ${DateTime.now().millisecondsSinceEpoch}';
              saveAsPreset(name);
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
  void onWidthChanged(String value) {
    widthValue.value = value;
    if (selectedResizeType.value == 'Scale' && originalWidth.value > 0) {
      final width = int.tryParse(value);
      if (width != null) {
        final scale = width / originalWidth.value;
        final newHeight = (originalHeight.value * scale).round();
        heightValue.value = newHeight.toString();
      }
    }
    _estimateFileSize();
  }
  void onHeightChanged(String value) {
    heightValue.value = value;
    _estimateFileSize();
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
  }
}
