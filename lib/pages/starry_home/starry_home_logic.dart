import 'package:get/get.dart';
class StarryHomeLogic extends GetxController {
  void onResizeSingleTap() {
    Get.toNamed('/starry_resize_single');
  }
  void onResizeBatchTap() {
    Get.toNamed('/starry_resize_batch');
  }
  void onResizeBySizeTap() {
    Get.toNamed('/starry_resize_by_size');
  }
  void onRemoveExifTap() {
    Get.toNamed('/starry_remove_exif');
  }
  void onCropTap() {
    Get.toNamed('/starry_crop');
  }
  void onColorPickerTap() {
    Get.toNamed('/starry_color_picker');
  }
  void onPreviewImageTap() {
    Get.toNamed('/starry_preview_image');
  }
  void onColorPaletteTap() {
    Get.toNamed('/starry_color_palette');
  }
  void onHistoryTap() {
    Get.toNamed('/starry_history');
  }
  void onSettingsTap() {
    Get.toNamed('/starry_settings');
  }
}
