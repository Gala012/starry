import 'package:get/get.dart';
class StarryCropBatchLogic extends GetxController {
  final selectedCount = 4.obs;
  final selectedRatio = '1:1'.obs;
  void onRatioTap(String ratio) {
    selectedRatio.value = ratio;
  }
  void onRemoveImage(int index) {
    if (selectedCount.value > 0) {
      selectedCount.value--;
    }
  }
  void onAddMoreTap() {
  }
  void onApplyToAllTap() {
  }
  void onSaveAllTap() {
  }
}
