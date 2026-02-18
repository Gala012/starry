import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'index.dart';
class ImagePickerHelper {
  static final ImagePicker _picker = ImagePicker();
  static bool _isPickingImage = false;
  static bool _isPickingMultipleImages = false;
  static Future<File?> pickImage() async {
    if (_isPickingImage) {
      errorToast('Please wait, image picker is already open');
      return null;
    }
    _isPickingImage = true;
    try {
      final settingsManager = SettingsManager();
      final imageSource = settingsManager.getImageSource();
      switch (imageSource) {
        case ImageSourceType.gallery:
          return await _pickFromGallery();
        case ImageSourceType.fileManager:
          return await _pickFromFileManager();
      }
    } catch (e) {
      errorToast('Failed to pick image: $e');
      return null;
    } finally {
      _isPickingImage = false;
    }
  }
  static Future<File?> _pickFromGallery() async {
    try {
      final hasPermission = await _requestPermission();
      if (!hasPermission) {
        errorToast('No permission to access photos');
        return null;
      }
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      errorToast('Failed to pick from gallery: $e');
      return null;
    }
  }
  static Future<File?> _pickFromFileManager() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'],
        allowMultiple: false,
      );
      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
      return null;
    } on PlatformException catch (e) {
      if (e.code == 'multiple_request') {
        return null;
      }
      errorToast('Failed to pick from file manager: ${e.message}');
      return null;
    } catch (e) {
      errorToast('Failed to pick from file manager: $e');
      return null;
    }
  }
  static Future<List<File>> pickMultipleImages() async {
    if (_isPickingMultipleImages) {
      errorToast('Please wait, image picker is already open');
      return [];
    }
    _isPickingMultipleImages = true;
    try {
      final settingsManager = SettingsManager();
      final imageSource = settingsManager.getImageSource();
      switch (imageSource) {
        case ImageSourceType.gallery:
          return await _pickMultipleFromGallery();
        case ImageSourceType.fileManager:
          return await _pickMultipleFromFileManager();
      }
    } catch (e) {
      errorToast('Failed to pick images: $e');
      return [];
    } finally {
      _isPickingMultipleImages = false;
    }
  }
  static Future<List<File>> _pickMultipleFromGallery() async {
    try {
      final hasPermission = await _requestPermission();
      if (!hasPermission) {
        errorToast('No permission to access photos');
        return [];
      }
      final List<XFile> pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles.isNotEmpty) {
        return pickedFiles.map((xFile) => File(xFile.path)).toList();
      }
      return [];
    } catch (e) {
      errorToast('Failed to pick from gallery: $e');
      return [];
    }
  }
  static Future<List<File>> _pickMultipleFromFileManager() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'],
        allowMultiple: true,
      );
      if (result != null && result.files.isNotEmpty) {
        return result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList();
      }
      return [];
    } on PlatformException catch (e) {
      if (e.code == 'multiple_request') {
        return [];
      }
      errorToast('Failed to pick from file manager: ${e.message}');
      return [];
    } catch (e) {
      errorToast('Failed to pick from file manager: $e');
      return [];
    }
  }
  static Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      if (androidInfo >= 33) {
        final status = await Permission.photos.request();
        return status.isGranted;
      } else {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    } else if (Platform.isIOS) {
      final status = await Permission.photos.request();
      return status.isGranted;
    }
    return true;
  }
  static Future<int> _getAndroidVersion() async {
    if (!Platform.isAndroid) return 0;
    return 33;
  }
}
