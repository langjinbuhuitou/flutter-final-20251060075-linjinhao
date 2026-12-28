// ============================================================
// 文件路径: lib/pages/location/location_manage_page.dart
// 功能说明: 位置管理页 - 三级树 + 每级新增 + 点击层显示物品
// ============================================================

import 'package:flutter/material.dart';
import 'package:home_stocker/db/item_dao.dart';
import 'package:home_stocker/db/location_dao.dart';
import 'package:home_stocker/l10n/app_localization.dart';
import 'package:home_stocker/models/item.dart';
import 'package:home_stocker/models/location.dart';
import 'package:home_stocker/providers/location_provider.dart';
import 'package:provider/provider.dart';

class LocationManagePage extends StatefulWidget {
  const LocationManagePage({super.key});

  @override
  State<LocationManagePage> createState() => _LocationManagePageState();
}

class _LocationManagePageState extends State<LocationManagePage> {
  final ItemDao _itemDao = ItemDao();
  final TextEditingController _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);
    final provider = context.watch<LocationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.t('locationManageTitle') ?? '位置管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_home_rounded),
            tooltip: '新增房间',
            onPressed: () => _showAddDialog(parentId: null, level: 1),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<LocationProvider>().fetchAll(),
        child: ListView(
          children: [
            if (provider.locations.isEmpty)
              const Center(child: Padding(
                padding: EdgeInsets.all(48),
                child: Text('暂无位置，点击右上角 + 新增房间'),
              )),
            ...provider.locations
                .where((l) => l.level == 1)
                .map((room) => _buildRoomTile(room, provider)),
          ],
        ),
      ),
    );
  }

  /// 房间级 ExpansionTile
  Widget _buildRoomTile(Location room, LocationProvider provider) {
    final cabinets = provider.getCabinets(room.id!);
    return ExpansionTile(
      leading: const Icon(Icons.home_rounded, color: Color(0xFFEC4899)),
      title: Text(context.tr(room.name),
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('${cabinets.length} 个柜体'),
      childrenPadding: const EdgeInsets.only(left: 24),
      trailing: IconButton(
        icon: const Icon(Icons.add_box_outlined, color: Colors.green),
        tooltip: '新增柜体',
        onPressed: () => _showAddDialog(parentId: room.id, level: 2),
      ),
      children: [
        // 柜体
        ...cabinets.map((cab) {
          final shelves = provider.getShelves(cab.id!);
          return ExpansionTile(
            leading: const Icon(Icons.door_sliding_rounded, color: Color(0xFFF59E0B)),
            title: Text(context.tr(cab.name)),
            subtitle: Text('${shelves.length} 层'),
            childrenPadding: const EdgeInsets.only(left: 24),
            trailing: IconButton(
              icon: const Icon(Icons.add_box_outlined, color: Colors.green),
              tooltip: '新增层',
              onPressed: () => _showAddDialog(parentId: cab.id, level: 3),
            ),
            children: [
              // 层（点击查看物品，右侧可编辑/删除）
              ...shelves.map((shelf) {
                return ListTile(
                  leading: const Icon(Icons.view_quilt_rounded, color: Color(0xFF3B82F6)),
                  title: Text(context.tr(shelf.name)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        tooltip: '编辑层',
                        onPressed: () => _showEditDialog(shelf),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                        tooltip: '删除层',
                        onPressed: () => _showDeleteConfirm(shelf),
                      ),
                    ],
                  ),
                  onTap: () => _showShelvesItems(shelf),
                  onLongPress: () => _showDeleteConfirm(shelf),
                );
              }),
              // 空柜体提示
              if (shelves.isEmpty)
                ListTile(
                  title: const Text('（暂无层）', style: TextStyle(color: Colors.grey)),
                  leading: const SizedBox(width: 24),
                ),
              // 柜体底部编辑/删除（与房间操作保持一致）
              Padding(
                padding: const EdgeInsets.only(left: 64),
                child: Row(
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('编辑柜体'),
                      onPressed: () => _showEditDialog(cab),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                      label: const Text('删除柜体', style: TextStyle(color: Colors.red)),
                      onPressed: () => _showDeleteConfirm(cab),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
        // 空房间提示
        if (cabinets.isEmpty)
          ListTile(
            title: const Text('（暂无柜体）', style: TextStyle(color: Colors.grey)),
            leading: const SizedBox(width: 24),
          ),
        // 房间底部编辑/删除
        Padding(
          padding: const EdgeInsets.only(left: 64),
          child: Row(
            children: [
              TextButton.icon(
                icon: const Icon(Icons.edit, size: 16),
                label: const Text('编辑'),
                onPressed: () => _showEditDialog(room),
              ),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                label: const Text('删除', style: TextStyle(color: Colors.red)),
                onPressed: () => _showDeleteConfirm(room),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 点击层 → 弹出里面的物品列表
  Future<void> _showShelvesItems(Location shelf) async {
    // 查找所有 locationId = shelf.id 的物品
    final all = await _itemDao.getAll();
    final items = all.where((i) => i.locationId == shelf.id).toList();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, controller) {
          return Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text('"${context.tr(shelf.name)}" 内的物品',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    Text('${items.length} 件', style: TextStyle(color: Colors.grey[600])),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(child: Text('这一层还没有物品\n去"添加物品"里把物品放进来吧'))
                    : ListView.builder(
                        controller: controller,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final item = items[i];
                          return ListTile(
                            leading: const Icon(Icons.inventory_2_outlined),
                            title: Text(item.name),
                            subtitle: Text('数量 × ${item.quantity}'),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// 新增 Dialog
  Future<void> _showAddDialog({required int? parentId, required int level}) async {
    _nameCtrl.clear();
    final label = switch (level) {
      1 => '房间',
      2 => '柜体',
      _ => '层',
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('新增$label'),
        content: TextField(
          controller: _nameCtrl,
          autofocus: true,
          decoration: InputDecoration(hintText: '请输入$label名称'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('确定')),
        ],
      ),
    );
    if (ok == true && _nameCtrl.text.trim().isNotEmpty) {
      await context.read<LocationProvider>().add(
            Location(
              name: _nameCtrl.text.trim(),
              parentId: parentId,
              level: level,
              sort: 0,
            ),
          );
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('已新增$label')));
    }
  }

  /// 编辑 Dialog
  Future<void> _showEditDialog(Location loc) async {
    _nameCtrl.text = context.tr(loc.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('编辑名称'),
        content: TextField(controller: _nameCtrl, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('保存')),
        ],
      ),
    );
    if (ok == true && _nameCtrl.text.trim().isNotEmpty) {
      await context.read<LocationProvider>().update(
            loc.copyWith(name: _nameCtrl.text.trim()),
          );
    }
  }

  Future<void> _showDeleteConfirm(Location loc) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('确定删除？'),
        content: Text('删除后，里面的柜体/层也会一起删除。确定要删除"${loc.name}"吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('取消')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await LocationDao().delete(loc.id!);
      await context.read<LocationProvider>().fetchAll();
    }
  }
}
