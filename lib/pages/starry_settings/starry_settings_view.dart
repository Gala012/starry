import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_settings_logic.dart';
class StarrySettingsView extends GetView<StarrySettingsLogic> {
  const StarrySettingsView({super.key});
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
          'Settings',
          style: TextStyle(color: Colors.white, fontSize: 16.sp, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView(
        children: [
          _buildSectionHeader('OUTPUT SETTINGS'),
          _buildSettingsSection([
            Obx(() {
              String displayDesc;
              if (Platform.isIOS) {
                if (controller.outputDirectoryType.value == 'Documents') {
                  displayDesc = 'Saved to Photos app';
                } else if (controller.outputDirectoryType.value == 'Pictures') {
                  displayDesc = 'Saved to Photos app';
                } else if (controller.outputDirectoryType.value == 'DCIM') {
                  displayDesc = 'Saved to Photos app';
                } else if (controller.outputDirectoryType.value == 'Custom' && controller.customOutputPath.value.isNotEmpty) {
                  displayDesc = 'Saved to Photos app';
                } else {
                  displayDesc = 'Saved to Photos app';
                }
              } else {
                if (controller.outputDirectoryType.value == 'Documents') {
                  displayDesc = 'Android/data/.../Documents';
                } else if (controller.outputDirectoryType.value == 'Pictures') {
                  displayDesc = 'Android/data/.../Pictures/StarryBrush';
                } else if (controller.outputDirectoryType.value == 'DCIM') {
                  displayDesc = 'Android/data/.../DCIM/ResizedImages';
                } else if (controller.outputDirectoryType.value == 'Custom' && controller.customOutputPath.value.isNotEmpty) {
                  displayDesc = controller.customOutputPath.value;
                } else {
                  displayDesc = 'Android/data/.../Pictures/StarryBrush';
                }
              }
              return _buildSettingItem(
                icon: Icons.folder,
                iconGradient: [accentPurple, const Color(0xFFC4B5FD)],
                title: 'Output Directory',
                desc: displayDesc,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.outputDirectoryType.value,
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600, color: accentPurple),
                    ),
                    SizedBox(width: 4.w),
                    Icon(Icons.chevron_right, size: 18.w, color: accentPurple),
                  ],
                ),
                onTap: controller.onOutputDirectoryTap,
              );
            }),
          ]),
          _buildSectionHeader('FILE NAMING'),
          _buildSettingsSection([
            _buildSettingItem(
              icon: Icons.edit,
              iconGradient: [accentGold, const Color(0xFFFFE57E)],
              title: 'File Name Prefix',
              desc: 'Customize output filename template',
              trailing: Icon(Icons.chevron_right, size: 18.w, color: accentPurple),
              onTap: controller.onFileNamePrefixTap,
            ),
          ]),
          _buildFileNamePreview(),
          _buildSettingsSection([
            _buildSettingItem(
              icon: Icons.straighten,
              iconGradient: [successColor, const Color(0xFF6EE7B7)],
              title: 'Add File Dimensions',
              desc: 'Include width and height in filename',
              trailing: Obx(() => _buildToggle(controller.addDimensions.value)),
              onTap: controller.onAddDimensionsToggle,
            ),
          ]),
          _buildSectionHeader('IMAGE SELECTION'),
          _buildImageSourceSection(),
          _buildSectionHeader('ABOUT'),
          _buildSettingsSection([
            _buildSettingItem(
              icon: Icons.star,
              iconGradient: [accentGold, const Color(0xFFFFE57E)],
              title: 'StarryBrush',
              desc: 'Version 1.0.0',
              trailing: null,
              onTap: null,
            ),
          ]),
          SizedBox(height: 32.h),
        ],
      ),
    );
  }
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(32.w, 24.h, 32.w, 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          color: accentPurple,
          letterSpacing: 0.05,
        ),
      ),
    );
  }
  Widget _buildSettingsSection(List<Widget> items) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
      child: Column(children: items),
    );
  }
  Widget _buildSettingItem({
    required IconData icon,
    required List<Color> iconGradient,
    required String title,
    required String desc,
    required Widget? trailing,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10.w),
                gradient: LinearGradient(
                  colors: iconGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                icon,
                color: iconGradient[0] == accentGold || iconGradient[0] == successColor
                    ? primaryColor
                    : Colors.white,
                size: 20.w,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }
  Widget _buildToggle(bool isOn) {
    return Container(
      width: 50.w,
      height: 28.h,
      decoration: BoxDecoration(
        color: isOn ? successColor : const Color(0xFFD1D5DB),
        borderRadius: BorderRadius.circular(14.h),
      ),
      child: AnimatedAlign(
        duration: const Duration(milliseconds: 200),
        alignment: isOn ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 24.w,
          height: 24.w,
          margin: EdgeInsets.all(2.w),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildFileNamePreview() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: accentPurple.withOpacity(0.3), width: 2, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(10.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preview:',
            style: TextStyle(
              fontSize: 11.sp,
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: 6.h),
          Obx(() => Text(
            controller.previewFileName.value,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: primaryColor,
              fontFamily: 'Courier New',
            ),
          )),
        ],
      ),
    );
  }
  Widget _buildImageSourceSection() {
    final sources = [
      {
        'label': 'Gallery',
        'desc': 'Pick images from device photo gallery. Standard image picker.',
      },
      {
        'label': 'File Manager',
        'desc': 'Browse files using system file picker. (Android only - same as Gallery on iOS)',
      },
    ];
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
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
          Container(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.w),
                    gradient: LinearGradient(
                      colors: [const Color(0xFF93C5FD), const Color(0xFF60A5FA)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(Icons.image, color: Colors.white, size: 20.w),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Image Source',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                          color: primaryColor,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Choose default image picker',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            child: Column(
              children: sources.asMap().entries.map((entry) {
                final index = entry.key;
                final source = entry.value;
                return Obx(() {
                  final isSelected = controller.selectedSource.value == source['label'];
                  return Padding(
                    padding: EdgeInsets.only(bottom: index < sources.length - 1 ? 8.h : 0),
                    child: _buildRadioOption(
                      source['label']!,
                      source['desc']!,
                      isSelected,
                      () => controller.onSourceTap(source['label']!),
                    ),
                  );
                });
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildRadioOption(String label, String desc, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : bgColor,
          border: Border.all(
            color: isSelected ? accentPurple : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(10.w),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20.w,
              height: 20.w,
              margin: EdgeInsets.only(top: 2.h),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? accentPurple : const Color(0xFFD1D5DB),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: accentPurple,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
