import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_remove_exif_logic.dart';
class StarryRemoveExifView extends GetView<StarryRemoveExifLogic> {
  const StarryRemoveExifView({super.key});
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
          'Remove EXIF',
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _buildImagePreview(),
                _buildExifStatus(),
                _buildExifInfo(),
                SizedBox(height: 100.h),
              ],
            ),
          ),
          _buildBottomActions(),
        ],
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
          child: controller.selectedImage.value == null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image, size: 64.w, color: Colors.grey),
                      SizedBox(height: 8.h),
                      Text(
                        'No image selected',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(16.w),
                  child: Image.file(
                    controller.selectedImage.value!,
                    fit: BoxFit.cover,
                  ),
                ),
        ));
  }
  Widget _buildExifStatus() {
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
      child: Obx(() => Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: controller.hasExifData.value
                      ? const Color(0xFFFCA5A5).withOpacity(0.2)
                      : successColor.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  controller.hasExifData.value ? Icons.warning : Icons.check_circle,
                  color: controller.hasExifData.value
                      ? const Color(0xFFDC2626)
                      : const Color(0xFF10B981),
                  size: 24.w,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      controller.hasExifData.value
                          ? 'EXIF Data Found'
                          : 'No EXIF Data',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      controller.hasExifData.value
                          ? 'This image contains metadata'
                          : 'Image is clean',
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              if (controller.hasExifData.value)
                GestureDetector(
                  onTap: controller.onViewExifTap,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                    decoration: BoxDecoration(
                      color: accentPurple,
                      borderRadius: BorderRadius.circular(8.w),
                    ),
                    child: Text(
                      'View',
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          )),
    );
  }
  Widget _buildExifInfo() {
    return Obx(() {
      if (controller.selectedImage.value == null) {
        return const SizedBox.shrink();
      }
      if (!controller.hasExifData.value || controller.exifData.isEmpty) {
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
          child: Center(
            child: Text(
              'No EXIF data found',
              style: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF6B7280),
              ),
            ),
          ),
        );
      }
      final displayData = controller.exifData.take(4).toList();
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'EXIF Data Preview',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                Text(
                  '${controller.exifData.length} fields',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            ...displayData.map((data) => Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          data['label'] ?? '',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        flex: 3,
                        child: Text(
                          data['value'] ?? '',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                          ),
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      );
    });
  }
  Widget _buildBottomActions() {
    return Obx(() => Container(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: const Color(0xFFE5E7EB))),
          ),
          child: controller.isProcessing.value
              ? Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                )
              : Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: controller.selectedImage.value != null &&
                                controller.hasExifData.value &&
                                !controller.isExifRemoved.value
                            ? controller.onRemoveExifTap
                            : null,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          decoration: BoxDecoration(
                            color: controller.selectedImage.value != null &&
                                    controller.hasExifData.value &&
                                    !controller.isExifRemoved.value
                                ? const Color(0xFFDC2626)
                                : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(12.w),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                controller.isExifRemoved.value
                                    ? Icons.check_circle
                                    : Icons.delete_outline,
                                size: 18.w,
                                color: controller.selectedImage.value != null &&
                                        controller.hasExifData.value &&
                                        !controller.isExifRemoved.value
                                    ? Colors.white
                                    : const Color(0xFF9CA3AF),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                controller.isExifRemoved.value
                                    ? 'Removed'
                                    : 'Remove',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: controller.selectedImage.value != null &&
                                          controller.hasExifData.value &&
                                          !controller.isExifRemoved.value
                                      ? Colors.white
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
                        onTap: controller.onSelectTap,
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
                                'Select',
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
                        onTap: controller.isExifRemoved.value
                            ? controller.onSaveTap
                            : null,
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          decoration: BoxDecoration(
                            color: controller.isExifRemoved.value
                                ? successColor
                                : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(12.w),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.save,
                                size: 18.w,
                                color: controller.isExifRemoved.value
                                    ? primaryColor
                                    : const Color(0xFF9CA3AF),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                'Save',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: controller.isExifRemoved.value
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
        ));
  }
}
