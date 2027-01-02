// ============================================================
// 文件路径: lib/pages/item/item_detail_page.dart
// 功能说明: 物品详情页 - Hero 转场 + 完整信息 + 到期倒计时 + 底部操作栏
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home_stocker/db/category_dao.dart';
import 'package:home_stocker/db/item_dao.dart';
import 'package:home_stocker/db/location_dao.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/models/item.dart';
import 'package:home_stocker/pages/item/add_item_page.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:intl/intl.dart';

class ItemDetailPage extends StatefulWidget {
  final int itemId;
  const ItemDetailPage({super.key, required this.itemId});

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  Item? _item;
  String? _categoryName;
  String? _locationPath;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final item = await ItemDao().getById(widget.itemId);
    if (item == null) {
      if (mounted) setState(() => _item = null);
      return;
    }

    // 查分类名称
    String? catName;
    if (item.categoryId != null) {
      final cat = await CategoryDao().getById(item.categoryId!);
      catName = cat?.name;
    }

    // 查位置完整路径（房间 / 柜体 / 层）
    String? locPath;
    if (item.locationId != null) {
      final all = await LocationDao().getAll();
      final byId = {for (final l in all) l.id: l};
      final parts = <String>[];
      var cur = byId[item.locationId];
      while (cur != null) {
        parts.insert(0, cur.name);
        cur = cur.parentId == null ? null : byId[cur.parentId];
      }
      if (parts.isNotEmpty) locPath = parts.join(' / ');
    }

    if (mounted) {
      setState(() {
        _item = item;
        _categoryName = catName;
        _locationPath = locPath;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final item = _item;

    if (item == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final expiringLevel = item.expiringLevel;
    final bannerColor = switch (expiringLevel) {
      3 => AppTheme.colorExpired,
      2 => AppTheme.colorExpiring7,
      1 => AppTheme.colorExpiring30,
      _ => AppTheme.colorSafe,
    };

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AddItemPage(itemId: item.id)),
              );
              _load();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text(l10n?.t('confirmDelete') ?? 'Confirm'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(l10n?.t('cancel') ?? 'Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(l10n?.t('delete') ?? 'Delete')),
                  ],
                ),
              );
              if (confirm == true && mounted) {
                await ItemDao().delete(item.id!);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: CustomScrollView(
          slivers: [
            // Hero 图片区
            SliverAppBar(
              expandedHeight: 240,
              pinned: false,
              floating: true,
              // 关闭自带返回箭头，避免出现两个返回按钮
              automaticallyImplyLeading: false,
              flexibleSpace: FlexibleSpaceBar(
                background: Hero(
                  tag: 'item_${item.id}',
                  child: item.imagePath != null
                      ? Image.file(File(item.imagePath!),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity)
                      : Container(
                          color: Theme.of(context)
                              .colorScheme
                              .primaryContainer,
                          child: Icon(Icons.inventory_2,
                              size: 80,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onPrimaryContainer),
                        ),
                ),
              ),
            ),
            // 信息区
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 临期横幅
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: bannerColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.timer, color: bannerColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_buildExpiringText(item, l10n),
                                style: TextStyle(color: bannerColor)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(item.name,
                        style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 24),
                    _buildInfoRow(l10n?.t('itemQuantity') ?? 'Qty',
                        '${item.quantity} ${l10n?.t('quantityUnit') ?? 'pcs'}'),
                    // 分类信息
                    _buildInfoRow(
                        l10n?.t('itemCategory') ?? '分类',
                        _categoryName == null
                            ? '-'
                            : context.tr(_categoryName)),
                    // 位置信息（含房间/柜体/层完整路径）
                    _buildInfoRow(
                        l10n?.t('itemLocation') ?? '存放位置',
                        _locationPath == null
                            ? '-'
                            : _locationPath!
                                .split(' / ')
                                .map((n) => context.tr(n))
                                .join(' / ')),
                    _buildInfoRow(
                        l10n?.t('itemPurchaseDate') ?? 'Purchase',
                        item.purchaseDate != null
                            ? DateFormat.yMd().format(
                                DateTime.fromMillisecondsSinceEpoch(
                                    item.purchaseDate!))
                            : '-'),
                    _buildInfoRow(
                        l10n?.t('itemExpireDate') ?? 'Expire',
                        item.expireDate != null
                            ? DateFormat.yMd().format(
                                DateTime.fromMillisecondsSinceEpoch(
                                    item.expireDate!))
                            : '-'),
                    if (item.tags != null && item.tags!.isNotEmpty)
                      _buildInfoRow(l10n?.t('itemTags') ?? 'Tags', item.tags!),
                    // 备注信息始终显示（为空时显示 -）
                    _buildInfoRow(l10n?.t('itemRemark') ?? '备注',
                        (item.remark == null || item.remark!.isEmpty)
                            ? '-'
                            : item.remark!),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // 底部操作栏
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await ItemDao().updateStatus(item.id!, 1);
                    _load();
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n?.t('markUsed') ?? 'Used'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AddItemPage(itemId: item.id)),
                    );
                    _load();
                  },
                  icon: const Icon(Icons.edit),
                  label: Text(l10n?.t('edit') ?? 'Edit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.outline)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _buildExpiringText(Item item, AppLocalization? l10n) {
    final d = item.daysLeft;
    if (d == null) return '-';
    if (d < 0) return (l10n?.t('alreadyExpired', args: {'days': '${-d}'}) ?? 'Expired ${-d}d');
    if (d == 1) return (l10n?.t('dayLeft') ?? '1 day left');
    return (l10n?.t('daysLeft', args: {'days': '$d'}) ?? '$d days left');
  }
}
