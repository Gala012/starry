import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../utils/index.dart';
import '../../main.dart';
class StarrySettingsLogic extends GetxController {
  final _settingsManager = SettingsManager();
  final addDimensions = true.obs;
  final selectedSource = 'Gallery'.obs;
  final outputDirectoryType = 'Default'.obs;
  final customOutputPath = ''.obs;
  final fileNamePrefix = 'ResizedImage'.obs;
  final previewFileName = ''.obs;
  @override
  void onInit() {
    super.onInit();
    _loadSettings();
    _updatePreview();
  }
  void _loadSettings() async {
    try {
      addDimensions.value = _settingsManager.getAddFileSize();
      fileNamePrefix.value = _settingsManager.getFileNamePrefix();
      final dirType = _settingsManager.getOutputDirectoryType();
      customOutputPath.value = _settingsManager.getCustomOutputDirectory();
      if (dirType == OutputDirectoryType.custom && customOutputPath.value.isNotEmpty) {
        if (customOutputPath.value.contains('Pictures/StarryBrush')) {
          outputDirectoryType.value = 'Pictures';
        } else if (customOutputPath.value.contains('DCIM/ResizedImages') || customOutputPath.value.contains('DCIM')) {
          outputDirectoryType.value = 'DCIM';
        } else if (customOutputPath.value == 'Documents' || customOutputPath.value.contains('Documents')) {
          outputDirectoryType.value = 'Documents';
        } else {
          outputDirectoryType.value = 'Custom';
        }
      } else {
        outputDirectoryType.value = 'Pictures';
      }
      final source = _settingsManager.getImageSource();
      switch (source) {
        case ImageSourceType.fileManager:
          selectedSource.value = 'File Manager';
          break;
        default:
          selectedSource.value = 'Gallery';
      }
    } catch (e) {
      errorToast('Failed to load settings: $e');
    }
  }
  void _updatePreview() {
    final prefix = fileNamePrefix.value;
    final addSize = addDimensions.value;
    final now = DateTime.now();
    final dateStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    String preview = prefix;
    if (addSize) {
      preview += '1920x1080';
    }
    preview += '_$dateStr.jpg';
    previewFileName.value = preview;
  }
  void onAddDimensionsToggle() async {
    try {
    addDimensions.value = !addDimensions.value;
      await _settingsManager.setAddFileSize(addDimensions.value);
      _updatePreview();
      successToast('Setting saved');
    } catch (e) {
      errorToast('Failed to save setting: $e');
      addDimensions.value = !addDimensions.value;
    }
  }
  void onSourceTap(String source) async {
    try {
    selectedSource.value = source;
      ImageSourceType sourceType;
      switch (source) {
        case 'File Manager':
          sourceType = ImageSourceType.fileManager;
          break;
        default:
          sourceType = ImageSourceType.gallery;
      }
      await _settingsManager.setImageSource(sourceType);
      successToast('Image source updated');
    } catch (e) {
      errorToast('Failed to update image source: $e');
    }
  }
  void onOutputDirectoryTap() {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12.h),
              Container(
                width: 40.w,
                height: 4.h,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(2.h),
                ),
              ),
              SizedBox(height: 20.h),
              Text(
                'Select Output Directory',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              SizedBox(height: 16.h),
              _buildDirectoryOption(
                'Pictures',
                Platform.isIOS ? 'Photos app' : 'Android/data/.../Pictures/StarryBrush',
                Platform.isIOS ? 'All images saved to Photos' : 'Accessible via file manager',
              ),
              if (!Platform.isIOS) ...[
                Divider(),
                _buildDirectoryOption(
                  'DCIM',
                  'Android/data/.../DCIM/ResizedImages',
                  'Accessible via file manager',
                ),
                Divider(),
                _buildDirectoryOption(
                  'Documents',
                  'Android/data/.../Documents',
                  'App external storage (recommended)',
                ),
                Divider(),
                _buildDirectoryOption(
                  'Custom',
                  customOutputPath.value.isEmpty ? 'Tap + to select' : customOutputPath.value,
                  'Choose any folder',
                ),
              ],
              SizedBox(height: 16.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Text(
                  Platform.isIOS
                      ? 'Note: On iOS, all images are saved to the Photos app. The directory setting is for reference only.'
                      : 'Note: Images are saved to the system gallery in the selected folder.',
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 24.h),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
  Widget _buildDirectoryOption(String type, String path, String hint) {
    final isSelected = outputDirectoryType.value == type;
    IconData iconData;
    switch (type) {
      case 'Pictures':
        iconData = Icons.photo_library;
        break;
      case 'DCIM':
        iconData = Icons.camera_alt;
        break;
      case 'App Storage':
        iconData = Icons.smartphone;
        break;
      default:
        iconData = Icons.create_new_folder;
    }
    return ListTile(
      leading: Icon(
        iconData,
        color: isSelected ? accentPurple : Colors.grey,
        size: 24,
      ),
      title: Text(
        type,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: isSelected ? primaryColor : Colors.black87,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Text(
            path,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
      trailing: type == 'Custom'
          ? IconButton(
              icon: Icon(Icons.add_circle, color: accentPurple),
              onPressed: _selectCustomDirectory,
            )
          : isSelected
              ? Icon(Icons.check_circle, color: accentPurple)
              : null,
      onTap: () => _setDirectoryType(type),
    );
  }
  void _setDirectoryType(String type) async {
    try {
      if (type == 'Custom' && customOutputPath.value.isEmpty) {
        Get.back();
        await _selectCustomDirectory();
        return;
      }
      if (type == 'Pictures') {
        customOutputPath.value = 'Pictures/StarryBrush';
        await _settingsManager.setCustomOutputDirectory('Pictures/StarryBrush');
        await _settingsManager.setOutputDirectoryType(OutputDirectoryType.custom);
        outputDirectoryType.value = 'Pictures';
        Get.back();
        successToast('Output set to Pictures folder');
        return;
      }
      if (type == 'DCIM') {
        customOutputPath.value = 'DCIM/ResizedImages';
        await _settingsManager.setCustomOutputDirectory('DCIM/ResizedImages');
        await _settingsManager.setOutputDirectoryType(OutputDirectoryType.custom);
        outputDirectoryType.value = 'DCIM';
        Get.back();
        successToast('Output set to DCIM folder');
        return;
      }
      if (type == 'Documents') {
        customOutputPath.value = 'Documents';
        await _settingsManager.setCustomOutputDirectory('Documents');
        await _settingsManager.setOutputDirectoryType(OutputDirectoryType.custom);
        outputDirectoryType.value = 'Documents';
        Get.back();
        successToast('Output set to Documents folder');
        return;
      }
      final dirType = type == 'Custom' ? OutputDirectoryType.custom : OutputDirectoryType.defaultDir;
      await _settingsManager.setOutputDirectoryType(dirType);
      outputDirectoryType.value = type;
      Get.back();
      successToast('Output directory updated');
    } catch (e) {
      errorToast('Failed to update directory: $e');
    }
  }
  Future<void> _selectCustomDirectory() async {
    try {
      if (Platform.isAndroid) {
        final status = await _requestStoragePermission();
        if (!status) {
          errorToast('Storage permission is required to select a custom directory');
          return;
        }
      }
      String? selectedDirectory = await FilePicker.platform.getDirectoryPath();
      if (selectedDirectory == null) {
        return;
      }
      final dir = Directory(selectedDirectory);
      if (!await dir.exists()) {
        try {
          await dir.create(recursive: true);
        } catch (e) {
          errorToast('Cannot create directory: $e');
          return;
        }
      }
      final testFile = File('$selectedDirectory/.starrybrush_test');
      try {
        await testFile.writeAsString('test');
        await testFile.delete();
      } catch (e) {
        errorToast('No write permission for this directory. Try using App Storage instead.');
        return;
      }
      customOutputPath.value = selectedDirectory;
      await _settingsManager.setCustomOutputDirectory(selectedDirectory);
      await _settingsManager.setOutputDirectoryType(OutputDirectoryType.custom);
      outputDirectoryType.value = 'Custom';
      successToast('Custom directory set successfully');
    } catch (e) {
      errorToast('Failed to select directory: $e');
    }
  }
  Future<bool> _requestStoragePermission() async {
    try {
      if (Platform.isAndroid) {
        if (await Permission.manageExternalStorage.isGranted) {
          return true;
        }
        final result = await Permission.manageExternalStorage.request();
        if (result.isGranted) {
          return true;
        } else if (result.isPermanentlyDenied) {
          Get.dialog(
            AlertDialog(
              title: const Text('Permission Required'),
              content: const Text('Storage permission is required to select custom directories. Please enable it in app settings.'),
              actions: [
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    Get.back();
                    openAppSettings();
                  },
                  child: const Text('Open Settings'),
                ),
              ],
            ),
          );
          return false;
        }
        return false;
      }
      return true;
    } catch (e) {
      errorToast('Failed to request permission: $e');
      return false;
    }
  }
  void onFileNamePrefixTap() {
    final controller = TextEditingController(text: fileNamePrefix.value);
    Get.dialog(
      AlertDialog(
        title: const Text('Edit File Name Prefix'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Enter prefix',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 12.h),
            const Text(
              'Note: Width and height will be added automatically if enabled',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => _saveFileNamePrefix(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
  void _saveFileNamePrefix(String prefix) async {
    try {
      if (prefix.isEmpty) {
        errorToast('Prefix cannot be empty');
        return;
      }
      final invalidChars = RegExp(r'[<>:"/\\|?*]');
      if (invalidChars.hasMatch(prefix)) {
        errorToast('Prefix contains invalid characters');
        return;
      }
      fileNamePrefix.value = prefix;
      await _settingsManager.setFileNamePrefix(prefix);
      _updatePreview();
      Get.back();
      successToast('File name prefix updated');
    } catch (e) {
      errorToast('Failed to save prefix: $e');
    }
  }
}
