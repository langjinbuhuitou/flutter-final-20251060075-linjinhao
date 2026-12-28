// ============================================================
// 文件路径: lib/pages/moving/moving_page.dart
// 功能说明: 搬家模式 - 按房间分组核对清单 + 打包进度环形图
// ============================================================

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/providers/item_provider.dart';
import 'package:home_stocker/providers/settings_provider.dart';
import 'package:home_stocker/utils/theme.dart';
import 'package:provider/provider.dart';

class MovingPage extends StatefulWidget {
  const MovingPage({super.key});

  @override
  State<MovingPage> createState() => _MovingPageState();
}

class _MovingPageState extends State<MovingPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ItemProvider>().fetchMovingGroups();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final groups = context.watch<ItemProvider>().movingGroups;
    final settings = context.watch<SettingsProvider>();

    final total = groups.values.fold<int>(0, (s, l) => s + l.length);
    final checked = settings.movingChecked.length;
    final progress = total > 0 ? checked / total : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.t('movingTitle') ?? 'Moving'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: settings.resetMovingCheck,
          ),
        ],
      ),
      body: Column(
        children: [
          // ===== 总进度 =====
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: CustomPaint(
                    painter: MovingProgressPainter(progress: progress),
                    child: Center(
                      child: Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n?.t('movingCheckProgress') ?? 'Progress',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text('${l10n?.t('movingChecked') ?? 'Packed'}: $checked'),
                      Text('${l10n?.t('movingUnchecked') ?? 'Unpacked'}: ${total - checked}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          // ===== 按房间分组清单 =====
          Expanded(
            child: ListView(
              children: groups.entries.map((entry) {
                final roomName = entry.key;
                final items = entry.value;
                if (items.isEmpty) return const SizedBox.shrink();
                final checkedInRoom =
                    items.where((i) => settings.movingChecked.contains(i.id)).length;

                return ExpansionTile(
                  title: Row(
                    children: [
                      Text(roomName == 'uncategorized'
                          ? '未分类'
                          : context.tr(roomName)),
                      const SizedBox(width: 8),
                      Text('$checkedInRoom/${items.length}',
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  children: items.map((item) {
                    final isChecked = settings.movingChecked.contains(item.id);
                    return CheckboxListTile(
                      value: isChecked,
                      onChanged: (_) {
                        if (item.id != null) {
                          settings.toggleMovingCheck(item.id!);
                        }
                      },
                      title: Text(item.name),
                      subtitle: Text('× ${item.quantity}'),
                      secondary: item.imagePath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(File(item.imagePath!),
                                  width: 40, height: 40, fit: BoxFit.cover))
                          : null,
                    );
                  }).toList(),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// 搬家进度环绘制
class MovingProgressPainter extends CustomPainter {
  final double progress;
  MovingProgressPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;

    final fillPaint = Paint()
      ..color = AppTheme.colorSafe
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;

    canvas.drawCircle(center, radius, strokePaint);

    const startAngle = -3.14159 / 2;
    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant MovingProgressPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
