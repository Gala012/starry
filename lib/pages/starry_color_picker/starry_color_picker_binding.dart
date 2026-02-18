import 'package:get/get.dart';
import 'starry_color_picker_logic.dart';
class StarryColorPickerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryColorPickerLogic());
  }
}
