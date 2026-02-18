import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../db_starry_brush/data.dart';
import '../../db_starry_brush/db_starry_brush_entity.dart';
import '../../utils/index.dart';
class StarryHistoryLogic extends GetxController {
  final _database = StarryBrushDatabase();
  final selectedFilter = 'All'.obs;
  final historyList = <ProcessingHistory>[].obs;
  final isLoading = false.obs;
  final todayList = <ProcessingHistory>[].obs;
  final yesterdayList = <ProcessingHistory>[].obs;
  final thisWeekList = <ProcessingHistory>[].obs;
  final olderList = <ProcessingHistory>[].obs;
  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }
  Future<void> loadHistory() async {
    try {
      isLoading.value = true;
      List<ProcessingHistory> records;
      if (selectedFilter.value == 'All') {
        records = await _database.getAllProcessingHistory();
      } else {
        records = await _database.getProcessingHistoryByOperationType(
          selectedFilter.value.toLowerCase(),
        );
      }
      historyList.value = records;
      _groupByTime();
    } catch (e) {
      errorToast('Failed to load history: $e');
    } finally {
      isLoading.value = false;
    }
  }
  void _groupByTime() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final thisWeekStart = today.subtract(const Duration(days: 7));
    todayList.clear();
    yesterdayList.clear();
    thisWeekList.clear();
    olderList.clear();
    for (var record in historyList) {
      final recordDate = DateTime.parse(record.timestamp);
      final recordDay = DateTime(recordDate.year, recordDate.month, recordDate.day);
      if (recordDay.isAtSameMomentAs(today)) {
        todayList.add(record);
      } else if (recordDay.isAtSameMomentAs(yesterday)) {
        yesterdayList.add(record);
      } else if (recordDay.isAfter(thisWeekStart)) {
        thisWeekList.add(record);
      } else {
        olderList.add(record);
      }
    }
  }
  void onFilterTap(String filter) async {
    selectedFilter.value = filter;
    await loadHistory();
  }
  void onClearTap() {
    Get.dialog(
      AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear all processing history? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              await _clearHistory();
            },
            child: const Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
  Future<void> _clearHistory() async {
    try {
      await _database.clearAllProcessingHistory();
      historyList.clear();
      todayList.clear();
      yesterdayList.clear();
      thisWeekList.clear();
      olderList.clear();
      successToast('History cleared');
    } catch (e) {
      errorToast('Failed to clear history: $e');
    }
  }
  void onViewTap(int index) {
    final record = _getRecordByIndex(index);
    if (record == null) return;
    Get.dialog(
      AlertDialog(
        title: const Text('Processing Details'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Time:', formatTime(record.timestamp)),
              const Divider(),
              _buildDetailRow('Original Size:', '${(record.originalImageSize / 1024).toStringAsFixed(2)} KB'),
              _buildDetailRow('Original Dimensions:', record.originalImageDimensions),
              const Divider(),
              _buildDetailRow('Processed Size:', '${(record.processedImageSize / 1024).toStringAsFixed(2)} KB'),
              _buildDetailRow('Processed Dimensions:', record.processedImageDimensions),
              const Divider(),
              const Text('Operations:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(record.summary, style: const TextStyle(fontSize: 14)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
  void onReEditTap(int index) {
    final record = _getRecordByIndex(index);
    if (record == null) return;
    Get.toNamed(
      '/starry_resize_single',
      arguments: record.originalImagePath,
    );
  }
  ProcessingHistory? _getRecordByIndex(int index) {
    int currentIndex = 0;
    for (var record in todayList) {
      if (currentIndex == index) return record;
      currentIndex++;
    }
    for (var record in yesterdayList) {
      if (currentIndex == index) return record;
      currentIndex++;
    }
    for (var record in thisWeekList) {
      if (currentIndex == index) return record;
      currentIndex++;
    }
    for (var record in olderList) {
      if (currentIndex == index) return record;
      currentIndex++;
    }
    return null;
  }
  String formatTime(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);
      if (difference.inHours < 1) {
        return '${difference.inMinutes} minutes ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours} hours ago';
      } else {
        return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      return timestamp;
    }
  }
}
