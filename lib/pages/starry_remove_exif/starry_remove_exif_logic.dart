import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:native_exif/native_exif.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import '../../utils/image_picker_helper.dart';
import '../../utils/image_processor.dart';
import '../../utils/index.dart';
class StarryRemoveExifLogic extends GetxController {
  Rx<File?> selectedImage = Rx<File?>(null);
  final hasExifData = false.obs;
  final exifData = <Map<String, String>>[].obs;
  final isProcessing = false.obs;
  final isExifRemoved = false.obs;
  Rx<File?> processedImage = Rx<File?>(null);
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
      processedImage.value = null;
      isExifRemoved.value = false;
      await _readExifData(file);
      successToast('Image loaded successfully');
    } catch (e) {
      errorToast('Failed to load image');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> _readExifData(File imageFile) async {
    try {
      final exif = await Exif.fromPath(imageFile.path);
      final attributes = await exif.getAttributes();
      if (attributes == null || attributes.isEmpty) {
        hasExifData.value = false;
        exifData.clear();
        await exif.close();
        return;
      }
      hasExifData.value = true;
      exifData.clear();
      final parsedData = <Map<String, String>>[];
      if (attributes.containsKey('Make') && attributes['Make'] != null) {
        parsedData.add({
          'label': 'Camera Make',
          'value': attributes['Make'].toString(),
        });
      }
      if (attributes.containsKey('Model') && attributes['Model'] != null) {
        parsedData.add({
          'label': 'Camera Model',
          'value': attributes['Model'].toString(),
        });
      }
      if (attributes.containsKey('DateTime') && attributes['DateTime'] != null) {
        parsedData.add({
          'label': 'Date Taken',
          'value': attributes['DateTime'].toString(),
        });
      }
      if (attributes.containsKey('GPSLatitude') && attributes['GPSLatitude'] != null) {
        parsedData.add({
          'label': 'GPS Latitude',
          'value': attributes['GPSLatitude'].toString(),
        });
      }
      if (attributes.containsKey('GPSLongitude') && attributes['GPSLongitude'] != null) {
        parsedData.add({
          'label': 'GPS Longitude',
          'value': attributes['GPSLongitude'].toString(),
        });
      }
      if (attributes.containsKey('ImageWidth') &&
          attributes.containsKey('ImageLength') &&
          attributes['ImageWidth'] != null &&
          attributes['ImageLength'] != null) {
        parsedData.add({
          'label': 'Resolution',
          'value': '${attributes['ImageWidth']} x ${attributes['ImageLength']}',
        });
      }
      if (attributes.containsKey('ISOSpeedRatings') && attributes['ISOSpeedRatings'] != null) {
        parsedData.add({
          'label': 'ISO',
          'value': attributes['ISOSpeedRatings'].toString(),
        });
      }
      if (attributes.containsKey('ExposureTime') && attributes['ExposureTime'] != null) {
        parsedData.add({
          'label': 'Exposure Time',
          'value': attributes['ExposureTime'].toString(),
        });
      }
      if (attributes.containsKey('FNumber') && attributes['FNumber'] != null) {
        parsedData.add({
          'label': 'F-Number',
          'value': attributes['FNumber'].toString(),
        });
      }
      if (attributes.containsKey('Orientation') && attributes['Orientation'] != null) {
        parsedData.add({
          'label': 'Orientation',
          'value': attributes['Orientation'].toString(),
        });
      }
      exifData.value = parsedData;
      await exif.close();
    } catch (e) {
      hasExifData.value = false;
      exifData.clear();
    }
  }
  void onViewExifTap() {
    if (!hasExifData.value || exifData.isEmpty) {
      errorToast('No EXIF data to view');
      return;
    }
    Get.dialog(
      _ExifDetailDialog(exifData: exifData),
    );
  }
  Future<void> onRemoveExifTap() async {
    if (selectedImage.value == null) {
      errorToast('Please select an image first');
      return;
    }
    if (!hasExifData.value) {
      errorToast('This image has no EXIF data');
      return;
    }
    if (isExifRemoved.value) {
      errorToast('EXIF data already removed');
      return;
    }
    try {
      isProcessing.value = true;
      final bytes = await selectedImage.value!.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) {
        errorToast('Failed to decode image');
        return;
      }
      final originalPath = selectedImage.value!.path.toLowerCase();
      List<int> encodedBytes;
      String extension;
      if (originalPath.endsWith('.png')) {
        encodedBytes = img.encodePng(image);
        extension = 'png';
      } else if (originalPath.endsWith('.webp')) {
        encodedBytes = img.encodeJpg(image, quality: 95);
        extension = 'jpg';
      } else {
        encodedBytes = img.encodeJpg(image, quality: 95);
        extension = 'jpg';
      }
      final tempDir = await getTemporaryDirectory();
      final tempFileName = 'temp_no_exif_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final tempFile = File(path.join(tempDir.path, tempFileName));
      await tempFile.writeAsBytes(encodedBytes);
      selectedImage.value = tempFile;
      processedImage.value = tempFile;
      await _readExifData(tempFile);
      isExifRemoved.value = true;
      successToast('EXIF data removed successfully');
    } catch (e) {
      errorToast('Failed to remove EXIF data');
    } finally {
      isProcessing.value = false;
    }
  }
  Future<void> onSaveTap() async {
    if (selectedImage.value == null) {
      errorToast('No image to save');
      return;
    }
    if (!isExifRemoved.value) {
      errorToast('Please remove EXIF data first');
      return;
    }
    try {
      isProcessing.value = true;
      final info = await ImageProcessor.getImageInfo(selectedImage.value!);
      if (info == null) {
        errorToast('Failed to get image info');
        return;
      }
      final originalPath = selectedImage.value!.path.toLowerCase();
      String extension = 'jpg';
      if (originalPath.endsWith('.png')) {
        extension = 'png';
      } else if (originalPath.endsWith('.webp')) {
        extension = 'webp';
      } else if (originalPath.endsWith('.jpeg')) {
        extension = 'jpeg';
      }
      final savedFile = await ImageProcessor.saveImage(
        imageFile: selectedImage.value!,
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
      errorToast('Failed to save image: $e');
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
      if (processedImage.value != null &&
          processedImage.value!.path.contains('temp_')) {
        processedImage.value!.deleteSync();
      }
    } catch (e) {
    }
  }
}
class _ExifDetailDialog extends StatelessWidget {
  final RxList<Map<String, String>> exifData;
  const _ExifDetailDialog({required this.exifData});
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('EXIF Data Details'),
      content: SizedBox(
        width: double.maxFinite,
        child: Obx(() => ListView.separated(
          shrinkWrap: true,
          itemCount: exifData.length,
          separatorBuilder: (context, index) => const Divider(),
          itemBuilder: (context, index) {
            final data = exifData[index];
            return ListTile(
              title: Text(
                data['label'] ?? '',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                data['value'] ?? '',
                style: const TextStyle(fontSize: 13),
              ),
              dense: true,
            );
          },
        )),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
