// ============================================================
// 文件路径: lib/pages/item/item_list_page.dart
// 功能说明: 物品列表页（顶部搜索栏 + 筛选 + 列表/网格切换）
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/pages/item/add_item_page.dart';
import 'package:home_stocker/pages/item/item_detail_page.dart';
import 'package:home_stocker/providers/category_provider.dart';
import 'package:home_stocker/providers/item_provider.dart';
import 'package:home_stocker/providers/location_provider.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:provider/provider.dart';

class ItemListPage extends StatefulWidget {
  const ItemListPage({super.key});

  @override
  State<ItemListPage> createState() => _ItemListPageState();
}

class _ItemListPageState extends State<ItemListPage> {
  bool _isGridView = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ItemProvider>().fetchAll();
      context.read<CategoryProvider>().fetchAll();
      context.read<LocationProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final provider = context.watch<ItemProvider>();
    final categories = context.watch<CategoryProvider>().categories;
    final locations = context.watch<LocationProvider>().locations;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.t('itemListTitle') ?? '物品'),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.list : Icons.grid_view),
            onPressed: () => setState(() => _isGridView = !_isGridView),
          ),
        ],
      ),
      body: Column(
        children: [
          // ===== 胶囊搜索栏 =====
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 4, offset: const Offset(0, 1),
                ),
              ],
            ),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: l10n?.t('searchHint') ?? '搜索物品名称...',
                prefixIcon: const Icon(Icons.search, size: 20, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onSubmitted: provider.setKeyword,
              onChanged: provider.setKeyword,
            ),
          ),
          // ===== 筛选 Chips =====
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('全部'),
                  selected: provider.categoryFilter == null && provider.locationFilter == null,
                  onSelected: (_) => provider.clearFilters(),
                  backgroundColor: Colors.white,
                  selectedColor: AppTheme.colorPrimary,
                  labelStyle: TextStyle(
                    color: provider.categoryFilter == null && provider.locationFilter == null
                        ? Colors.white : null,
                  ),
                ),
                const SizedBox(width: 8),
                ...categories.take(6).map((c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(context.tr(c.name)),
                        selected: provider.categoryFilter == c.id,
                        onSelected: (_) => provider.setCategoryFilter(c.id),
                        backgroundColor: Colors.white,
                        selectedColor: AppTheme.colorPrimary,
                        labelStyle: TextStyle(
                          color: provider.categoryFilter == c.id
                              ? Colors.white : null,
                        ),
                      ),
                    )),
              ],
            ),
          ),
          // ===== 列表/网格 =====
          Expanded(
            child: provider.items.isEmpty
                ? _buildEmpty(l10n)
                : _isGridView
                    ? _buildGrid(provider.items)
                    : _buildList(provider.items),
          ),
        ],
      ),
    );
  }

  Widget _buildList(items) {
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) => _buildItemCard(items[index]),
    );
  }

  Widget _buildItemCard(item) {
    final level = item.expiringLevel;
    final color = switch (level) {
      3 => AppTheme.colorExpired,
      2 => AppTheme.colorExpiring7,
      1 => AppTheme.colorExpiring30,
      _ => Colors.grey,
    };
    final badgeText = switch (level) {
      3 => '已过期',
      2 => '${item.daysLeft}天',
      1 => '${item.daysLeft}天',
      _ => '',
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id!)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 4, height: 40,
                decoration: BoxDecoration(
                  color: color == Colors.grey ? Colors.transparent : color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: item.imagePath != null
                    ? Image.file(File(item.imagePath!), width: 52, height: 52, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder())
                    : _placeholder(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.name,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text('× ${item.quantity}',
                        style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  ],
                ),
              ),
              if (badgeText.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(badgeText,
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 52, height: 52,
      color: AppTheme.colorPrimaryContainer,
      child: Icon(Icons.inventory_2, color: AppTheme.colorPrimary, size: 22),
    );
  }

  Widget _buildGrid(items) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id!)),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: item.imagePath != null
                        ? Image.file(File(item.imagePath!), fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _placeholder())
                        : _placeholder(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('× ${item.quantity}', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmpty(AppLocalization? l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(l10n?.t('emptyStateTitle') ?? '暂无物品', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(l10n?.t('emptyStateSubtitle') ?? '点击右下角按钮添加', style: TextStyle(color: Colors.grey[500])),
        ],
      ),
    );
  }
}
