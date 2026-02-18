import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_home_logic.dart';
class StarryHomeView extends GetView<StarryHomeLogic> {
  const StarryHomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        centerTitle: false,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, color: accentGold, size: 24.w),
            SizedBox(width: 8.w),
            Text(
              'StarryBrush',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.history, color: Colors.white, size: 22.w),
            onPressed: controller.onHistoryTap,
          ),
          IconButton(
            icon: Icon(Icons.settings, color: Colors.white, size: 22.w),
            onPressed: controller.onSettingsTap,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 24.h,
        ).copyWith(bottom: 40.h),
        children: [
          _buildFeatureCard(
            icon: Icons.photo_size_select_large,
            iconGradient: [const Color(0xFFA78BFA), const Color(0xFFC4B5FD)],
            title: 'Resize Single Image',
            desc: 'Modify the size of a single image',
            onTap: controller.onResizeSingleTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.layers,
            iconGradient: [const Color(0xFFFBEF5A), const Color(0xFFFFE57E)],
            title: 'Batch Resize',
            desc: 'Batch resize selected images',
            onTap: controller.onResizeBatchTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.scale,
            iconGradient: [const Color(0xFFA7F3D0), const Color(0xFF6EE7B7)],
            title: 'Resize by Size',
            desc: 'Resize images to a specified size (KB)',
            onTap: controller.onResizeBySizeTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.label_off,
            iconGradient: [const Color(0xFFFCA5A5), const Color(0xFFFCD34D)],
            title: 'Remove EXIF Data',
            desc: 'Delete EXIF metadata from images',
            onTap: controller.onRemoveExifTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.crop,
            iconGradient: [const Color(0xFF93C5FD), const Color(0xFF60A5FA)],
            title: 'Crop',
            desc: 'Crop images to any size',
            onTap: controller.onCropTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.image,
            iconGradient: [const Color(0xFFFDE68A), const Color(0xFFFCD34D)],
            title: 'Preview Image',
            desc: 'Preview any image type: GIF, SVG, and more',
            onTap: controller.onPreviewImageTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.colorize,
            iconGradient: [const Color(0xFFF9A8D4), const Color(0xFFEC4899)],
            title: 'Color Picker',
            desc: 'Pick colors from images and copy or share',
            onTap: controller.onColorPickerTap,
          ),
          SizedBox(height: 16.h),
          _buildFeatureCard(
            icon: Icons.palette,
            iconGradient: [const Color(0xFFC084FC), const Color(0xFFA78BFA)],
            title: 'Color Palette',
            desc: 'Generate color palette from images',
            onTap: controller.onColorPaletteTap,
          ),
        ],
      ),
    );
  }
  Widget _buildFeatureCard({
    required IconData icon,
    required List<Color> iconGradient,
    required String title,
    required String desc,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.w),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14.w),
                gradient: LinearGradient(
                  colors: iconGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 28.w),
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
                      fontSize: 13.sp,
                      color: const Color(0xFF6B7280),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: accentPurple, size: 20.w),
          ],
        ),
      ),
    );
  }
}
