import 'package:flutter/material.dart';

import 'screens/auth/account_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/ticket/my_bookings_screen.dart';
import 'screens/tour/tour_list_screen.dart';

void main() {
  runApp(const EcoTourClientApp());
}

class EcoTourClientApp extends StatelessWidget {
  const EcoTourClientApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoTour Cần Giờ Vũng Tàu - NhomNoName',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          primary: Colors.teal,
        ),
        appBarTheme: const AppBarTheme(elevation: 2, centerTitle: true),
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

class _EcoTourHomeScreenState extends State<EcoTourHomeScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  final List<Widget> _screens = const [
    TourListScreen(),
    MyBookingsScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      // Khung ứng dụng NavigationBar 3 tab theo tiêu chí C.2.5
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (idx) {
          setState(() {
            _currentIndex = idx;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore_outlined),
            selectedIcon: Icon(Icons.travel_explore, color: Colors.teal),
            label: 'Khám phá Tour',
          ),
          NavigationDestination(
            icon: Icon(Icons.airplane_ticket_outlined),
            selectedIcon: Icon(Icons.airplane_ticket, color: Colors.teal),
            label: 'Vé của tôi',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: Colors.teal),
            label: 'Tài khoản',
          ),
        ],
      ),
    );
  }
}
