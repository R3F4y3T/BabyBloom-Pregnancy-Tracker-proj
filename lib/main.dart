import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/app_theme.dart';
import 'models/pregnancy_data.dart';
import 'screens/home_screen.dart';
import 'screens/journey_screen.dart';
import 'screens/symptoms_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/doctor_questions_screen.dart';
import 'services/firebase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await FirebaseService.initialize();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => PregnancyProvider(),
      child: const BabyBloomApp(),
    ),
  );
}

class BabyBloomApp extends StatelessWidget {
  const BabyBloomApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PregnancyProvider>(
      builder: (context, provider, _) {
        return MaterialApp(
          title: 'BabyBloom',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: provider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              child: child!,
            );
          },
          routes: {
            '/home': (context) => const MainShell(),
            '/welcome': (context) => const WelcomeScreen(),
          },
          home: _getHomeScreen(provider),
        );
      },
    );
  }

  Widget _getHomeScreen(PregnancyProvider provider) {
    if (!FirebaseService.isLoggedIn) {
      return const AuthScreen();
    }

    if (!provider.hasAttemptedLoad) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        provider.loadUserData();
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFE8738A)),
        ),
      );
    }

    if (provider.isLoadingData) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFE8738A)),
        ),
      );
    }

    if (!provider.isSetupComplete) {
      return const WelcomeScreen();
    }

    return const MainShell();
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _pageController;
  late Animation<double> _pageAnimation;

  final List<Widget> _screens = [
    const HomeScreen(),
    const JourneyScreen(),
    const SymptomsScreen(),
    const LearnScreen(),
    const SettingsScreen(),
  ];

  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.timeline_rounded,
    Icons.favorite_rounded,
    Icons.menu_book_rounded,
    Icons.settings_rounded,
  ];

  final List<String> _labels = [
    'Home',
    'Journey',
    'Symptoms',
    'Learn',
    'Settings'
  ];

  @override
  void initState() {
    super.initState();
    _pageController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _pageAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _pageController, curve: Curves.easeInOut),
    );
    _pageController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabChange(int index) {
    if (index == _currentIndex) return;
    _pageController.reset();
    setState(() => _currentIndex = index);
    _pageController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<PregnancyProvider>().isDarkMode;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: FadeTransition(
        opacity: _pageAnimation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.1, 0),
            end: const Offset(0, 0),
          ).animate(
            CurvedAnimation(parent: _pageController, curve: Curves.easeOut),
          ),
          child: _screens[_currentIndex],
        ),
      ),
      bottomNavigationBar: _buildFancyBottomNav(isDark, scheme),
    );
  }

  Widget _buildFancyBottomNav(bool isDark, ColorScheme scheme) {
    final navBg = isDark ? AppTheme.darkSurfaceColor : Colors.white;
    final unselected =
        isDark ? AppTheme.darkTextSecondary : const Color(0xFFC0C0C0);

    return Container(
      decoration: BoxDecoration(
        color: navBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, -8),
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabChange,
          type: BottomNavigationBarType.fixed,
          backgroundColor: navBg,
          elevation: 0,
          selectedItemColor: AppTheme.primaryColor,
          selectedLabelStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w700,
            fontSize: 12,
            letterSpacing: 0.5,
          ),
          unselectedItemColor: unselected,
          unselectedLabelStyle: GoogleFonts.nunito(
            fontWeight: FontWeight.w500,
            fontSize: 11,
          ),
          items: List.generate(
            _icons.length,
            (index) => BottomNavigationBarItem(
              icon: _buildNavIcon(index, false),
              activeIcon: _buildNavIcon(index, true),
              label: _labels[index],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(int index, bool isActive) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: isActive
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFE8738A),
                  Color(0xFFD65082),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(14),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: const Color(0xFFE8738A).withOpacity(0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                  spreadRadius: 1,
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _onTabChange(index),
          borderRadius: BorderRadius.circular(14),
          child: Center(
            child: Icon(
              _icons[index],
              color: isActive ? Colors.white : const Color(0xFFC0C0C0),
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
