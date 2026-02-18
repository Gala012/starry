import 'package:shared_preferences/shared_preferences.dart';
enum ImageSourceType {
  gallery,
  fileManager,
}
enum OutputDirectoryType {
  defaultDir,
  custom,
}
class SettingsManager {
  static final SettingsManager _instance = SettingsManager._internal();
  factory SettingsManager() => _instance;
  SettingsManager._internal();
  SharedPreferences? _prefs;
  static const String _keyOutputDirectoryType = 'output_directory_type';
  static const String _keyCustomOutputDirectory = 'custom_output_directory';
  static const String _keyFileNamePrefix = 'file_name_prefix';
  static const String _keyAddFileSize = 'add_file_size';
  static const String _keyImageSource = 'image_source';
  static const String _defaultOutputDirectory = 'DCIM/ResizedImages';
  static const String _defaultFileNamePrefix = 'ResizedImage';
  static const bool _defaultAddFileSize = true;
  static const String _defaultImageSource = 'gallery';
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }
  SharedPreferences get prefs {
    if (_prefs == null) {
      throw Exception('SettingsManager not initialized. Call init() first.');
    }
    return _prefs!;
  }
  OutputDirectoryType getOutputDirectoryType() {
    final type = prefs.getString(_keyOutputDirectoryType) ?? 'default';
    return type == 'custom'
        ? OutputDirectoryType.custom
        : OutputDirectoryType.defaultDir;
  }
  Future<bool> setOutputDirectoryType(OutputDirectoryType type) async {
    return await prefs.setString(
      _keyOutputDirectoryType,
      type == OutputDirectoryType.custom ? 'custom' : 'default',
    );
  }
  String getCustomOutputDirectory() {
    return prefs.getString(_keyCustomOutputDirectory) ?? '';
  }
  Future<bool> setCustomOutputDirectory(String directory) async {
    return await prefs.setString(_keyCustomOutputDirectory, directory);
  }
  String getCurrentOutputDirectory() {
    if (getOutputDirectoryType() == OutputDirectoryType.custom) {
      final customDir = getCustomOutputDirectory();
      return customDir.isNotEmpty ? customDir : _defaultOutputDirectory;
    }
    return _defaultOutputDirectory;
  }
  String getFileNamePrefix() {
    return prefs.getString(_keyFileNamePrefix) ?? _defaultFileNamePrefix;
  }
  Future<bool> setFileNamePrefix(String prefix) async {
    return await prefs.setString(_keyFileNamePrefix, prefix);
  }
  bool getAddFileSize() {
    return prefs.getBool(_keyAddFileSize) ?? _defaultAddFileSize;
  }
  Future<bool> setAddFileSize(bool add) async {
    return await prefs.setBool(_keyAddFileSize, add);
  }
  String generateFileName({
    String? prefix,
    int? width,
    int? height,
    required String extension,
  }) {
    final filePrefix = prefix ?? getFileNamePrefix();
    final addSize = getAddFileSize();
    final now = DateTime.now();
    final dateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    String fileName = filePrefix;
    if (addSize && width != null && height != null) {
      fileName += '${width}x$height';
    }
    fileName += '_$dateStr';
    if (!extension.startsWith('.')) {
      fileName += '.$extension';
    } else {
      fileName += extension;
    }
    return fileName;
  }
  ImageSourceType getImageSource() {
    final source = prefs.getString(_keyImageSource) ?? _defaultImageSource;
    switch (source) {
      case 'photo_picker':
        return ImageSourceType.gallery;
      case 'file_manager':
        return ImageSourceType.fileManager;
      default:
        return ImageSourceType.gallery;
    }
  }
  Future<bool> setImageSource(ImageSourceType source) async {
    String sourceStr;
    switch (source) {
      case ImageSourceType.fileManager:
        sourceStr = 'file_manager';
        break;
      default:
        sourceStr = 'gallery';
    }
    return await prefs.setString(_keyImageSource, sourceStr);
  }
  Future<bool> resetToDefaults() async {
    await setOutputDirectoryType(OutputDirectoryType.defaultDir);
    await setCustomOutputDirectory('');
    await setFileNamePrefix(_defaultFileNamePrefix);
    await setAddFileSize(_defaultAddFileSize);
    await setImageSource(ImageSourceType.gallery);
    return true;
  }
  Future<bool> clearAll() async {
    return await prefs.clear();
  }
}
