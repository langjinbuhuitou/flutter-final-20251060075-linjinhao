// ============================================================
// 文件路径: lib/pages/item/add_item_page.dart
// 功能说明: 添加/编辑物品页（复用）
// 包含: 图片选择区、表单、分类选择、三级位置选择、AI 识别浮层
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home_stocker/ai/recognition_service.dart';
import 'package:home_stocker/db/item_dao.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/models/item.dart';
import 'package:home_stocker/providers/category_provider.dart';
import 'package:home_stocker/providers/item_provider.dart';
import 'package:home_stocker/providers/location_provider.dart';
import 'package:home_stocker/utils/image_helper.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class AddItemPage extends StatefulWidget {
  final int? itemId; // null=新增，非null=编辑
  const AddItemPage({super.key, this.itemId});

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  final _formKey = GlobalKey<FormState>();

  // 表单值
  final _nameCtrl = TextEditingController();
  final _remarkCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController(text: '1');

  String? _imagePath;
  int? _categoryId;
  int? _locationId;
  DateTime? _purchaseDate;
  DateTime? _expireDate;

  bool _isRecognizing = false;
  RecognitionResult? _recognitionResult;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<CategoryProvider>().fetchAll();
      context.read<LocationProvider>().fetchAll();
      if (widget.itemId != null) {
        final item = await ItemDao().getById(widget.itemId!);
        if (item != null && mounted) {
          setState(() {
            _nameCtrl.text = item.name;
            _imagePath = item.imagePath;
            _categoryId = item.categoryId;
            _locationId = item.locationId;
            _quantityCtrl.text = '${item.quantity}';
            _remarkCtrl.text = item.remark ?? '';
            _tagsCtrl.text = item.tags ?? '';
            if (item.purchaseDate != null) {
              _purchaseDate =
                  DateTime.fromMillisecondsSinceEpoch(item.purchaseDate!);
            }
            if (item.expireDate != null) {
              _expireDate =
                  DateTime.fromMillisecondsSinceEpoch(item.expireDate!);
            }
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final categories = context.watch<CategoryProvider>().categories;
    final locations = context.watch<LocationProvider>().locations;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.itemId != null
            ? (l10n?.t('editItemTitle') ?? 'Edit')
            : (l10n?.t('addItemTitle') ?? 'Add')),
        actions: [
          // 编辑模式提供删除入口
          if (widget.itemId != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: l10n?.t('delete') ?? '删除',
              onPressed: _confirmDelete,
            ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ===== 图片区 =====
                _buildImagePicker(l10n),
                const SizedBox(height: 16),

                // ===== 名称 =====
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: l10n?.t('itemName') ?? 'Name',
                    hintText: l10n?.t('itemNameHint') ?? 'Input name',
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? (l10n?.t('itemNameHint') ?? 'Required') : null,
                ),
                const SizedBox(height: 12),

                // ===== 分类 =====
                _buildCategorySelector(categories, l10n),
                const SizedBox(height: 12),

                // ===== 位置 =====
                _buildLocationSelector(locations, l10n),
                const SizedBox(height: 12),

                // ===== 日期 =====
                _buildDatePickers(l10n),
                const SizedBox(height: 12),

                // ===== 数量 =====
                TextFormField(
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n?.t('itemQuantity') ?? 'Qty',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // ===== 标签 =====
                TextFormField(
                  controller: _tagsCtrl,
                  decoration: InputDecoration(
                    labelText: l10n?.t('itemTags') ?? 'Tags',
                    hintText: l10n?.t('itemTagsHint') ?? 'Comma separated',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // ===== 备注 =====
                TextFormField(
                  controller: _remarkCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n?.t('itemRemark') ?? 'Remark',
                    hintText: l10n?.t('itemRemarkHint') ?? 'Notes',
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // ===== 保存按钮 =====
                FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: Text(l10n?.t('save') ?? 'Save'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                  ),
                ),
              ],
            ),
          ),
          // ===== AI 识别加载遮罩 =====
          if (_isRecognizing)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
          // ===== AI 识别结果浮层 =====
          if (_recognitionResult != null)
            _buildRecognitionSheet(l10n),
        ],
      ),
    );
  }

  // ===== 图片选择 =====
  Widget _buildImagePicker(AppLocalization? l10n) {
    return Column(
      children: [
        GestureDetector(
          onTap: _pickImage,
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: _imagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    // 注意：FileImage 是 ImageProvider 不是 Widget，必须用 Image.file 包裹
                    child: Image.file(
                      File(_imagePath!),
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image_outlined, size: 48),
                      ),
                    ),
                  )
                : Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_a_photo,
                            size: 48,
                            color: Theme.of(context).colorScheme.outline),
                        const SizedBox(height: 8),
                        Text(l10n?.t('itemImage') ?? 'Photo'),
                      ],
                    ),
                  ),
          ),
        ),
        if (_imagePath != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.camera_alt),
                label: Text(l10n?.t('takePhoto') ?? 'Photo'),
                onPressed: _pickImage,
              ),
              TextButton.icon(
                icon: const Icon(Icons.image),
                label: Text(l10n?.t('pickFromGallery') ?? 'Gallery'),
                onPressed: () async {
                  final path = await ImageHelper.pickFromGallery();
                  if (path != null) {
                    await _handleImagePicked(path);
                  }
                },
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final path = await ImageHelper.takePhoto();
    if (path != null) await _handleImagePicked(path);
  }

  /// 选中图片后自动触发 AI 识别
  Future<void> _handleImagePicked(String sourcePath) async {
    final compressed = await ImageHelper.compressAndSave(sourcePath);
    if (!mounted) return;
    setState(() => _imagePath = compressed);
    if (compressed == null) return;

    // 尝试 AI 识别
    setState(() => _isRecognizing = true);
    final result = await RecognitionService.instance.recognize(File(compressed));
    if (!mounted) return;
    setState(() {
      _isRecognizing = false;
      _recognitionResult = result;
    });

    // 识别成功：自动填入名称（不覆盖用户已输入的内容）
    if (result.name.isNotEmpty && _nameCtrl.text.trim().isEmpty) {
      _nameCtrl.text = result.name;
    }

    // 根据识别结果自动匹配分类
    if (result.categoryKey != null) {
      final cats = context.read<CategoryProvider>().categories;
      for (final c in cats) {
        if (c.name == result.categoryKey) {
          setState(() => _categoryId = c.id as int?);
          break;
        }
      }
    }

    // 有建议保质期且未设置到期日期时，自动推算到期日
    if (result.suggestedShelfLife != null && _expireDate == null) {
      setState(() {
        _expireDate =
            DateTime.now().add(Duration(days: result.suggestedShelfLife!));
      });
    }
  }

  // ===== 分类选择器 =====
  Widget _buildCategorySelector(categories, AppLocalization? l10n) {
    return DropdownButtonFormField<int?>(
      value: _categoryId,
      decoration: InputDecoration(
        labelText: l10n?.t('itemCategory') ?? 'Category',
        border: const OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem<int?>(value: null, child: Text('-')),
        // 必须显式指定泛型 <int?>，否则运行时报
        // "DropdownMenuItem<Object> is not a subtype of DropdownMenuItem<int?>" 红屏
        ...categories.map((c) => DropdownMenuItem<int?>(
              value: c.id as int?,
              child: Text(context.tr(c.name)),
            )),
      ],
      onChanged: (v) => setState(() => _categoryId = v),
    );
  }

  // ===== 位置选择器 =====
  Widget _buildLocationSelector(locations, AppLocalization? l10n) {
    return InkWell(
      onTap: _showLocationPicker,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: l10n?.t('itemLocation') ?? 'Location',
          border: const OutlineInputBorder(),
        ),
        child: Text(_locationId != null
            ? (_locationPathById(locations) ?? '-')
            : '-'),
      ),
    );
  }

  /// 按 id 拼出位置完整路径（房间 / 柜体 / 层），并逐段翻译
  String? _locationPathById(locations) {
    final byId = <int, dynamic>{};
    for (final l in locations) {
      byId[l.id as int] = l;
    }
    var cur = byId[_locationId];
    if (cur == null) return null;
    final parts = <String>[];
    while (cur != null) {
      parts.insert(0, context.tr(cur.name as String?));
      final pid = cur.parentId as int?;
      cur = pid == null ? null : byId[pid];
    }
    return parts.join(' / ');
  }

  /// 三级级联选择：房间 → 柜体 → 层（每级都可"就用这里"提前结束）
  Future<void> _showLocationPicker() async {
    final locations = context.read<LocationProvider>().locations;
    int? curId;

    while (true) {
      final children = locations
          .where((l) => (l.parentId as int?) == curId)
          .toList();
      if (children.isEmpty) break;

      // 判断当前应该选哪一级
      String levelTitle;
      if (curId == null) {
        levelTitle = '选择房间';
      } else {
        var lv = 2;
        for (final l in locations) {
          if (l.id == curId) {
            lv = l.level as int;
            break;
          }
        }
        levelTitle = lv == 2 ? '选择柜体' : '选择层';
      }

      final result = await showDialog<int>(
        context: context,
        builder: (dCtx) => SimpleDialog(
          title: Text(levelTitle),
          children: [
            // 已在某一层时，可以直接选用当前位置
            if (curId != null)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(dCtx, -1),
                child: const Row(children: [
                  Icon(Icons.check_circle_outline, size: 18),
                  SizedBox(width: 8),
                  Text('就用这里'),
                ]),
              ),
            ...children.map((l) => SimpleDialogOption(
                  onPressed: () => Navigator.pop(dCtx, l.id as int),
                  child: Row(
                    children: [
                      Expanded(child: Text(dCtx.tr(l.name as String?))),
                      if (locations.any((x) => (x.parentId as int?) == l.id))
                        const Icon(Icons.chevron_right, size: 18),
                    ],
                  ),
                )),
          ],
        ),
      );

      if (result == null) break; // 取消
      if (result == -1) break; // 确认当前层级
      curId = result;
    }

    if (curId != null) setState(() => _locationId = curId);
  }

  /// 删除当前物品（仅编辑模式可用）
  Future<void> _confirmDelete() async {
    final l10n = AppLocalization.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n?.t('confirmDelete') ?? '确定删除该物品吗？'),
        content: Text(l10n?.t('deleteIrreversible') ?? '删除后不可恢复'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n?.t('cancel') ?? '取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n?.t('delete') ?? '删除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ItemDao().delete(widget.itemId!);
      if (mounted) Navigator.pop(context, true);
    }
  }

  // ===== 日期选择 =====
  Widget _buildDatePickers(AppLocalization? l10n) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _pickDate((d) => setState(() => _purchaseDate = d)),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n?.t('itemPurchaseDate') ?? 'Purchase',
                border: const OutlineInputBorder(),
              ),
              child: Text(_purchaseDate != null
                  ? DateFormat.yMd().format(_purchaseDate!)
                  : '-'),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () => _pickDate((d) => setState(() => _expireDate = d)),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n?.t('itemExpireDate') ?? 'Expire',
                border: const OutlineInputBorder(),
              ),
              child: Text(_expireDate != null
                  ? DateFormat.yMd().format(_expireDate!)
                  : '-'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(ValueChanged<DateTime> onPicked) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) onPicked(picked);
  }

  // ===== AI 识别浮层 =====
  Widget _buildRecognitionSheet(AppLocalization? l10n) {
    final r = _recognitionResult!;
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n?.t('recognitionTitle') ?? 'AI Result',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Text('${l10n?.t('itemName') ?? 'Name'}: ${r.name}'),
                if (r.categoryKey != null)
                  Text('${l10n?.t('itemCategory') ?? 'Cat'}: ${context.tr(r.categoryKey!)}'),
                Text(
                    '${l10n?.t('recognitionConfidence') ?? 'Conf'}: ${(r.confidence * 100).toStringAsFixed(1)}%'),
                if (r.isManual)
                  Text(
                    l10n?.t('recognitionLowConfidence') ?? 'Low conf',
                    style: const TextStyle(color: Colors.orange),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            setState(() => _recognitionResult = null),
                        child: Text(l10n?.t('cancel') ?? 'Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _applyRecognition,
                        child: Text(l10n?.t('confirm') ?? 'Apply'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _applyRecognition() {
    final r = _recognitionResult!;
    _nameCtrl.text = r.name;
    // categoryKey → id 映射
    final key = r.categoryKey;
    if (key != null) {
      final cats = context.read<CategoryProvider>().categories;
      for (final c in cats) {
        if (c.name == key) {
          _categoryId = c.id;
          break;
        }
      }
    }
    // 建议保质期 → 到期日期
    if (r.suggestedShelfLife != null) {
      _purchaseDate = DateTime.now();
      _expireDate = DateTime.now().add(Duration(days: r.suggestedShelfLife!));
    }
    setState(() => _recognitionResult = null);
  }

  // ===== 保存 =====
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final item = Item(
      id: widget.itemId,
      name: _nameCtrl.text.trim(),
      imagePath: _imagePath,
      categoryId: _categoryId,
      locationId: _locationId,
      purchaseDate: _purchaseDate?.millisecondsSinceEpoch,
      expireDate: _expireDate?.millisecondsSinceEpoch,
      quantity: int.tryParse(_quantityCtrl.text) ?? 1,
      tags: _tagsCtrl.text.trim().isEmpty ? null : _tagsCtrl.text.trim(),
      remark: _remarkCtrl.text.trim().isEmpty ? null : _remarkCtrl.text.trim(),
    );

    final provider = context.read<ItemProvider>();
    if (widget.itemId != null) {
      await provider.update(item);
    } else {
      await provider.add(item);
    }
    if (mounted) Navigator.pop(context);
  }
}
