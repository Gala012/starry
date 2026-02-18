import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_preview_image_logic.dart';
class StarryPreviewImageView extends GetView<StarryPreviewImageLogic> {
  const StarryPreviewImageView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(child: _buildImagePreview()),
          _buildInfoPanel(),
          _buildBottomActions(),
        ],
      ),
    );
  }
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.chevron_left, color: Colors.white, size: 24.w),
        onPressed: () => Get.back(),
      ),
      title: Text(
        'Image Preview',
        style: TextStyle(
          color: Colors.white,
          fontSize: 16.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
  Widget _buildImagePreview() {
    return Obx(() {
      if (controller.selectedImage.value == null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image_outlined, size: 80.w, color: Colors.white38),
              SizedBox(height: 16.h),
              Text(
                'No image selected',
                style: TextStyle(fontSize: 16.sp, color: Colors.white54),
              ),
            ],
          ),
        );
      }
      return Stack(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onDoubleTapDown: (details) {
                  controller.onDoubleTap(details, constraints);
                },
                child: InteractiveViewer(
                  transformationController: controller.transformationController,
                  minScale: 0.5,
                  maxScale: 4.0,
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8.w),
                        child: Image.file(
                          controller.selectedImage.value!,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Positioned(
            top: 24.h,
            left: 24.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentPurple, accentGold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8.w),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                controller.imageFormat.value,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }
  Widget _buildInfoPanel() {
    return Obx(() {
      if (controller.selectedImage.value == null) {
        return const SizedBox.shrink();
      }
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: primaryColor.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            GestureDetector(
              onTap: controller.toggleInfo,
              child: Container(
                padding: EdgeInsets.all(16.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.white, size: 18.w),
                        SizedBox(width: 8.w),
                        Text(
                          'Image Information',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Icon(
                      controller.showInfo.value
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: accentGold,
                      size: 20.w,
                    ),
                  ],
                ),
              ),
            ),
            if (controller.showInfo.value)
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12.h,
                  crossAxisSpacing: 12.w,
                  childAspectRatio: 2.5,
                  children: [
                    _buildInfoItem('File Name', controller.fileName.value),
                    _buildInfoItem('Format', controller.imageFormat.value),
                    _buildInfoItem(
                      'Dimensions',
                      '${controller.imageWidth.value} × ${controller.imageHeight.value}',
                    ),
                    _buildInfoItem('File Size', controller.formattedFileSize),
                  ],
                ),
              ),
          ],
        ),
      );
    });
  }
  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10.sp,
              color: Colors.white70,
              letterSpacing: 0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
  Widget _buildBottomActions() {
    return Obx(
      () => Container(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.1), width: 1),
          ),
        ),
        child: controller.isProcessing.value
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(accentGold),
                ),
              )
            : Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: controller.onSelectTap,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image, size: 18.w, color: Colors.white),
                            SizedBox(width: 8.w),
                            Text(
                              'Select',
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
                      onTap: controller.selectedImage.value != null
                          ? controller.onShareTap
                          : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        decoration: BoxDecoration(
                          color: controller.selectedImage.value != null
                              ? accentGold
                              : const Color(0xFF374151),
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.share,
                              size: 18.w,
                              color: controller.selectedImage.value != null
                                  ? primaryColor
                                  : const Color(0xFF9CA3AF),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Share',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: controller.selectedImage.value != null
                                    ? primaryColor
                                    : const Color(0xFF9CA3AF),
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
                      onTap: controller.selectedImage.value != null
                          ? controller.onSaveTap
                          : null,
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        decoration: BoxDecoration(
                          color: controller.selectedImage.value != null
                              ? successColor
                              : const Color(0xFF374151),
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.download,
                              size: 18.w,
                              color: controller.selectedImage.value != null
                                  ? primaryColor
                                  : const Color(0xFF9CA3AF),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              'Save',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: controller.selectedImage.value != null
                                    ? primaryColor
                                    : const Color(0xFF9CA3AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
