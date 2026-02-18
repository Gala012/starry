import 'package:get/get.dart';
import 'starry_resize_batch_logic.dart';
class StarryResizeBatchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryResizeBatchLogic());
  }
}
