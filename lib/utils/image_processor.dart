import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'index.dart';
enum ResizeType {
  force,
  fit,
  scale,
}
enum OutputFormat { jpg, jpeg, webp, png }
class ImageProcessor {
  static final SettingsManager _settingsManager = SettingsManager();
  static Future<File?> resizeImage({
    required File imageFile,
    required int width,
    required int height,
    required ResizeType resizeType,
    required int quality,
    required OutputFormat format,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        errorToast('Failed to decode image');
        return null;
      }
      img.Image resizedImage;
      switch (resizeType) {
        case ResizeType.force:
          resizedImage = img.copyResize(
            image,
            width: width,
            height: height,
            interpolation: img.Interpolation.linear,
          );
          break;
        case ResizeType.fit:
          resizedImage = img.copyResize(
            image,
            width: width,
            height: height,
            maintainAspect: true,
            interpolation: img.Interpolation.linear,
          );
          break;
        case ResizeType.scale:
          final scale = width / image.width;
          final newHeight = (image.height * scale).round();
          resizedImage = img.copyResize(
            image,
            width: width,
            height: newHeight,
            interpolation: img.Interpolation.linear,
          );
          break;
      }
      Uint8List? encodedBytes;
      String extension;
      switch (format) {
        case OutputFormat.jpg:
        case OutputFormat.jpeg:
          encodedBytes = Uint8List.fromList(
            img.encodeJpg(resizedImage, quality: quality),
          );
          extension = 'jpg';
          break;
        case OutputFormat.png:
          encodedBytes = Uint8List.fromList(img.encodePng(resizedImage));
          extension = 'png';
          break;
        case OutputFormat.webp:
          encodedBytes = Uint8List.fromList(
            img.encodeJpg(resizedImage, quality: quality),
          );
          extension = 'jpg';
          break;
      }
      final tempDir = await getTemporaryDirectory();
      final tempFileName =
          'temp_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final tempFile = File(path.join(tempDir.path, tempFileName));
      await tempFile.writeAsBytes(encodedBytes);
      return tempFile;
    } catch (e) {
      errorToast('Failed to resize image: $e');
      return null;
    }
  }
  static Future<File?> rotateImage({
    required File imageFile,
    required int angle,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        errorToast('Failed to decode image');
        return null;
      }
      img.Image rotatedImage;
      switch (angle) {
        case 90:
          rotatedImage = img.copyRotate(image, angle: 90);
          break;
        case 180:
          rotatedImage = img.copyRotate(image, angle: 180);
          break;
        case 270:
          rotatedImage = img.copyRotate(image, angle: 270);
          break;
        default:
          rotatedImage = image;
      }
      final encodedBytes = Uint8List.fromList(img.encodeJpg(rotatedImage));
      final tempDir = await getTemporaryDirectory();
      final tempFileName = 'temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final tempFile = File(path.join(tempDir.path, tempFileName));
      await tempFile.writeAsBytes(encodedBytes);
      return tempFile;
    } catch (e) {
      errorToast('Failed to rotate image: $e');
      return null;
    }
  }
  static Future<File?> flipImage({
    required File imageFile,
    required bool horizontal,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        errorToast('Failed to decode image');
        return null;
      }
      img.Image flippedImage;
      if (horizontal) {
        flippedImage = img.flipHorizontal(image);
      } else {
        flippedImage = img.flipVertical(image);
      }
      final encodedBytes = Uint8List.fromList(img.encodeJpg(flippedImage));
      final tempDir = await getTemporaryDirectory();
      final tempFileName = 'temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final tempFile = File(path.join(tempDir.path, tempFileName));
      await tempFile.writeAsBytes(encodedBytes);
      return tempFile;
    } catch (e) {
      errorToast('Failed to flip image: $e');
      return null;
    }
  }
  static Future<File?> saveImage({
    required File imageFile,
    required int width,
    required int height,
    required String extension,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final fileName = _settingsManager.generateFileName(
        width: width,
        height: height,
        extension: extension,
      );
      final customPath = _settingsManager.getCustomOutputDirectory();
      if (Platform.isIOS) {
        final result = await ImageGallerySaver.saveImage(
          bytes,
          quality: 100,
          name: fileName.replaceAll('.${extension}', ''),
          isReturnImagePathOfIOS: true,
        );
        if (result != null && result['isSuccess'] == true) {
          successToast('Image saved to Photos');
          return imageFile;
        } else {
          errorToast('Failed to save image to Photos');
          return null;
        }
      } else {
        String? albumName;
        if (customPath.contains('Pictures') ||
            customPath.contains('StarryBrush')) {
          albumName = 'Pictures/StarryBrush';
        } else if (customPath.contains('DCIM')) {
          albumName = 'DCIM/ResizedImages';
        } else if (customPath.contains('Documents')) {
          albumName = 'Documents';
        } else {
          albumName = 'Pictures/StarryBrush';
        }
        final result = await ImageGallerySaver.saveImage(
          bytes,
          quality: 100,
          name: fileName.replaceAll('.${extension}', ''),
        );
        if (result != null && result['isSuccess'] == true) {
          final displayName = albumName.split('/').last;
          successToast('Image saved to $displayName');
          final savedPath = result['filePath'] as String?;
          if (savedPath != null) {
            return File(savedPath);
          }
          return imageFile;
        } else {
          errorToast('Failed to save image to gallery');
          return null;
        }
      }
    } catch (e) {
      errorToast('Failed to save image: $e');
      return null;
    }
  }
  static Future<File?> compressToSize({
    required File imageFile,
    required int targetSizeKB,
    required OutputFormat format,
    required bool keepExif,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        errorToast('Failed to decode image');
        return null;
      }
      int minQuality = 1;
      int maxQuality = 100;
      Uint8List? bestResult;
      while (minQuality <= maxQuality) {
        final quality = (minQuality + maxQuality) ~/ 2;
        Uint8List encodedBytes;
        switch (format) {
          case OutputFormat.jpg:
          case OutputFormat.jpeg:
            encodedBytes = Uint8List.fromList(
              img.encodeJpg(image, quality: quality),
            );
            break;
          case OutputFormat.png:
            encodedBytes = Uint8List.fromList(img.encodePng(image));
            break;
          case OutputFormat.webp:
            encodedBytes = Uint8List.fromList(
              img.encodeJpg(image, quality: quality),
            );
            break;
        }
        final sizeKB = encodedBytes.length / 1024;
        if (sizeKB <= targetSizeKB) {
          bestResult = encodedBytes;
          minQuality = quality + 1;
        } else {
          maxQuality = quality - 1;
        }
      }
      if (bestResult == null) {
        errorToast('Cannot compress to target size');
        return null;
      }
      final tempDir = await getTemporaryDirectory();
      final extension = format == OutputFormat.png ? 'png' : 'jpg';
      final tempFileName =
          'temp_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final tempFile = File(path.join(tempDir.path, tempFileName));
      await tempFile.writeAsBytes(bestResult);
      return tempFile;
    } catch (e) {
      errorToast('Failed to compress image: $e');
      return null;
    }
  }
  static Future<File?> cropImage({
    required File imageFile,
    required int x,
    required int y,
    required int width,
    required int height,
    int quality = 85,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        errorToast('Failed to decode image');
        return null;
      }
      final cropX = x.clamp(0, image.width);
      final cropY = y.clamp(0, image.height);
      final cropWidth = width.clamp(1, image.width - cropX);
      final cropHeight = height.clamp(1, image.height - cropY);
      final croppedImage = img.copyCrop(
        image,
        x: cropX,
        y: cropY,
        width: cropWidth,
        height: cropHeight,
      );
      final encodedBytes = Uint8List.fromList(
        img.encodeJpg(croppedImage, quality: quality),
      );
      final tempDir = await getTemporaryDirectory();
      final tempFileName = 'temp_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final tempFile = File(path.join(tempDir.path, tempFileName));
      await tempFile.writeAsBytes(encodedBytes);
      return tempFile;
    } catch (e) {
      errorToast('Failed to crop image: $e');
      return null;
    }
  }
  static Future<Map<String, dynamic>?> getImageInfo(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        return null;
      }
      final fileStat = await imageFile.stat();
      final sizeKB = fileStat.size / 1024;
      return {
        'width': image.width,
        'height': image.height,
        'sizeKB': sizeKB,
        'sizeMB': sizeKB / 1024,
      };
    } catch (e) {
      return null;
    }
  }
  static Future<String> generateThumbnail({
    required File imageFile,
    int maxSize = 200,
  }) async {
    try {
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) {
        return '';
      }
      int thumbnailWidth;
      int thumbnailHeight;
      if (image.width > image.height) {
        thumbnailWidth = maxSize;
        thumbnailHeight = (maxSize * image.height / image.width).round();
      } else {
        thumbnailHeight = maxSize;
        thumbnailWidth = (maxSize * image.width / image.height).round();
      }
      final thumbnail = img.copyResize(
        image,
        width: thumbnailWidth,
        height: thumbnailHeight,
        interpolation: img.Interpolation.linear,
      );
      final thumbnailBytes = Uint8List.fromList(
        img.encodeJpg(thumbnail, quality: 80),
      );
      final base64String = base64Encode(thumbnailBytes);
      return 'data:image/jpeg;base64,$base64String';
    } catch (e) {
      return '';
    }
  }
}
