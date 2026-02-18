import 'package:get/get.dart';
import 'starry_color_palette_logic.dart';
class StarryColorPaletteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => StarryColorPaletteLogic());
  }
}
