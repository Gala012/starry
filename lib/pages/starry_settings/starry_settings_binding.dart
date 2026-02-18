import 'package:get/get.dart';
import 'starry_settings_logic.dart';
class StarrySettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarrySettingsLogic());
  }
}
