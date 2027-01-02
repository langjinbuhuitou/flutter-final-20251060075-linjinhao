// ============================================================
// 文件路径: lib/ai/recognition_service.dart
// 功能说明: 端侧 AI 图像识别（Google ML Kit Image Labeling）
//   - 模型内置在 APK 中，无需联网
//   - 不依赖 Google Play Services，华为等无 GMS 机型可用
//   - 识别结果映射为中文名称 + 自动匹配分类 + 建议保质期
// ============================================================

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

/// AI 识别结果
class RecognitionResult {
  final String name;
  final String? categoryKey;
  final int? suggestedShelfLife;
  final double confidence;
  final bool isManual;

  RecognitionResult({
    required this.name,
    this.categoryKey,
    this.suggestedShelfLife,
    required this.confidence,
    this.isManual = false,
  });

  factory RecognitionResult.lowConfidence({
    required String name,
    required double confidence,
  }) {
    return RecognitionResult(
      name: name,
      confidence: confidence,
      isManual: true,
    );
  }
}

/// 标签映射：中文名 + 分类 key + 建议保质期（天）
class _LabelInfo {
  final String zh;
  final String categoryKey;
  final int? shelfLife;
  const _LabelInfo(this.zh, this.categoryKey, [this.shelfLife]);
}

class RecognitionService {
  RecognitionService._();
  static final RecognitionService instance = RecognitionService._();

  ImageLabeler? _labeler;

  /// 阈值交给本地映射逻辑自己筛，这里放宽，避免模型给出一堆低分标签却被全部丢掉
  static const double _confidenceThreshold = 0.1;

  /// 中文映射标签可被采用的最低置信度，低于它的中文标签不如直接用手上最高分的那个
  static const double _mapAcceptThreshold = 0.2;

  /// 最近一次识别的失败原因（便于排查，UI 也可以提示）
  String? lastError;

  Future<void> init() async {
    _labeler ??= ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: _confidenceThreshold),
    );
  }

  /// 识别入口
  Future<RecognitionResult> recognize(File imageFile) async {
    lastError = null;
    try {
      if (!imageFile.existsSync()) {
        lastError = 'file_not_found: ${imageFile.path}';
        debugPrint('[AI] $lastError');
        return RecognitionResult.lowConfidence(name: '', confidence: 0);
      }
      final len = imageFile.lengthSync();
      if (len <= 0) {
        lastError = 'file_empty: ${imageFile.path}';
        debugPrint('[AI] $lastError');
        return RecognitionResult.lowConfidence(name: '', confidence: 0);
      }

      await init();
      final input = InputImage.fromFilePath(imageFile.path);
      final labels = await _labeler!.processImage(input);

      debugPrint('[AI] bytes=$len labels=${labels.length}');
      if (labels.isEmpty) {
        lastError = 'no_labels';
        return RecognitionResult.lowConfidence(name: '', confidence: 0);
      }

      labels.sort((a, b) => b.confidence.compareTo(a.confidence));
      debugPrint('[AI] top=' +
          labels.take(5).map((l) => '${l.label}(${l.confidence.toStringAsFixed(2)})').join(', '));

      // 优先在"能映射成中文且置信度尚可"的标签里挑，避免为一个 10% 的巧合标签
      // 丢掉 80% 的高分标签；实在没有可映射的，再退回置信度最高的那个
      ImageLabel? chosen;
      _LabelInfo? info;
      for (final l in labels) {
        final info0 = _labelMap[l.label.toLowerCase()];
        if (info0 != null && l.confidence >= _mapAcceptThreshold) {
          chosen = l;
          info = info0;
          break;
        }
      }
      if (chosen == null) {
        chosen = labels.first;
        info = _labelMap[chosen.label.toLowerCase()];
      }

      return RecognitionResult(
        name: info?.zh ?? chosen.label,
        categoryKey: info?.categoryKey,
        suggestedShelfLife: info?.shelfLife,
        confidence: chosen.confidence,
        isManual: chosen.confidence < 0.6,
      );
    } catch (e, st) {
      // 识别失败时降级为手动填写，不阻塞添加流程；但把原因记下来便于排查
      lastError = e.toString();
      debugPrint('[AI] recognize failed: $e');
      debugPrint('[AI] stack: $st');
      return RecognitionResult.lowConfidence(name: '', confidence: 0);
    }
  }

  Future<void> close() async {
    await _labeler?.close();
    _labeler = null;
  }
}

/// 常见标签 → 中文 / 分类 / 建议保质期
const Map<String, _LabelInfo> _labelMap = {
  // 食品饮料
  'food': _LabelInfo('食品', 'categoryFood', 7),
  'snack': _LabelInfo('零食', 'categoryFood', 60),
  'fruit': _LabelInfo('水果', 'categoryFood', 5),
  'vegetable': _LabelInfo('蔬菜', 'categoryFood', 5),
  'bread': _LabelInfo('面包', 'categoryFood', 3),
  'baked goods': _LabelInfo('烘焙食品', 'categoryFood', 3),
  'dessert': _LabelInfo('甜点', 'categoryFood', 3),
  'cake': _LabelInfo('蛋糕', 'categoryFood', 2),
  'meat': _LabelInfo('肉类', 'categoryFood', 2),
  'seafood': _LabelInfo('海鲜', 'categoryFood', 2),
  'dairy': _LabelInfo('乳制品', 'categoryFood', 7),
  'milk': _LabelInfo('牛奶', 'categoryFood', 7),
  'cheese': _LabelInfo('奶酪', 'categoryFood', 30),
  'egg': _LabelInfo('鸡蛋', 'categoryFood', 20),
  'drink': _LabelInfo('饮料', 'categoryDrink', 180),
  'beverage': _LabelInfo('饮料', 'categoryDrink', 180),
  'bottle': _LabelInfo('瓶装饮品', 'categoryDrink', 180),
  'can': _LabelInfo('罐装饮品', 'categoryDrink', 365),
  'coffee': _LabelInfo('咖啡', 'categoryDrink', 180),
  'tea': _LabelInfo('茶叶', 'categoryDrink', 365),
  'juice': _LabelInfo('果汁', 'categoryDrink', 180),
  'water': _LabelInfo('饮用水', 'categoryDrink', 365),
  'beer': _LabelInfo('啤酒', 'categoryDrink', 180),
  'wine': _LabelInfo('葡萄酒', 'categoryDrink', 1095),

  // 医药护理
  'medicine': _LabelInfo('药品', 'categoryMedicine', 730),
  'pill': _LabelInfo('药片', 'categoryMedicine', 730),
  'vitamin': _LabelInfo('维生素', 'categoryMedicine', 730),
  'cosmetics': _LabelInfo('化妆品', 'categoryCosmetic', 1095),
  'personal care': _LabelInfo('个人护理', 'categoryCosmetic', 1095),
  'perfume': _LabelInfo('香水', 'categoryCosmetic', 1095),
  'lipstick': _LabelInfo('口红', 'categoryCosmetic', 1095),
  'shampoo': _LabelInfo('洗发水', 'categoryCosmetic', 1095),
  'soap': _LabelInfo('香皂', 'categoryCosmetic', 1095),

  // 清洁工具
  'cleaning supply': _LabelInfo('清洁用品', 'categoryCleaning', 1095),
  'detergent': _LabelInfo('洗涤剂', 'categoryCleaning', 1095),
  'tool': _LabelInfo('工具', 'categoryTool'),
  'scissors': _LabelInfo('剪刀', 'categoryTool'),
  'knife': _LabelInfo('刀具', 'categoryTool'),

  // 衣物证件其他
  'clothing': _LabelInfo('衣物', 'categoryClothing'),
  'footwear': _LabelInfo('鞋子', 'categoryClothing'),
  'shoe': _LabelInfo('鞋子', 'categoryClothing'),
  'hat': _LabelInfo('帽子', 'categoryClothing'),
  'book': _LabelInfo('书籍', 'categoryDocument'),
  'document': _LabelInfo('证件文件', 'categoryDocument'),
  'toy': _LabelInfo('玩具', 'categoryOther'),
  'electronics': _LabelInfo('电子产品', 'categoryOther'),
  'mobile phone': _LabelInfo('手机', 'categoryOther'),
  'laptop': _LabelInfo('笔记本电脑', 'categoryOther'),

  // 包装与容器（ML Kit 对"拍物品"最常给出的标签）
  'jar': _LabelInfo('罐装食品', 'categoryFood', 365),
  'tin can': _LabelInfo('罐头', 'categoryFood', 365),
  'carton': _LabelInfo('纸盒包装', 'categoryFood', 180),
  'box': _LabelInfo('盒装物品', 'categoryOther'),
  'plastic bag': _LabelInfo('袋装物品', 'categoryOther'),
  'bag': _LabelInfo('袋装物品', 'categoryOther'),
  'package': _LabelInfo('包装物品', 'categoryOther'),

  // 餐具厨具
  'cup': _LabelInfo('杯子', 'categoryOther'),
  'bowl': _LabelInfo('碗', 'categoryOther'),
  'plate': _LabelInfo('盘子', 'categoryOther'),
  'tableware': _LabelInfo('餐具', 'categoryOther'),
  'cutlery': _LabelInfo('餐具', 'categoryOther'),
  'kitchen utensil': _LabelInfo('厨具', 'categoryOther'),

  // 日用
  'towel': _LabelInfo('毛巾', 'categoryOther'),
  'toiletries': _LabelInfo('洗漱用品', 'categoryCosmetic', 1095),
  'glasses': _LabelInfo('眼镜', 'categoryOther'),
  'watch': _LabelInfo('手表', 'categoryOther'),
  'wallet': _LabelInfo('钱包', 'categoryOther'),
  'key': _LabelInfo('钥匙', 'categoryOther'),
};
