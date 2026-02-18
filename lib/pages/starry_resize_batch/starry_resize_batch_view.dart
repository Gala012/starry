import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_resize_batch_logic.dart';
class StarryResizeBatchView extends GetView<StarryResizeBatchLogic> {
  const StarryResizeBatchView({super.key});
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
          'Batch Resize',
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
                  '${controller.selectedCount} Selected',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
              )),
        ],
      ),
      body: Obx(() => Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: ListView(
                      children: [
                        _buildImageGrid(),
                        _buildPresetSizes(),
                        _buildOutputFormat(),
                        SizedBox(height: 100.h),
                      ],
                    ),
                  ),
                  _buildBottomActions(),
                ],
              ),
              if (controller.isProcessing.value)
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(accentGold),
                        ),
                        SizedBox(height: 16.h),
                        Text(
                          'Processing ${controller.processedCount.value}/${controller.selectedCount}',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          )),
    );
  }
  Widget _buildImageGrid() {
    return Obx(() {
      final imageCount = controller.selectedCount;
      if (imageCount == 0) {
        return Container(
          padding: EdgeInsets.all(32.w),
          child: Column(
            children: [
              Container(
                width: 100.w,
                height: 100.w,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentPurple, accentGold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.w),
                ),
                child: Icon(
                  Icons.add_photo_alternate,
                  size: 50.w,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                'Select Images',
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
              SizedBox(height: 12.h),
              Text(
                'Choose multiple photos to resize in batch',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF6B7280),
                ),
              ),
              SizedBox(height: 32.h),
              GestureDetector(
                onTap: controller.onAddMoreTap,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentPurple, accentPurple.withOpacity(0.8)],
                    ),
                    borderRadius: BorderRadius.circular(12.w),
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
                      Icon(Icons.image, color: Colors.white, size: 20.w),
                      SizedBox(width: 10.w),
                      Text(
                        'Choose Images',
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
            ],
          ),
        );
      }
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
          itemCount: imageCount + 1,
          itemBuilder: (context, index) {
            if (index == imageCount) {
              return _buildAddMoreCard();
            }
            return _buildImageCard(index);
          },
        ),
      );
    });
  }
  Widget _buildImageCard(int index) {
    return Obx(() {
      if (index >= controller.selectedImages.length) {
        return SizedBox.shrink();
      }
      final imageFile = controller.selectedImages[index];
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
              child: Image.file(
                imageFile,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: const Color(0xFFF3F4F6),
                    child: Center(
                      child: Icon(Icons.broken_image, size: 48.w, color: Colors.grey),
                    ),
                  );
                },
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
                    '${index + 1}',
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
                onTap: () => controller.onRemoveImage(index),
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
    });
  }
  Widget _buildAddMoreCard() {
    return GestureDetector(
      onTap: controller.onAddMoreTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: accentPurple, width: 2, style: BorderStyle.solid),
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
  Widget _buildPresetSizes() {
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
            'Resize to',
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
                  children: ['100%', '90%', '80%', '70%', '60%', '50%']
                      .map((preset) => Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: _buildPresetBtn(preset),
                          ))
                      .toList(),
                )),
          ),
        ],
      ),
    );
  }
  Widget _buildPresetBtn(String preset) {
    final isActive = controller.selectedPreset.value == preset;
    return GestureDetector(
      onTap: () => controller.onPresetTap(preset),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isActive ? accentPurple : bgColor,
          border: Border.all(color: accentPurple, width: 2),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Text(
          preset,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : primaryColor,
          ),
        ),
      ),
    );
  }
  Widget _buildOutputFormat() {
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
            'Output Format',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
          SizedBox(height: 12.h),
          Obx(() => Row(
                children: ['JPG', 'JPEG', 'WEBP', 'PNG'].map((format) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: format == 'PNG' ? 0 : 8.w),
                      child: _buildFormatBtn(format),
                    ),
                  );
                }).toList(),
              )),
        ],
      ),
    );
  }
  Widget _buildFormatBtn(String format) {
    final isActive = controller.selectedFormat.value == format;
    return GestureDetector(
      onTap: () => controller.onFormatTap(format),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isActive ? accentGold : bgColor,
          border: Border.all(
            color: isActive ? accentGold : const Color(0xFFE5E7EB),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(10.w),
        ),
        child: Center(
          child: Text(
            format,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    Icon(Icons.check, size: 18.w, color: Colors.white),
                    SizedBox(width: 8.w),
                    Text(
                      'Apply to All',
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
