import 'package:get/get.dart';

import 'starry_computed_logic.dart';

class StarryComputedBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      StarryComputedLogic(),
      permanent: true,
    );
  }
}
