import 'package:get/get.dart';
import 'starry_crop_batch_logic.dart';
class StarryCropBatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryCropBatchLogic());
  }
}
