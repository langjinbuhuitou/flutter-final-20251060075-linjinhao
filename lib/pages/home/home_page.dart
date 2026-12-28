// ============================================================
// 文件路径: lib/pages/home/home_page.dart
// 功能说明: 首页（参考图 03406508...png 对齐）
// 结构: 顶部 AppBar + 胶囊搜索框 + 临期提醒横幅 + 4 快捷入口 + 最近物品列表
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/pages/category/category_manage_page.dart';
import 'package:home_stocker/pages/item/item_detail_page.dart';
import 'package:home_stocker/pages/location/location_manage_page.dart';
import 'package:home_stocker/providers/item_provider.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final items = context.watch<ItemProvider>().items;
    final stats = context.watch<ItemProvider>().expiringStats;

    return CustomScrollView(
      slivers: [
        // ===== 1. AppBar =====
        SliverAppBar(
          pinned: true,
          elevation: 0,
          backgroundColor: AppTheme.colorBgLight,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(l10n?.t('appTitle') ?? 'Home Stocker',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            centerTitle: true,
          ),
        ),
        // ===== 2. 搜索框 =====
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverToBoxAdapter(
            child: SearchBar(
              hintText: l10n?.t('searchHint') ?? '搜索物品...',
              onSubmitted: context.read<ItemProvider>().setKeyword,
              leading: const Icon(Icons.search_rounded, size: 22),
            ),
          ),
        ),
        // ===== 3. 临期提醒横幅 =====
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _buildExpiringBanner(l10n, stats),
          ),
        ),
        // ===== 4. 四个快捷入口 =====
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: _buildQuickEntries(l10n),
          ),
        ),
        // ===== 5. 最近添加标题 =====
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Text(l10n?.t('recentItems') ?? '最近添加',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        )),
              ],
            ),
          ),
        ),
        // ===== 6. 最近物品卡片列表 =====
        items.isEmpty
            ? SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(48),
                  child: Column(
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 56, color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      Text(l10n?.t('emptyStateTitle') ?? '暂无物品',
                          style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 4),
                      Text(l10n?.t('emptyStateSubtitle') ?? '点击右下角按钮添加',
                          style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                    ],
                  ),
                ),
              )
            : SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    if (index >= items.length) return null;
                    final item = items[index];
                    return _buildItemCard(item);
                  },
                  childCount: items.length,
                ),
              ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  // ===== 临期提醒横幅（可点击跳临期专区） =====
  Widget _buildExpiringBanner(AppLocalization? l10n, Map<String, int> stats) {
    final expired = stats['expired'] ?? 0;
    final within7 = stats['within7'] ?? 0;
    final within30 = stats['within30'] ?? 0;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/expiring'),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.colorPrimary,
              Color.alphaBlend(AppTheme.colorPrimary.withValues(alpha: 0.82),
                  Colors.black),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          boxShadow: [
            BoxShadow(
              color: AppTheme.colorPrimary.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.timer_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n?.t('expiringSoon') ?? '临期提醒',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // 用 Wrap 防止英文/阿拉伯语长文本溢出
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _buildBadge(
                          '${l10n?.t('expired') ?? '已过期'} $expired',
                          AppTheme.colorExpired),
                      _buildBadge(
                          '${l10n?.t('expiring7') ?? '7天'} $within7',
                          Colors.white),
                      _buildBadge(
                          '${l10n?.t('expiring30') ?? '30天'} $within30',
                          Colors.white),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white70),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: bgColor == Colors.white ? 0.25 : 1.0),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: TextStyle(
              color: bgColor == AppTheme.colorExpired ? Colors.white : Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600)),
    );
  }

  // ===== 四个快捷入口 =====
  Widget _buildQuickEntries(AppLocalization? l10n) {
    final entries = [
      QuickEntry(Icons.home_rounded, l10n?.t('quickByRoom') ?? '按房间',
          const Color(0xFFFCE7F3), const Color(0xFFEC4899), () {
        Navigator.pushNamed(context, '/location');
      }),
      QuickEntry(Icons.category_rounded, l10n?.t('quickByCategory') ?? '按分类',
          const Color(0xFFFEF3C7), const Color(0xFFF59E0B), () {
        Navigator.pushNamed(context, '/category');
      }),
      QuickEntry(Icons.inventory_2_rounded, l10n?.t('quickAll') ?? '全部物品',
          const Color(0xFFDBEAFE), const Color(0xFF3B82F6), () {
        // 切换到底部导航的"物品"tab — 但首页 scaffold 无法直接控制
        // 用 MaterialApp 根 scaffold 切换需用 GlobalKey 或回调
        // 这里暂时通过 Navigator.push 到物品列表（带 AppBar）
        Navigator.pushNamed(context, '/list');
      }),
      QuickEntry(Icons.local_shipping_rounded, l10n?.t('quickMoving') ?? '搬家模式',
          const Color(0xFFCCFBF4), const Color(0xFF14B8A6), () {
        Navigator.pushNamed(context, '/moving');
      }),
    ];

    return Row(
      children: entries.map((e) {
        final isFirst = entries.indexOf(e) == 0;
        return Expanded(
          child: GestureDetector(
            onTap: e.onTap,
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  margin: EdgeInsets.only(left: isFirst ? 0 : 4, right: 4),
                  decoration: BoxDecoration(
                    color: e.bgColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(e.icon, color: e.iconColor, size: 26),
                ),
                const SizedBox(height: 8),
                Text(e.label,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ===== 物品卡片 =====
  Widget _buildItemCard(item) {
    final expiringLevel = item.expiringLevel;
    final badgeColor = switch (expiringLevel) {
      3 => AppTheme.colorExpired,
      2 => AppTheme.colorExpiring7,
      1 => AppTheme.colorExpiring30,
      _ => Colors.grey,
    };
    final badgeText = switch (expiringLevel) {
      3 => '已过期',
      2 => '${item.daysLeft}天',
      1 => '${item.daysLeft}天',
      _ => '',
    };

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id!)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusThumb),
              child: item.imagePath != null
                  ? Image.file(File(item.imagePath!),
                      width: 56, height: 56, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _placeholderThumb())
                  : _placeholderThumb(),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('数量 × ${item.quantity}',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                ],
              ),
            ),
            if (badgeText.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(badgeText,
                    style: TextStyle(
                        color: badgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderThumb() {
    return Container(
      width: 56,
      height: 56,
      color: AppTheme.colorPrimaryContainer,
      child: Icon(Icons.inventory_2, color: AppTheme.colorPrimary),
    );
  }
}

class QuickEntry {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color iconColor;
  final VoidCallback onTap;
  QuickEntry(this.icon, this.label, this.bgColor, this.iconColor, this.onTap);
}
