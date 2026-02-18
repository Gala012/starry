import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../main.dart';
import 'starry_crop_logic.dart';
class StarryCropView extends GetView<StarryCropLogic> {
  const StarryCropView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      appBar: AppBar(
        title: Text('Crop'),
        actions: [
          Obx(() {
            if (controller.currentImage.value == null) {
              return SizedBox.shrink();
            }
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.aspect_ratio,
                    color: Colors.white,
                    size: 22.w,
                  ),
                  onPressed: _showRatioDialog,
                  tooltip: 'Aspect Ratio',
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: Colors.white, size: 22.w),
                  onPressed: controller.onResetTap,
                  tooltip: 'Reset',
                ),
              ],
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.currentImage.value == null) {
          return _buildSelectImageGuide();
        }
        return Column(
          children: [
            Expanded(child: _buildCropArea()),
            _buildBottomActions(),
          ],
        );
      }),
    );
  }
  void _showRatioDialog() {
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
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                'Select Aspect Ratio',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ),
            SizedBox(height: 24.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: _buildRatioGrid(),
            ),
            SizedBox(height: 24.h),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
  Widget _buildRatioGrid() {
    final ratios = [
      {'ratio': '1:1', 'width': 1.0, 'height': 1.0},
      {'ratio': '2:3', 'width': 2.0, 'height': 3.0},
      {'ratio': '3:2', 'width': 3.0, 'height': 2.0},
      {'ratio': '3:4', 'width': 3.0, 'height': 4.0},
      {'ratio': '4:3', 'width': 4.0, 'height': 3.0},
      {'ratio': '9:16', 'width': 9.0, 'height': 16.0},
      {'ratio': '16:9', 'width': 16.0, 'height': 9.0},
      {'ratio': '9:21', 'width': 9.0, 'height': 21.0},
      {'ratio': '10:16', 'width': 10.0, 'height': 16.0},
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: ratios.map((ratioData) {
          final ratio = ratioData['ratio'] as String;
          final width = ratioData['width'] as double;
          final height = ratioData['height'] as double;
          return Obx(() {
            final isSelected = controller.selectedRatio.value == ratio;
            return Padding(
              padding: EdgeInsets.only(right: 24.w),
              child: GestureDetector(
                onTap: () {
                  controller.onRatioTap(ratio);
                  Get.back();
                },
                child: _buildRatioItem(ratio, width, height, isSelected),
              ),
            );
          });
        }).toList(),
      ),
    );
  }
  Widget _buildRatioItem(
    String ratio,
    double width,
    double height,
    bool isSelected,
  ) {
    final maxSize = 60.0;
    final aspectRatio = width / height;
    double displayWidth, displayHeight;
    if (aspectRatio > 1) {
      displayWidth = maxSize;
      displayHeight = maxSize / aspectRatio;
    } else {
      displayHeight = maxSize;
      displayWidth = maxSize * aspectRatio;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 80.w,
          child: Center(
            child: Container(
              width: displayWidth.w,
              height: displayHeight.w,
              decoration: BoxDecoration(
                color: isSelected ? accentPurple : Colors.grey[400],
                borderRadius: BorderRadius.circular(4.w),
              ),
            ),
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          ratio,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? accentPurple : primaryColor,
          ),
        ),
      ],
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
              child: Icon(Icons.crop, size: 60.w, color: Colors.white),
            ),
            SizedBox(height: 32.h),
            Text(
              'Select an Image to Crop',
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
                'Choose a photo from your gallery to start cropping',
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
  Widget _buildCropArea() {
    return Obx(() {
      final displayImage = controller.currentImage.value;
      if (displayImage == null) {
        return SizedBox.shrink();
      }
      return Container(
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              controller.updateContainerSize(
                constraints.maxWidth,
                constraints.maxHeight,
              );
            });
            return ClipRRect(
              borderRadius: BorderRadius.circular(4.w),
              child: Stack(
                children: [
                  InteractiveViewer(
                    transformationController:
                        controller.transformationController,
                    minScale: 0.5,
                    maxScale: 4.0,
                    panEnabled: true,
                    scaleEnabled: true,
                    boundaryMargin: EdgeInsets.all(500),
                    constrained: false,
                    child: Container(
                      width: constraints.maxWidth,
                      color: Colors.black,
                      alignment: Alignment.center,
                      child: _buildImageWithMeasurement(
                        displayImage,
                        constraints,
                      ),
                    ),
                  ),
                  if (controller.currentImage.value != null)
                    _buildCropOverlay(),
                ],
              ),
            );
          },
        ),
      );
    });
  }
  Widget _buildImageWithMeasurement(
    File imageFile,
    BoxConstraints constraints,
  ) {
    return Image.file(
      imageFile,
      fit: BoxFit.fitWidth,
      width: constraints.maxWidth,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (frame == null) return child;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
          if (renderBox != null && renderBox.hasSize) {
            final displayRect = Rect.fromLTWH(
              0,
              0,
              renderBox.size.width,
              renderBox.size.height,
            );
            controller.updateImageDisplayRect(displayRect);
          }
        });
        return child;
      },
    );
  }
  Widget _buildCropOverlay() {
    return Obx(() {
      if (controller.cropBoxWidth.value == 0 ||
          controller.cropBoxHeight.value == 0) {
        return const SizedBox.shrink();
      }
      final cropLeft = controller.cropBoxLeft.value;
      final cropTop = controller.cropBoxTop.value;
      final cropBoxWidth = controller.cropBoxWidth.value;
      final cropBoxHeight = controller.cropBoxHeight.value;
      return Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _CropMaskPainter(
                  cropRect: Rect.fromLTWH(
                    cropLeft,
                    cropTop,
                    cropBoxWidth,
                    cropBoxHeight,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: cropLeft,
            top: cropTop,
            width: cropBoxWidth,
            height: cropBoxHeight,
            child: GestureDetector(
              onScaleStart: controller.onCropBoxScaleStart,
              onScaleUpdate: controller.onCropBoxScaleUpdate,
              behavior: HitTestBehavior.opaque,
              child: Stack(
                children: [
                  IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: accentGold, width: 3),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Column(
                      children: List.generate(
                        3,
                        (i) => Expanded(
                          child: Row(
                            children: List.generate(
                              3,
                              (j) => Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: accentGold.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: -12.w,
                    left: -12.w,
                    child: IgnorePointer(child: _buildHandle()),
                  ),
                  Positioned(
                    top: -12.w,
                    right: -12.w,
                    child: IgnorePointer(child: _buildHandle()),
                  ),
                  Positioned(
                    bottom: -12.w,
                    left: -12.w,
                    child: IgnorePointer(child: _buildHandle()),
                  ),
                  Positioned(
                    bottom: -12.w,
                    right: -12.w,
                    child: IgnorePointer(child: _buildHandle()),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
  Widget _buildHandle() {
    return Container(
      width: 24.w,
      height: 24.w,
      decoration: BoxDecoration(
        color: accentGold,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
      ),
    );
  }
  Widget _buildBottomActions() {
    return Obx(() {
      final isProcessing = controller.isProcessing.value;
      final hasImage = controller.currentImage.value != null;
      return Container(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: isProcessing || !hasImage ? null : controller.onCropTap,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  decoration: BoxDecoration(
                    color: isProcessing || !hasImage
                        ? accentPurple.withOpacity(0.5)
                        : accentPurple,
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isProcessing)
                        SizedBox(
                          width: 20.w,
                          height: 20.w,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      else
                        Icon(Icons.crop, size: 20.w, color: Colors.white),
                      SizedBox(width: 8.w),
                      Text(
                        'Crop',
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
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: GestureDetector(
                onTap: isProcessing ? null : controller.onSelectTap,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  decoration: BoxDecoration(
                    color: isProcessing
                        ? Colors.white.withOpacity(0.1)
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.image, size: 20.w, color: Colors.white),
                      SizedBox(width: 8.w),
                      Text(
                        'Select',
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
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: GestureDetector(
                onTap: isProcessing || !hasImage ? null : controller.onSaveTap,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  decoration: BoxDecoration(
                    color: isProcessing || !hasImage
                        ? successColor.withOpacity(0.5)
                        : successColor,
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.save, size: 20.w, color: primaryColor),
                      SizedBox(width: 8.w),
                      Text(
                        'Save',
                        style: TextStyle(
                          fontSize: 16.sp,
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
    });
  }
}
class _CropMaskPainter extends CustomPainter {
  final Rect cropRect;
  _CropMaskPainter({required this.cropRect});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, cropRect.top), paint);
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        cropRect.bottom,
        size.width,
        size.height - cropRect.bottom,
      ),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(0, cropRect.top, cropRect.left, cropRect.height),
      paint,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        cropRect.right,
        cropRect.top,
        size.width - cropRect.right,
        cropRect.height,
      ),
      paint,
    );
  }
  @override
  bool shouldRepaint(covariant _CropMaskPainter oldDelegate) {
    return oldDelegate.cropRect != cropRect;
  }
}
