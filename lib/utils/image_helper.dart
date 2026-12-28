// ============================================================
// 文件路径: lib/utils/image_helper.dart
// 功能说明: 图片选择 + 本地压缩（避免原图过大）
// 对应知识点: 《Flutter实战》第11章 图片与组件
// ============================================================

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ImageHelper {
  ImageHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// 拍照
  static Future<String?> takePhoto() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 80,
    );
    return file?.path;
  }

  /// 从相册选择
  static Future<String?> pickFromGallery() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 80,
    );
    return file?.path;
  }

  /// 压缩图片到应用私有目录，返回新路径
  static Future<String?> compressAndSave(String sourcePath) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final filename =
          'img_${DateTime.now().millisecondsSinceEpoch}${p.extension(sourcePath)}';
      final targetPath = p.join(dir.path, 'images', filename);

      await FlutterImageCompress.compressAndGetFile(
        sourcePath,
        targetPath,
        quality: 70,
        minWidth: 1024,
        minHeight: 1024,
      );

      // 如果压缩失败，复制原文件
      if (!File(targetPath).existsSync()) {
        await Directory(p.dirname(targetPath)).create(recursive: true);
        await File(sourcePath).copy(targetPath);
      }
      return targetPath;
    } catch (e) {
      return sourcePath; // 压缩失败返回原路径
    }
  }

  static Future<Uint8List?> compressBytes(File file) async {
    return FlutterImageCompress.compressWithFile(
      file.absolute.path,
      quality: 60,
      minWidth: 640,
      minHeight: 640,
    );
  }
}
