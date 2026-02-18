import 'package:get/get.dart';
import 'starry_preview_image_logic.dart';
class StarryPreviewImageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryPreviewImageLogic());
  }
}
