import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'screens/auth/account_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/ticket/my_bookings_screen.dart';
import 'screens/tour/tour_list_screen.dart';
import 'services/api_service.dart';
import 'services/notification_permission_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EcoTourClientApp());
}

class EcoTourClientApp extends StatelessWidget {
  const EcoTourClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoTour Cần Giờ – Vũng Tàu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00796B),
          primary: const Color(0xFF00796B),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F9F8),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: true,
          backgroundColor: Color(0xFF00796B),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 1.5,
          color: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF00796B), width: 1.6),
          ),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}

class EcoTourHomeScreen extends StatefulWidget {
  final int initialIndex;

  const EcoTourHomeScreen({super.key, this.initialIndex = 0});

  @override
  State<EcoTourHomeScreen> createState() => _EcoTourHomeScreenState();
}

class _EcoTourHomeScreenState extends State<EcoTourHomeScreen>
    with WidgetsBindingObserver {
  late int _currentIndex;
  Timer? _timerDongBoThongBao;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addObserver(this);
    _khoiTaoThongBao();
  }

  @override
  void dispose() {
    _timerDongBoThongBao?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _dongBoThongBaoHeThong();
    }
  }

  Future<void> _khoiTaoThongBao() async {
    await NotificationPermissionService.yeuCauQuyenNeuChuaHoi();
    if (!mounted) return;
    await _dongBoThongBaoHeThong();
    if (!mounted || !NotificationPermissionService.hoTroAndroid) return;
    _timerDongBoThongBao = Timer.periodic(
      const Duration(seconds: 20),
      (_) => _dongBoThongBaoHeThong(),
    );
  }

  Future<void> _dongBoThongBaoHeThong() async {
    if (!NotificationPermissionService.hoTroAndroid) return;
    try {
      await ApiService.laySoThongBaoChuaDoc();
    } catch (_) {}
  }

  final List<Widget> _screens = const [
    TourListScreen(),
    MyBookingsScreen(),
    AccountScreen(),
  ];

  static const _tabs = [
    (
      icon: Icons.travel_explore_outlined,
      activeIcon: Icons.travel_explore,
      label: 'Khám phá',
    ),
    (
      icon: Icons.luggage_outlined,
      activeIcon: Icons.luggage,
      label: 'Chuyến đi của tôi',
    ),
    (
      icon: Icons.account_circle_outlined,
      activeIcon: Icons.account_circle,
      label: 'Tài khoản',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: _screens[_currentIndex],
      // Thanh điều hướng viên thuốc kính mờ nổi (Floating Frosted Glass Pill)
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(36),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(36),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.92),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: List.generate(_tabs.length, (idx) {
                    final tab = _tabs[idx];
                    final selected = _currentIndex == idx;
                    const activeColor = Color(0xFF00796B);

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _currentIndex = idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            gradient: selected
                                ? LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      activeColor.withValues(alpha: 0.16),
                                      activeColor.withValues(alpha: 0.08),
                                    ],
                                  )
                                : null,
                            border: selected
                                ? Border.all(
                                    color: activeColor.withValues(alpha: 0.18),
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                selected ? tab.activeIcon : tab.icon,
                                size: 22,
                                color: selected ? activeColor : Colors.black87,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                tab.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected ? activeColor : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
