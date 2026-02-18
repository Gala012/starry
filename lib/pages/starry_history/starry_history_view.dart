import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../../db_starry_brush/db_starry_brush_entity.dart';
import 'starry_history_logic.dart';
class StarryHistoryView extends GetView<StarryHistoryLogic> {
  const StarryHistoryView({super.key});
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
          'Processing History',
          style: TextStyle(color: Colors.white, fontSize: 16.sp),
        ),
        actions: [
          GestureDetector(
            onTap: controller.onClearTap,
            child: Container(
              margin: EdgeInsets.only(right: 16.w),
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.w),
              ),
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 16.w, color: Colors.white),
                  SizedBox(width: 6.w),
                  Text(
                    'Clear',
                    style: TextStyle(fontSize: 13.sp, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.historyList.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history, size: 64.w, color: Colors.grey),
                      SizedBox(height: 16.h),
                      Text(
                        'No processing history',
                        style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }
              return ListView(
                children: [
                  if (controller.todayList.isNotEmpty) ...[
                    _buildTimeSection('Today'),
                    ...controller.todayList.asMap().entries.map((entry) {
                      return _buildHistoryItemFromRecord(
                        entry.value,
                        entry.key,
                      );
                    }),
                  ],
                  if (controller.yesterdayList.isNotEmpty) ...[
                    _buildTimeSection('Yesterday'),
                    ...controller.yesterdayList.asMap().entries.map((entry) {
                      final index = controller.todayList.length + entry.key;
                      return _buildHistoryItemFromRecord(entry.value, index);
                    }),
                  ],
                  if (controller.thisWeekList.isNotEmpty) ...[
                    _buildTimeSection('This Week'),
                    ...controller.thisWeekList.asMap().entries.map((entry) {
                      final index =
                          controller.todayList.length +
                          controller.yesterdayList.length +
                          entry.key;
                      return _buildHistoryItemFromRecord(entry.value, index);
                    }),
                  ],
                  if (controller.olderList.isNotEmpty) ...[
                    _buildTimeSection('Older'),
                    ...controller.olderList.asMap().entries.map((entry) {
                      final index =
                          controller.todayList.length +
                          controller.yesterdayList.length +
                          controller.thisWeekList.length +
                          entry.key;
                      return _buildHistoryItemFromRecord(entry.value, index);
                    }),
                  ],
                  SizedBox(height: 32.h),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
  Widget _buildFilterBar() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Obx(
          () => Row(
            children: ['All', 'Resize', 'Crop', 'Color', 'EXIF']
                .map(
                  (filter) => Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: _buildFilterBtn(filter),
                  ),
                )
                .toList(),
          ),
        ),
      ),
    );
  }
  Widget _buildFilterBtn(String filter) {
    final isActive = controller.selectedFilter.value == filter;
    return GestureDetector(
      onTap: () => controller.onFilterTap(filter),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isActive ? accentPurple : bgColor,
          border: Border.all(
            color: isActive ? accentPurple : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Text(
          filter,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white : primaryColor,
          ),
        ),
      ),
    );
  }
  Widget _buildTimeSection(String time) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
      child: Text(
        time.toUpperCase(),
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: accentPurple,
          letterSpacing: 0.05,
        ),
      ),
    );
  }
  Widget _buildActionBtn(
    String label,
    IconData icon,
    bool isPrimary,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isPrimary ? accentPurple : bgColor,
          border: Border.all(
            color: isPrimary ? accentPurple : accentPurple,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(10.w),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14.w,
              color: isPrimary ? Colors.white : primaryColor,
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isPrimary ? Colors.white : primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildHistoryItemFromRecord(ProcessingHistory record, int index) {
    final timeStr = controller.formatTime(record.timestamp);
    final sizeStr =
        '${(record.originalImageSize / 1024).toStringAsFixed(0)} KB → ${(record.processedImageSize / 1024).toStringAsFixed(0)} KB';
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildThumbnail(record.originalImageThumbnail),
                  SizedBox(width: 8.w),
                  Icon(Icons.arrow_forward, color: accentGold, size: 20.w),
                  SizedBox(width: 8.w),
                  _buildThumbnail(record.processedImageThumbnail),
                ],
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      timeStr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      record.summary,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: primaryColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      sizeStr,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: accentPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(height: 1, color: bgColor),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _buildActionBtn(
                  'View',
                  Icons.visibility,
                  true,
                  () => controller.onViewTap(index),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: _buildActionBtn(
                  'Re-edit',
                  Icons.edit,
                  false,
                  () => controller.onReEditTap(index),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _buildThumbnail(String base64String) {
    if (base64String.isEmpty) {
      return Container(
        width: 70.w,
        height: 70.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(10.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(Icons.image, size: 32.w, color: Colors.grey),
      );
    }
    try {
      String base64Data = base64String;
      if (base64String.startsWith('data:image')) {
        base64Data = base64String.split(',')[1];
      }
      final bytes = base64Decode(base64Data);
      return Container(
        width: 70.w,
        height: 70.w,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10.w),
          child: Image.memory(
            bytes,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFFF3F4F6),
                child: Icon(Icons.image, size: 32.w, color: Colors.grey),
              );
            },
          ),
        ),
      );
    } catch (e) {
      return Container(
        width: 70.w,
        height: 70.w,
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(10.w),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(Icons.image, size: 32.w, color: Colors.grey),
      );
    }
  }
}
