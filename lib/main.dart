// ============================================================
// 文件路径: lib/main.dart
// 功能说明: App 入口 + 底部 4-tab 导航
// FAB 悬浮按钮只在首页显示
// ============================================================

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'ai/recognition_service.dart';
import 'l10n/app_localization.dart';
import 'pages/category/category_manage_page.dart';
import 'pages/expiring/expiring_page.dart';
import 'pages/home/home_page.dart';
import 'pages/item/add_item_page.dart';
import 'pages/item/item_list_page.dart';
import 'pages/location/location_manage_page.dart';
import 'pages/moving/moving_page.dart';
import 'pages/settings/settings_page.dart';
import 'providers/category_provider.dart';
import 'providers/item_provider.dart';
import 'providers/location_provider.dart';
import 'providers/settings_provider.dart';
import 'utils/notification_helper.dart';
import 'utils/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  try { await RecognitionService.instance.init(); } catch (_) {}
  try {
    await NotificationHelper.instance.init();
    await NotificationHelper.instance.requestPermission();
  } catch (_) {}
  runApp(const HomeStockerApp());
}

class HomeStockerApp extends StatelessWidget {
  const HomeStockerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ItemProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) {
          ThemeMode tm;
          switch (settings.themeMode) {
            case AppThemeMode.light:
              tm = ThemeMode.light; break;
            case AppThemeMode.dark:
              tm = ThemeMode.dark; break;
            default:
              tm = ThemeMode.system;
          }
          Locale? locale = settings.language.toLocale();
          return MaterialApp(
            title: 'Home Stocker',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: tm,
            localizationsDelegates: AppLocalization.localizationsDelegates,
            supportedLocales: AppLocalization.supportedLocales,
            locale: locale,
            localeResolutionCallback: (deviceLocale, supportedLocales) {
              if (locale != null) return locale;
              if (deviceLocale != null) {
                for (final l in supportedLocales) {
                  if (l.languageCode == deviceLocale.languageCode) return l;
                }
              }
              return const Locale('zh');
            },
            home: const MainScaffold(),
            routes: {
              '/list': (_) => const ItemListPage(),
              '/expiring': (_) => const ExpiringPage(),
              '/moving': (_) => const MovingPage(),
              '/category': (_) => const CategoryManagePage(),
              '/location': (_) => const LocationManagePage(),
              '/add': (_) => const AddItemPage(),
            },
          );
        },
      ),
    );
  }
}

/// 底部 4-tab 主脚手架
/// FAB 只在首页显示（index == 0）
class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _tabs = const [
    HomePage(),
    ItemListPage(),
    ExpiringPage(),
    SettingsPage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SettingsProvider>().load();
      context.read<ItemProvider>().fetchAll();
      context.read<ItemProvider>().fetchExpiringStats();
      context.read<CategoryProvider>().fetchAll();
      context.read<LocationProvider>().fetchAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalization.of(context);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _tabs),
      // ===== FAB: 只在首页(index==0)显示 =====
      floatingActionButton: _currentIndex == 0
          ? Padding(
              // 明显上移 FAB，与底部导航拉开距离
              padding: const EdgeInsets.only(bottom: 78),
              child: FloatingActionButton.extended(
                backgroundColor: AppTheme.colorPrimary,
                foregroundColor: Colors.white,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddItemPage()),
                ),
                icon: const Icon(Icons.add),
                label: Text(l10n?.t('addItemTitle') ?? '添加'),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      // ===== 底部 4-tab =====
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) {
          setState(() => _currentIndex = i);
          if (i == 2) context.read<ItemProvider>().fetchExpiring();
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n?.t('homeTitle') ?? '首页',
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2_rounded),
            label: l10n?.t('itemListTitle') ?? '物品',
          ),
          NavigationDestination(
            icon: const Icon(Icons.notifications_outlined),
            selectedIcon: const Icon(Icons.notifications_rounded),
            label: l10n?.t('expiringTitle') ?? '提醒',
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: l10n?.t('settingsTitle') ?? '设置',
          ),
        ],
      ),
    );
  }
}
