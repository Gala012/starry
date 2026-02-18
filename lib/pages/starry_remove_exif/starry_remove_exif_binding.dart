import 'package:get/get.dart';
import 'starry_remove_exif_logic.dart';
class StarryRemoveExifBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryRemoveExifLogic());
  }
}
