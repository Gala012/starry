import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import '../../db_starry_brush/db_starry_brush_entity.dart';
import 'starry_resize_single_logic.dart';
class StarryResizeSingleView extends GetView<StarryResizeSingleLogic> {
  const StarryResizeSingleView({super.key});
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Stack(
        children: [
          Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              backgroundColor: primaryColor,
              leading: IconButton(
                icon: Icon(Icons.chevron_left, color: Colors.white, size: 24.w),
                onPressed: () => Get.back(),
              ),
              title: Obx(() {
                if (controller.currentImage.value == null) {
                  return Text(
                    'Resize Image',
                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                  );
                }
                if (controller.isCompareMode.value) {
                  return Text(
                    'Compare View',
                    style: TextStyle(color: Colors.white, fontSize: 16.sp),
                  );
                }
                final sizeKB = controller.currentSizeKB.value;
                final sizeText = sizeKB < 1024
                    ? 'Size ${sizeKB.toStringAsFixed(1)} kB'
                    : 'Size ${(sizeKB / 1024).toStringAsFixed(2)} MB';
                return Text(
                  sizeText,
                  style: TextStyle(color: Colors.white, fontSize: 16.sp),
                );
              }),
              actions: [
                Obx(() {
                  if (controller.currentImage.value == null) {
                    return SizedBox.shrink();
                  }
                  return IconButton(
                    icon: Icon(
                      controller.isCompareMode.value
                          ? Icons.close
                          : Icons.compare,
                      color: Colors.white,
                      size: 22.w,
                    ),
                    onPressed: controller.hasChanges.value
                        ? controller.toggleCompareMode
                        : controller.onZoomTap,
                  );
                }),
              ],
            ),
            body: Obx(() {
              if (controller.currentImage.value == null) {
                return _buildSelectImageGuide();
              }
              if (controller.isCompareMode.value) {
                return _buildCompareView();
              }
              return Column(
                children: [
                  _buildQuickActions(),
                  Expanded(
                    child: ListView(
                      children: [
                        _buildImagePreview(),
                        _buildPresetSelector(),
                        _buildSizeSettings(),
                      ],
                    ),
                  ),
                  _buildBottomActions(),
                ],
              );
            }),
          ),
          if (controller.isProcessing.value)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(accentGold),
                ),
              ),
            ),
        ],
      ),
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
                Icons.add_photo_alternate,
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
                'Choose a photo from your gallery to start resizing',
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
              onTap: controller.onSelectTap,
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
  void _showInputDialog(
    String title,
    String currentValue,
    Function(String) onChanged,
  ) {
    final textController = TextEditingController(text: currentValue);
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter $title',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('Cancel')),
          TextButton(
            onPressed: () {
              onChanged(textController.text);
              Get.back();
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }
  Widget _buildQuickActions() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildQuickBtn(
              'Edit EXIF',
              Icons.label,
              () => controller.onEditExifTap(),
            ),
            SizedBox(width: 8.w),
            _buildQuickBtn(
              'Crop',
              Icons.crop,
              () async => await controller.onCropTap(),
            ),
            SizedBox(width: 8.w),
            _buildQuickBtn(
              'Rotate',
              Icons.rotate_right,
              controller.onRotateTap,
            ),
            SizedBox(width: 8.w),
            _buildQuickBtn('Flip', Icons.flip, controller.onFlipTap),
          ],
        ),
      ),
    );
  }
  Widget _buildQuickBtn(String label, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: bgColor,
          border: Border.all(color: accentPurple, width: 1),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.w, color: primaryColor),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                color: primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildImagePreview() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(4.w),
      ),
      child: Obx(() {
        final image = controller.currentImage.value;
        if (image == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.image, size: 64.w, color: Colors.grey),
                SizedBox(height: 12.h),
                Text(
                  'No image selected',
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                ),
              ],
            ),
          );
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(4.w),
          child: Image.file(
            image,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Icon(Icons.broken_image, size: 64.w, color: Colors.red),
              );
            },
          ),
        );
      }),
    );
  }
  Widget _buildPresetSelector() {
    return Obx(() {
      if (controller.presetsList.isEmpty) {
        return SizedBox.shrink();
      }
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
                  'Presets',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: primaryColor,
                  ),
                ),
                Text(
                  '${controller.presetsList.length} saved',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: controller.presetsList.map((preset) {
                  final isSelected =
                      controller.selectedPresetId.value == preset.id;
                  return Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: GestureDetector(
                      onTap: () => controller.applyPreset(preset),
                      onLongPress: () => _showPresetOptions(preset),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? accentPurple : bgColor,
                          border: Border.all(
                            color: isSelected
                                ? accentPurple
                                : const Color(0xFFE5E7EB),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12.w),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              preset.name,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : primaryColor,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              _getPresetSummary(preset),
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: isSelected
                                    ? Colors.white.withOpacity(0.8)
                                    : const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      );
    });
  }
  String _getPresetSummary(Preset preset) {
    try {
      final params = preset.paramsMap;
      final width = params['width'];
      final height = params['height'];
      final quality = params['quality'];
      return '${width}x$height • $quality%';
    } catch (e) {
      return 'Invalid preset';
    }
  }
  void _showPresetOptions(Preset preset) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 12.h),
            Container(
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2.h),
              ),
            ),
            SizedBox(height: 20.h),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Delete Preset'),
              onTap: () {
                Get.back();
                controller.deletePreset(preset.id!);
              },
            ),
            ListTile(
              leading: Icon(Icons.close, color: primaryColor),
              title: Text('Cancel'),
              onTap: () => Get.back(),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
  Widget _buildSizeSettings() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      padding: EdgeInsets.all(20.w),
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
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accentPurple.withOpacity(0.1),
                      accentGold.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Icon(Icons.tune, size: 20.w, color: accentPurple),
              ),
              SizedBox(width: 12.w),
              Text(
                'Resize Settings',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildSectionLabel('Quick Presets', Icons.speed),
          SizedBox(height: 12.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Obx(
              () => Row(
                children:
                    ['100%', '90%', '80%', '70%', '60%', '50%', '40%', '30%']
                        .map(
                          (preset) => Padding(
                            padding: EdgeInsets.only(right: 8.w),
                            child: _buildPresetBtn(preset),
                          ),
                        )
                        .toList(),
              ),
            ),
          ),
          _buildDivider(),
          _buildSectionLabel(
            'Custom Dimensions',
            Icons.photo_size_select_large,
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showInputDialog(
                    'Width',
                    controller.widthValue.value,
                    controller.onWidthChanged,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [bgColor, accentPurple.withOpacity(0.02)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: accentPurple.withOpacity(0.3),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.width_full,
                              size: 16.w,
                              color: accentPurple,
                            ),
                            SizedBox(width: 6.w),
                            Text(
                              'Width',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xFF6B7280),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Obx(
                          () => Text(
                            controller.widthValue.value,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'pixels',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: accentGold.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.w),
                ),
                child: Icon(Icons.close, size: 14.w, color: accentGold),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: GestureDetector(
                  onTap: () => _showInputDialog(
                    'Height',
                    controller.heightValue.value,
                    controller.onHeightChanged,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(14.w),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [bgColor, accentGold.withOpacity(0.02)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(
                        color: accentGold.withOpacity(0.3),
                        width: 1.5,
                      ),
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.height, size: 16.w, color: accentGold),
                            SizedBox(width: 6.w),
                            Text(
                              'Height',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xFF6B7280),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 6.h),
                        Obx(
                          () => Text(
                            controller.heightValue.value,
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          'pixels',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          _buildDivider(),
          _buildSectionLabel('Resize Type', Icons.aspect_ratio),
          SizedBox(height: 12.h),
          Obx(
            () => Row(
              children: ['Force', 'Fit', 'Scale'].map((type) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: type == 'Scale' ? 0 : 8.w),
                    child: _buildTypeBtn(type),
                  ),
                );
              }).toList(),
            ),
          ),
          _buildDivider(),
          _buildSectionLabel('Output Format', Icons.image),
          SizedBox(height: 12.h),
          Obx(
            () => Row(
              children: ['JPG', 'JPEG', 'WEBP', 'PNG'].map((format) {
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: format == 'PNG' ? 0 : 8.w),
                    child: _buildFormatBtn(format),
                  ),
                );
              }).toList(),
            ),
          ),
          _buildDivider(),
          _buildSectionLabel('Quality', Icons.high_quality),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Compression',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: const Color(0xFF9CA3AF),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accentPurple, accentGold],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12.w),
                ),
                child: Obx(
                  () => Text(
                    '${controller.qualityValue.value.toInt()}%',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Obx(
            () => SliderTheme(
              data: SliderThemeData(
                trackHeight: 6.h,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10.w),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 20.w),
                activeTrackColor: accentGold,
                inactiveTrackColor: const Color(0xFFE5E7EB),
                thumbColor: accentGold,
              ),
              child: Slider(
                value: controller.qualityValue.value,
                min: 0,
                max: 100,
                onChanged: controller.onQualityChange,
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Container(
          width: 3.w,
          height: 14.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [accentPurple, accentGold],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2.w),
          ),
        ),
        SizedBox(width: 8.w),
        Icon(icon, size: 16.w, color: accentPurple),
        SizedBox(width: 6.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    const Color(0xFFE5E7EB),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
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
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [accentPurple, accentPurple.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isActive ? null : bgColor,
          border: Border.all(
            color: isActive ? accentPurple : const Color(0xFFE5E7EB),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: accentPurple.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          preset,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.white : primaryColor,
          ),
        ),
      ),
    );
  }
  Widget _buildFormatBtn(String format) {
    final isActive = controller.selectedFormat.value == format;
    return GestureDetector(
      onTap: () => controller.onFormatTap(format),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [accentGold, accentGold.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isActive ? null : bgColor,
          border: Border.all(
            color: isActive ? accentGold : const Color(0xFFE5E7EB),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: accentGold.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            format,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.white : primaryColor,
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildTypeBtn(String type) {
    final isActive = controller.selectedResizeType.value == type;
    return GestureDetector(
      onTap: () => controller.onResizeTypeTap(type),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [accentPurple, accentPurple.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isActive ? null : bgColor,
          border: Border.all(
            color: isActive ? accentPurple : const Color(0xFFE5E7EB),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12.w),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: accentPurple.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            type,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.white : primaryColor,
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
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildActionBtn(
                    'Apply',
                    Icons.check,
                    true,
                    controller.onApplyTap,
                  ),
                  SizedBox(width: 8.w),
                  _buildActionBtn(
                    'Undo',
                    Icons.undo,
                    false,
                    controller.onUndoTap,
                  ),
                  SizedBox(width: 8.w),
                  _buildActionBtn(
                    'Save Preset',
                    Icons.bookmark_add,
                    false,
                    controller.showSavePresetDialog,
                  ),
                  SizedBox(width: 8.w),
                  _buildActionBtn(
                    'Select',
                    Icons.image,
                    false,
                    controller.onSelectTap,
                  ),
                  SizedBox(width: 8.w),
                  _buildActionBtn(
                    'Save',
                    Icons.save,
                    false,
                    controller.onSaveTap,
                    isSuccess: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildActionBtn(
    String label,
    IconData icon,
    bool isPrimary,
    VoidCallback onTap, {
    bool isSuccess = false,
  }) {
    Color bgColorBtn;
    Color borderColorBtn;
    Color textColorBtn;
    if (isPrimary) {
      bgColorBtn = accentPurple;
      borderColorBtn = accentPurple;
      textColorBtn = Colors.white;
    } else if (isSuccess) {
      bgColorBtn = successColor;
      borderColorBtn = successColor;
      textColorBtn = primaryColor;
    } else {
      bgColorBtn = bgColor;
      borderColorBtn = accentPurple;
      textColorBtn = primaryColor;
    }
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: bgColorBtn,
          border: Border.all(color: borderColorBtn, width: 2),
          borderRadius: BorderRadius.circular(12.w),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16.w, color: textColorBtn),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: textColorBtn,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCompareView() {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          color: Colors.white,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Obx(
                () => _buildCompareInfo(
                  'Original',
                  '${controller.originalWidth.value}x${controller.originalHeight.value}',
                  '${controller.originalSizeKB.value.toStringAsFixed(1)} kB',
                ),
              ),
              Icon(Icons.arrow_forward, color: accentPurple),
              Obx(() {
                final reduction = controller.originalSizeKB.value > 0
                    ? ((controller.originalSizeKB.value -
                                  controller.currentSizeKB.value) /
                              controller.originalSizeKB.value *
                              100)
                          .toStringAsFixed(0)
                    : '0';
                return _buildCompareInfo(
                  'Processed',
                  '${controller.widthValue.value}x${controller.heightValue.value}',
                  '${controller.currentSizeKB.value.toStringAsFixed(1)} kB\n↓ $reduction%',
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: Obx(() {
                  final original = controller.originalImage.value;
                  if (original == null) {
                    return Container(color: Colors.grey[300]);
                  }
                  return Image.file(original, fit: BoxFit.contain);
                }),
              ),
              Obx(() {
                final current = controller.currentImage.value;
                if (current == null) {
                  return SizedBox.shrink();
                }
                return ClipRect(
                  clipper: _SlideClipper(controller.compareSliderValue.value),
                  child: Image.file(current, fit: BoxFit.contain),
                );
              }),
              Obx(
                () => Positioned(
                  left: Get.width * controller.compareSliderValue.value - 2,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: accentGold),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.all(16.w),
          color: Colors.white,
          child: Column(
            children: [
              Text(
                'Slide to compare',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(
                () => SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 6.h,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 12.w),
                    overlayShape: RoundSliderOverlayShape(overlayRadius: 24.w),
                    activeTrackColor: accentGold,
                    inactiveTrackColor: const Color(0xFFE5E7EB),
                    thumbColor: accentGold,
                  ),
                  child: Slider(
                    value: controller.compareSliderValue.value,
                    min: 0,
                    max: 1,
                    onChanged: controller.onCompareSliderChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: const Color(0xFFE5E7EB))),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: controller.toggleCompareMode,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    decoration: BoxDecoration(
                      color: bgColor,
                      border: Border.all(color: accentPurple, width: 2),
                      borderRadius: BorderRadius.circular(12.w),
                    ),
                    child: Center(
                      child: Text(
                        'Back to Edit',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildCompareInfo(String label, String size, String fileSize) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: const Color(0xFF6B7280)),
        ),
        SizedBox(height: 4.h),
        Text(
          size,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: primaryColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          fileSize,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            color: accentPurple,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
class _SlideClipper extends CustomClipper<Rect> {
  final double slideValue;
  _SlideClipper(this.slideValue);
  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * slideValue, size.height);
  }
  @override
  bool shouldReclip(_SlideClipper oldClipper) {
    return oldClipper.slideValue != slideValue;
  }
}
