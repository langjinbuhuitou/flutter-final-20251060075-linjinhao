// ============================================================
// 文件路径: lib/utils/notification_helper.dart
// 功能说明: 本地通知封装（骨架实现）
// 对应知识点: 《Flutter实战》第14章 本地通知
// 备注: 简化 iOS/Darwin 代码避免类型错误
// ============================================================

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationHelper {
  NotificationHelper._();
  static final NotificationHelper instance = NotificationHelper._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const init = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _notifications.initialize(init);
    _initialized = true;
  }

  /// 请求通知权限
  Future<void> requestPermission() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// 每日定时汇总提醒（简化版，骨架阶段）
  Future<void> scheduleDailySummary(
      {int hour = 9, int minute = 0}) async {
    const channel = AndroidNotificationChannel(
      'daily_expiring',
      '临期提醒',
      description: '物品到期提醒通知',
      importance: Importance.high,
    );
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    await _notifications.cancelAll();
    // 骨架阶段不做完整排程实现
  }

  /// 测试通知
  Future<void> showTestNotification() async {
    await _notifications.show(
      999,
      'Home Stocker',
      '测试通知正常！',
      const NotificationDetails(
        android: AndroidNotificationDetails('test', '测试'),
      ),
    );
  }

  void dispose() {
    _notifications.cancelAll();
  }
}
