import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_crop_batch_logic.dart';
class StarryCropBatchView extends GetView<StarryCropBatchLogic> {
  const StarryCropBatchView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        leading: IconButton(
          icon: Icon(Icons.chevron_left, color: Colors.white, size: 24.w),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Batch Crop',
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
        actions: [
          Obx(() => Container(
                margin: EdgeInsets.only(right: 16.w),
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: accentGold,
                  borderRadius: BorderRadius.circular(20.w),
                ),
                child: Text(
                  '${controller.selectedCount.value} Selected',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              )),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _buildImageGrid(),
                _buildRatioSelector(),
                SizedBox(height: 100.h),
              ],
            ),
          ),
          _buildBottomActions(),
        ],
      ),
    );
  }
  Widget _buildImageGrid() {
    return Container(
      padding: EdgeInsets.all(16.w),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.w,
          childAspectRatio: 1,
        ),
        itemCount: 5,
        itemBuilder: (context, index) {
          if (index == 4) {
            return _buildAddMoreCard();
          }
          return _buildImageCard(index + 1);
        },
      ),
    );
  }
  Widget _buildImageCard(int number) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.w),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.w),
            child: Container(
              color: const Color(0xFFF3F4F6),
              child: Center(
                child: Icon(Icons.image, size: 48.w, color: Colors.grey),
              ),
            ),
          ),
          Positioned(
            top: 8.w,
            left: 8.w,
            child: Container(
              width: 28.w,
              height: 28.w,
              decoration: BoxDecoration(
                color: primaryColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8.w,
            right: 8.w,
            child: GestureDetector(
              onTap: () => controller.onRemoveImage(number - 1),
              child: Container(
                width: 28.w,
                height: 28.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFDC2626).withOpacity(0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, size: 16.w, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildAddMoreCard() {
    return GestureDetector(
      onTap: controller.onAddMoreTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: accentPurple, width: 2),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 32.w, color: accentPurple),
            SizedBox(height: 8.h),
            Text(
              'Add More',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildRatioSelector() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.w),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Crop Ratio',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(() => Row(
                  children: ['Free', '1:1', '4:3', '16:9', '3:2', '9:16']
                      .map((ratio) => Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: _buildRatioBtn(ratio),
                          ))
                      .toList(),
                )),
          ),
        ],
      ),
    );
  }
  Widget _buildRatioBtn(String ratio) {
    final isActive = controller.selectedRatio.value == ratio;
    return GestureDetector(
      onTap: () => controller.onRatioTap(ratio),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isActive ? accentPurple : bgColor,
          border: Border.all(color: accentPurple, width: 2),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Text(
          ratio,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : primaryColor,
          ),
        ),
      ),
    );
  }
  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: const Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: controller.onApplyToAllTap,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  color: accentPurple,
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.crop, size: 18.w, color: Colors.white),
                    SizedBox(width: 8.w),
                    Text(
                      'Crop All',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              onTap: controller.onSaveAllTap,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                decoration: BoxDecoration(
                  color: successColor,
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save, size: 18.w, color: primaryColor),
                    SizedBox(width: 8.w),
                    Text(
                      'Save All',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
