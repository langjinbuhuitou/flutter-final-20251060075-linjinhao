// ============================================================
// 文件路径: lib/pages/expiring/expiring_page.dart
// 功能说明: 临期专区 - 顶部三张汇总卡 + 三段分组 + 环形进度
// ============================================================

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/models/item.dart';
import 'package:home_stocker/pages/item/item_detail_page.dart';
import 'package:home_stocker/providers/item_provider.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:provider/provider.dart';

class ExpiringPage extends StatefulWidget {
  const ExpiringPage({super.key});

  @override
  State<ExpiringPage> createState() => _ExpiringPageState();
}

class _ExpiringPageState extends State<ExpiringPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ItemProvider>().fetchExpiring();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final expiring = context.watch<ItemProvider>().expiring;
    final expired = expiring.where((i) => i.expiringLevel == 3).toList();
    final within7 = expiring.where((i) => i.expiringLevel == 2).toList();
    final within30 = expiring.where((i) => i.expiringLevel == 1).toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n?.t('expiringTitle') ?? '提醒')),
      body: ListView(
        children: [
          // ===== 顶部三张汇总卡 =====
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                _buildSummaryCard(
                  AppTheme.colorExpired,
                  l10n?.t('expired') ?? '已过期',
                  '${expired.length}',
                  l10n?.t('quantityUnit') ?? '件',
                ),
                const SizedBox(width: 8),
                _buildSummaryCard(
                  AppTheme.colorExpiring7,
                  l10n?.t('expiring7') ?? '7天内',
                  '${within7.length}',
                  l10n?.t('quantityUnit') ?? '件',
                ),
                const SizedBox(width: 8),
                _buildSummaryCard(
                  AppTheme.colorExpiring30,
                  l10n?.t('expiring30') ?? '30天内',
                  '${within30.length}',
                  l10n?.t('quantityUnit') ?? '件',
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // ===== 三段分组列表 =====
          _buildSection(l10n?.t('expired') ?? '已过期', expired, AppTheme.colorExpired),
          _buildSection(l10n?.t('expiring7') ?? '7天内', within7, AppTheme.colorExpiring7),
          _buildSection(l10n?.t('expiring30') ?? '30天内', within30, AppTheme.colorExpiring30),
          if (expiring.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n?.t('emptyStateTitle') ?? '暂无临期物品'),
              ),
            ),
        ],
      ),
    );
  }

  /// 顶部汇总卡
  Widget _buildSummaryCard(Color color, String label, String count, String hint) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 4, height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(count,
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: color)),
                  const SizedBox(height: 2),
                  Text(label,
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 1),
                  Text(hint,
                      style: TextStyle(
                          fontSize: 10, color: Colors.grey[500])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Item> items, Color color) {
    if (items.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalization.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: color.withValues(alpha: 0.1),
          child: Row(
            children: [
              Icon(Icons.circle, size: 10, color: color),
              const SizedBox(width: 8),
              Text('$title · ${items.length}${l10n?.t('quantityUnit') ?? '件'}',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: color)),
            ],
          ),
        ),
        ...items.map((item) => _buildItemRow(item, color)),
      ],
    );
  }

  Widget _buildItemRow(Item item, Color color) {
    final l10n = AppLocalization.of(context);
    final d = item.daysLeft ?? 0;
    final progress = max(0.0, min(1.0, 1 - (d / 30)));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: item.id!)),
        ),
        leading: SizedBox(
          width: 44, height: 44,
          child: CustomPaint(
            painter: CircleProgressPainter(progress: progress, color: color),
            child: Center(
              child: Text(
                item.expiringLevel == 3 ? '过期' : '$d',
                style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.bold, color: color),
              ),
            ),
          ),
        ),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${l10n?.t('quantityUnit') ?? 'pcs'} × ${item.quantity}',
            style: const TextStyle(fontSize: 12)),
        trailing: Icon(Icons.chevron_right, color: Colors.grey[400]),
      ),
    );
  }
}

/// 环形进度条
class CircleProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  CircleProgressPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 4;
    canvas.drawCircle(center, radius, bg);
    const start = -pi / 2;
    final sweep = 2 * pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start, sweep, false, fg,
    );
  }

  @override
  bool shouldRepaint(covariant CircleProgressPainter old) {
    return old.progress != progress || old.color != color;
  }
}
