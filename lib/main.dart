import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'theme/summer_theme.dart';
import 'screens/scan_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/profile_screen.dart';
import 'package:animations/animations.dart';

import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import 'providers/user_profile_provider.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    cameras = await availableCameras();
  } catch (e) {
    print('Error initializing camera: $e');
  }


  runApp(
    ChangeNotifierProvider(
      create: (context) => UserProfileProvider(),
      child: const KlolessApp(),
    ),
  );
}

class KlolessApp extends StatelessWidget {
  const KlolessApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kloless',
      theme: SummerTheme.theme,
      home: const MainNavigationScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 1; // Default to scan screen (middle)
  int _previousIndex = 1;

  final List<Widget> _screens = [
    const DiscoverScreen(),
    const ScanScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageTransitionSwitcher(
        duration: const Duration(milliseconds: 350),
        reverse: _currentIndex < _previousIndex,
        transitionBuilder: (child, animation, secondaryAnimation) {
          return SharedAxisTransition(
            animation: animation,
            secondaryAnimation: secondaryAnimation,
            transitionType: SharedAxisTransitionType.horizontal,
            child: child,
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: _screens[_currentIndex],
        ),
      ),
      extendBody: true, // Allow content to flow under the transparent nav bar
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              color: SummerTheme.backgroundLight.withValues(alpha: 0.85),
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      icon: Icons.explore_outlined,
                      activeIcon: Icons.explore,
                      label: 'Descubre',
                      index: 0,
                    ),
                    _buildNavItem(
                      icon: Icons.document_scanner_outlined,
                      activeIcon: Icons.document_scanner,
                      label: 'Escanear',
                      index: 1,
                      isMain: true,
                    ),
                    _buildNavItem(
                      icon: Icons.person_outline,
                      activeIcon: Icons.person,
                      label: 'Tu Zona',
                      index: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
    bool isMain = false,
  }) {
    final isActive = _currentIndex == index;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _previousIndex = _currentIndex;
            _currentIndex = index;
          });
        },
        behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive && isMain
              ? SummerTheme.secondaryBlue.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isActive && isMain
              ? [
                  BoxShadow(
                    color: SummerTheme.secondaryBlue.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  )
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isActive ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 400),
              curve: Curves.elasticOut,
              child: Icon(
                isActive ? activeIcon : icon,
                color: isActive
                    ? (isMain ? SummerTheme.secondaryBlueShadow : SummerTheme.primaryGreen)
                    : SummerTheme.textGrey.withOpacity(0.7),
                size: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isActive
                        ? (isMain ? SummerTheme.secondaryBlueShadow : SummerTheme.primaryGreen)
                        : SummerTheme.textGrey.withOpacity(0.7),
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    ));
  }
}
