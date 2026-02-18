import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_color_palette_logic.dart';
class StarryColorPaletteView extends GetView<StarryColorPaletteLogic> {
  const StarryColorPaletteView({super.key});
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
          'Color Palette',
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
      ),
      body: Obx(() {
        if (controller.selectedImage.value == null) {
          return _buildSelectImageGuide();
        }
        if (controller.isProcessing.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                ),
                SizedBox(height: 16.h),
                Text(
                  'Analyzing colors...',
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          );
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                children: [
                  _buildImagePreview(),
                  _buildColorSection(),
                  SizedBox(height: 100.h),
                ],
              ),
            ),
            _buildBottomActions(),
          ],
        );
      }),
    );
  }
  Widget _buildSelectImageGuide() {
    return Container(
      color: bgColor,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120.w,
              height: 120.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentPurple, accentGold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24.w),
              ),
              child: Icon(
                Icons.palette,
                size: 60.w,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 32.h),
            Text(
              'Select an Image',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            SizedBox(height: 12.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 48.w),
              child: Text(
                'Choose a photo to analyze its color palette',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF6B7280),
                  height: 1.5,
                ),
              ),
            ),
            SizedBox(height: 48.h),
            GestureDetector(
              onTap: controller.onSelectImageTap,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 48.w, vertical: 16.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentPurple, accentPurple.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16.w),
                  boxShadow: [
                    BoxShadow(
                      color: accentPurple.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.image, color: Colors.white, size: 24.w),
                    SizedBox(width: 12.w),
                    Text(
                      'Choose Image',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'Tap to select from gallery',
              style: TextStyle(fontSize: 12.sp, color: const Color(0xFF9CA3AF)),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildImagePreview() {
    return Obx(() => Container(
          margin: EdgeInsets.all(16.w),
          height: 200.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(16.w),
            boxShadow: [
              BoxShadow(
                color: primaryColor.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16.w),
            child: Image.file(
              controller.selectedImage.value!,
              fit: BoxFit.cover,
              width: double.infinity,
            ),
          ),
        ));
  }
  Widget _buildColorSection() {
    return Obx(() {
      if (controller.colorsList.isEmpty) {
        return const SizedBox.shrink();
      }
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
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
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette, size: 20.w, color: primaryColor),
                    SizedBox(width: 8.w),
                    Text(
                      'Dominant Colors',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      '(${controller.colorsList.length})',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                GestureDetector(
                  onTap: controller.onSortTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(color: accentPurple),
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.sort, size: 14.w, color: primaryColor),
                        SizedBox(width: 4.w),
                        Text(
                          controller.sortByDominance.value ? 'By %' : 'By Hue',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ...controller.colorsList.map((colorData) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: _buildColorItem(
                    colorData.color,
                    colorData.hex,
                    '${colorData.percentage.toStringAsFixed(1)}%',
                  ),
                )),
          ],
        ),
      );
    });
  }
  Widget _buildColorItem(Color color, String hex, String percent) {
    return GestureDetector(
      onTap: () => controller.onColorItemTap(hex),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hex,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                      fontFamily: 'Courier New',
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Dominance: $percent',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: accentPurple,
                borderRadius: BorderRadius.circular(20.w),
              ),
              child: Text(
                percent,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Icon(Icons.copy, size: 18.w, color: accentPurple),
          ],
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
              onTap: controller.onSelectImageTap,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: bgColor,
                  border: Border.all(color: accentPurple, width: 2),
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.image, size: 18.w, color: primaryColor),
                    SizedBox(width: 8.w),
                    Text(
                      'Select Image',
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
          SizedBox(width: 12.w),
          Expanded(
            child: GestureDetector(
              onTap: controller.onCopyAllTap,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 14.h),
                decoration: BoxDecoration(
                  color: accentPurple,
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.copy, size: 18.w, color: Colors.white),
                    SizedBox(width: 8.w),
                    Text(
                      'Copy All',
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
        ],
      ),
    );
  }
}
