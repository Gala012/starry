import 'package:get/get.dart';
import 'starry_crop_logic.dart';
class StarryCropBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryCropLogic());
  }
}
