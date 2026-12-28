// ============================================================
// 文件路径: lib/pages/category/category_manage_page.dart
// 功能说明: 分类管理页
//   1) 所有分类均可编辑 / 删除（不再区分内置）
//   2) 点击分类可查看该分类下的物品
//   3) 长按拖拽调整排序
// ============================================================

import 'package:flutter/material.dart';
import 'package:home_stocker/db/category_dao.dart';
import 'package:home_stocker/db/item_dao.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/models/category.dart';
import 'package:home_stocker/models/item.dart';
import 'package:home_stocker/providers/category_provider.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:provider/provider.dart';

class CategoryManagePage extends StatefulWidget {
  const CategoryManagePage({super.key});

  @override
  State<CategoryManagePage> createState() => _CategoryManagePageState();
}

class _CategoryManagePageState extends State<CategoryManagePage> {
  final TextEditingController _nameCtrl = TextEditingController();
  final ItemDao _itemDao = ItemDao();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final cats = context.watch<CategoryProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.t('categoryManageTitle') ?? '分类管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _editDialog(null),
          ),
        ],
      ),
      // 长按拖拽排序
      body: cats.isEmpty
          ? Center(child: Text(l10n?.t('emptyStateTitle') ?? '暂无分类'))
          : ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: cats.length,
              // ignore: deprecated_member_use
              onReorder: _onReorder,
              itemBuilder: (_, i) => _buildItem(cats[i]),
            ),
    );
  }

  // ===== 单个分类项 =====
  Widget _buildItem(Category cat) {
    final l10n = AppLocalization.of(context);
    return Container(
      key: ValueKey('cat_${cat.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: () => _showItems(cat), // 点击查看该分类物品
        leading: CircleAvatar(
          backgroundColor: AppTheme.colorPrimaryContainer,
          child: Icon(IconData(cat.iconCode, fontFamily: 'MaterialIcons'),
              color: AppTheme.colorPrimary),
        ),
        title: Text(context.tr(cat.name),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _editDialog(cat),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () => _deleteDialog(cat),
            ),
            const Icon(Icons.drag_handle, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // ===== 拖拽排序 =====
  Future<void> _onReorder(int oldIndex, int newIndex) async {
    final provider = context.read<CategoryProvider>();
    final list = List<Category>.from(provider.categories);
    if (newIndex > oldIndex) newIndex--;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    for (var i = 0; i < list.length; i++) {
      await CategoryDao().update(list[i].copyWith(sort: i));
    }
    await provider.fetchAll();
  }

  // ===== 查看该分类下的物品 =====
  Future<void> _showItems(Category cat) async {
    final items = await _itemDao.getAll(categoryId: cat.id);
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        builder: (_, controller) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40, height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2)),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(context.tr(cat.name),
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  Text('${items.length}'),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(AppLocalization.of(context)
                              ?.t('emptyStateTitle') ??
                          '暂无物品'))
                  : ListView.builder(
                      controller: controller,
                      itemCount: items.length,
                      itemBuilder: (_, i) => _itemTile(items[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemTile(Item item) {
    return ListTile(
      leading: const Icon(Icons.inventory_2_outlined),
      title: Text(item.name),
      subtitle: Text('× ${item.quantity}'),
    );
  }

  // ===== 新增 / 编辑 =====
  Future<void> _editDialog(Category? cat) async {
    final l10n = AppLocalization.of(context);
    _nameCtrl.text = cat == null ? '' : context.tr(cat.name);
    final isNew = cat == null;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isNew
            ? (l10n?.t('addNew') ?? '新增')
            : (l10n?.t('edit') ?? '编辑')),
        content: TextField(
          controller: _nameCtrl,
          autofocus: true,
          decoration: InputDecoration(
              hintText: l10n?.t('itemNameHint') ?? '请输入名称'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n?.t('cancel') ?? '取消')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n?.t('save') ?? '保存')),
        ],
      ),
    );
    if (ok != true || _nameCtrl.text.trim().isEmpty) return;

    final provider = context.read<CategoryProvider>();
    if (isNew) {
      await provider.add(Category(
        name: _nameCtrl.text.trim(),
        iconCode: 0xe31b,
        sort: provider.categories.length,
        isSystem: 0,
      ));
    } else {
      await provider.update(cat.copyWith(name: _nameCtrl.text.trim()));
    }
  }

  // ===== 删除 =====
  Future<void> _deleteDialog(Category cat) async {
    final l10n = AppLocalization.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n?.t('confirmDeleteCategory') ?? '确定删除此分类吗？'),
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
      // 删除分类时，把该分类下物品的 category_id 置空，避免脏数据
      await CategoryDao().deleteWithItems(cat.id!);
      await context.read<CategoryProvider>().fetchAll();
    }
  }
}
