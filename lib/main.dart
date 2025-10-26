import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:async';

// =========================================================================
// 1. GLOBAL STATE MODEL AND THEME DEFINITIONS
// =========================================================================

// --- Theme Colors ---
const Color lightPrimary = Color(0xFF4A9EFF); // Blue Adjusted for timer blue
const Color lightBackground = Color(0xFFF0F2F5);
const Color lightCard = Color(0xFFFFFFFF);
const Color lightText = Color(0xFF1D1E33);
const Color lightSecondaryCard = Color(0xFFE3E8F0);
const Color lightAccent1 = Color(0xFF00D9A3); // Green Accent
const Color lightAccent2 = Color(0xFFFF6B6B); // Red Accent
const Color lightBreakColor = Color(0xFFFF8E53); // Orange/Break

const Color darkPrimary = Color(0xFF4A9EFF); // Blue Accent
const Color darkBackground = Color(0xFF0A0E1A); // Deep background
const Color darkCard = Color(0xFF1A2332); // Darker Card
const Color darkText = Colors.white;
const Color darkSecondaryCard = Color(0xFF2A3342); // Lighter Dark Card
const Color darkAccent1 = Color(0xFF00D9A3); // Green Accent
const Color darkAccent2 = Color(0xFFFF6B6B); // Red Accent
const Color darkBreakColor = Color(0xFFFFB84D); // Orange/Break

// List of available avatar colors for user customization
const List<Color> avatarColors = [
  Color(0xFF6C63FF), // Purple
  Color(0xFF00FFA3), // Green
  Color(0xFF00D9FF), // Cyan
  Color(0xFFFF8E53), // Orange
];

class AppSettings {
  ThemeMode themeMode;
  String username;
  int avatarIndex;
  double focusDuration;
  double shortBreak;
  bool focusModeSounds;
  bool showLeaderboard;
  bool dailyGoalReminders;
  // --- New Mock Persistence Fields ---
  int totalSessionsCompleted;
  int totalFocusMinutes;
  // -----------------------------------

  AppSettings({
    this.themeMode = ThemeMode.dark,
    this.username = 'FocusNinja42',
    this.avatarIndex = 0,
    this.focusDuration = 25.0,
    this.shortBreak = 5.0,
    this.focusModeSounds = true,
    this.showLeaderboard = true,
    this.dailyGoalReminders = true,
    this.totalSessionsCompleted = 0,
    this.totalFocusMinutes = 0,
  });

  AppSettings copyWith({
    ThemeMode? themeMode,
    String? username,
    int? avatarIndex,
    double? focusDuration,
    double? shortBreak,
    bool? focusModeSounds,
    bool? showLeaderboard,
    bool? dailyGoalReminders,
    int? totalSessionsCompleted,
    int? totalFocusMinutes,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      username: username ?? this.username,
      avatarIndex: avatarIndex ?? this.avatarIndex,
      focusDuration: focusDuration ?? this.focusDuration,
      shortBreak: shortBreak ?? this.shortBreak,
      focusModeSounds: focusModeSounds ?? this.focusModeSounds,
      showLeaderboard: showLeaderboard ?? this.showLeaderboard,
      dailyGoalReminders: dailyGoalReminders ?? this.dailyGoalReminders,
      totalSessionsCompleted: totalSessionsCompleted ?? this.totalSessionsCompleted,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
    );
  }

  Color get avatarColor => avatarColors[avatarIndex % avatarColors.length];

  // Helper to calculate mock streak based on completed sessions
  int get currentStreak => totalSessionsCompleted ~/ 4;
}

// Global state notifier for all app settings
final ValueNotifier<AppSettings> appStateNotifier = ValueNotifier(AppSettings());

// Global authentication state notifier
final ValueNotifier<bool> isAuthenticatedNotifier = ValueNotifier(false);

// =========================================================================
// 2. MAIN APP WIDGET AND NAVIGATION SHELL
// =========================================================================

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppSettings>(
      valueListenable: appStateNotifier,
      builder: (context, settings, child) {
        return ValueListenableBuilder<bool>(
          valueListenable: isAuthenticatedNotifier,
          builder: (context, isAuthenticated, _) {
            return MaterialApp(
              title: 'Focus Ninja',
              themeMode: settings.themeMode,
              theme: _buildLightTheme(),
              darkTheme: _buildDarkTheme(),
              home: isAuthenticated ? const MainScreen() : const LoginPage(),
              debugShowCheckedModeBanner: false,
            );
          },
        );
      },
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBackground,
      primaryColor: darkPrimary,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimary,
        surface: darkCard,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: darkText),
        bodyMedium: TextStyle(color: darkText),
        titleLarge: TextStyle(color: darkText),
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData.light().copyWith(
      scaffoldBackgroundColor: lightBackground,
      primaryColor: lightPrimary,
      colorScheme: const ColorScheme.light(
        primary: lightPrimary,
        surface: lightCard,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: lightText),
        bodyMedium: TextStyle(color: lightText),
        titleLarge: TextStyle(color: lightText),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      const FocusSessionScreen(),
      const ProfilePage(initialScreenIndex: 0),
      const SettingsPage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary = Theme.of(context).primaryColor;
    final Color navBarColor = isDark ? darkCard : lightCard;
    final Color selectedColor = primary;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBarColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
            ),
          ],
        ),
        child: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.timer),
              label: 'Focus',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: 'Settings',
            ),
          ],
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.transparent, // Use Container color
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: selectedColor,
          unselectedItemColor: isDark ? Colors.white54 : lightText.withOpacity(0.6),
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// =========================================================================
// 3. FOCUS SESSION TIMER SCREEN
// =========================================================================

class FocusSessionScreen extends StatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  State<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends State<FocusSessionScreen>
    with TickerProviderStateMixin {
  late int _totalMinutes;
  late int _shortBreakMinutes;
  late int _longBreakMinutes;

  int _remainingSeconds = 0;
  // NOTE: _completedSessions removed, now driven by global state

  String _selectedPreset = 'Custom';
  bool _isAppBlockingEnabled = false;
  bool _isTimerRunning = false;
  bool _isPaused = false;
  bool _isBreak = false;

  Timer? _timer;

  // Mock list of blocked apps
  final List<String> _blockedApps = ['Discord', 'Instagram', 'YouTube', 'WhatsApp'];

  late AnimationController _rocketController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    // Initialize defaults from global settings
    final settings = appStateNotifier.value;
    _totalMinutes = settings.focusDuration.round();
    _shortBreakMinutes = settings.shortBreak.round();
    _longBreakMinutes = settings.shortBreak.round() * 3; // Long break is 3x short break
    _remainingSeconds = _totalMinutes * 60;
    _selectedPreset = 'Custom';

    // Rocket floating animation
    _rocketController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    // Pulse animation for running timer
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Listen to global settings changes
    appStateNotifier.addListener(_updateFromSettings);
    _updateFromSettings();
  }

  @override
  void dispose() {
    appStateNotifier.removeListener(_updateFromSettings);
    _timer?.cancel();
    _rocketController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _updateFromSettings() {
    if (mounted && !_isTimerRunning && !_isBreak) {
      final settings = appStateNotifier.value;
      // Only update timer duration if it was previously set to a custom value 
      // or if the current value is different from global settings
      if (_selectedPreset == 'Custom' || _totalMinutes != settings.focusDuration.round()) {
        setState(() {
          _totalMinutes = settings.focusDuration.round();
          _shortBreakMinutes = settings.shortBreak.round();
          _longBreakMinutes = settings.shortBreak.round() * 3;
          _remainingSeconds = _totalMinutes * 60;
          _selectedPreset = 'Custom';
        });
      }
    }
  }

  void _updateMinutes(int delta) {
    if (!_isTimerRunning) {
      setState(() {
        _totalMinutes = (_totalMinutes + delta).clamp(1, 180);
        _remainingSeconds = _totalMinutes * 60;
        _selectedPreset = 'Custom';
      });
      // Update global state immediately when changing minutes manually
      appStateNotifier.value = appStateNotifier.value.copyWith(
        focusDuration: _totalMinutes.toDouble(),
        shortBreak: _shortBreakMinutes.toDouble(),
      );
    }
  }

  void _selectPreset(String preset) {
    if (!_isTimerRunning) {
      int newTotalMinutes = _totalMinutes;
      int newShortBreakMinutes = _shortBreakMinutes;

      if (preset == 'Pomodoro') {
        newTotalMinutes = 25;
        newShortBreakMinutes = 5;
      } else if (preset == 'Deep Focus') {
        newTotalMinutes = 90;
        newShortBreakMinutes = 15;
      } else if (preset == 'Short Sprint') {
        newTotalMinutes = 15;
        newShortBreakMinutes = 3;
      } else if (preset == 'Custom') {
        // Load from settings when clicking Custom (to ensure current settings apply)
        final settings = appStateNotifier.value;
        newTotalMinutes = settings.focusDuration.round();
        newShortBreakMinutes = settings.shortBreak.round();
      }

      setState(() {
        _selectedPreset = preset;
        _totalMinutes = newTotalMinutes;
        _shortBreakMinutes = newShortBreakMinutes;
        _longBreakMinutes = newShortBreakMinutes * 3;
        _remainingSeconds = _totalMinutes * 60;
      });

      // Update global state to reflect the new primary focus setting
      appStateNotifier.value = appStateNotifier.value.copyWith(
        focusDuration: _totalMinutes.toDouble(),
        shortBreak: newShortBreakMinutes.toDouble(),
      );
    }
  }

  void _toggleAppBlocking() {
    setState(() {
      _isAppBlockingEnabled = !_isAppBlockingEnabled;
    });
  }

  void _removeApp(String app) {
    setState(() {
      _blockedApps.remove(app);
      // Optional: Add a subtle confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$app removed from blocked list.'),
          duration: const Duration(milliseconds: 800),
          backgroundColor: darkAccent2,
        ),
      );
    });
  }

  void _startTimer() {
    if (_remainingSeconds > 0) {
      setState(() {
        _isTimerRunning = true;
        _isPaused = false;
        _pulseController.repeat(reverse: true);
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _onTimerComplete();
          }
        });
      });
    }
  }

  void _pauseTimer() {
    setState(() {
      _isPaused = true;
    });
    _timer?.cancel();
    _pulseController.stop();
  }

  void _resumeTimer() {
    setState(() {
      _isPaused = false;
    });
    _startTimer();
    _pulseController.repeat(reverse: true);
  }

  void _stopTimer() {
    _timer?.cancel();
    _pulseController.stop();
    setState(() {
      _isTimerRunning = false;
      _isPaused = false;
      _isBreak = false;
      // Reset to current saved focus duration
      _totalMinutes = appStateNotifier.value.focusDuration.round();
      _remainingSeconds = _totalMinutes * 60;
    });
  }

  void _onTimerComplete() {
    _timer?.cancel();
    _pulseController.stop();

    if (!mounted) return;

    if (!_isBreak) {
      // Focus session completed
      final currentSettings = appStateNotifier.value;
      appStateNotifier.value = currentSettings.copyWith(
        totalSessionsCompleted: currentSettings.totalSessionsCompleted + 1,
        totalFocusMinutes: currentSettings.totalFocusMinutes + (currentSettings.focusDuration.round()),
      );

      setState(() {
        _isBreak = true;
        _isTimerRunning = false;

        // Determine break type
        int breakMinutes = (currentSettings.totalSessionsCompleted % 4 == 0)
            ? _longBreakMinutes
            : _shortBreakMinutes;
        _remainingSeconds = breakMinutes * 60;
      });

      _showCompletionDialog('Focus Session Complete!',
          'Great job! Time for a ${(_longBreakMinutes == _shortBreakMinutes) ? "" : ((currentSettings.totalSessionsCompleted % 4 == 0) ? "long" : "short")} break.');
    } else {
      // Break completed
      setState(() {
        _isBreak = false;
        _isTimerRunning = false;
        _remainingSeconds = _totalMinutes * 60;
      });

      _showCompletionDialog('Break Complete!', 'Ready for another focus session?');
    }
  }

  void _showCompletionDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Theme.of(context).primaryColor, darkAccent1],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.check_circle, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 20),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('OK', style: TextStyle(color: Theme.of(context).primaryColor)),
          ),
        ],
      ),
    );
  }

  void _showAnalyticsDialog() {
    final settings = appStateNotifier.value;
    int totalMinutes = settings.totalFocusMinutes;
    int hours = totalMinutes ~/ 60;
    int minutes = totalMinutes % 60;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.analytics, color: Theme.of(context).primaryColor, size: 24),
            const SizedBox(width: 12),
            Text(
              'Your Analytics',
              style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 20),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnalyticRow('Sessions Completed', settings.totalSessionsCompleted.toString()),
            const SizedBox(height: 12),
            _buildAnalyticRow('Total Focus Time', '${hours}h ${minutes}m'),
            const SizedBox(height: 12),
            _buildAnalyticRow('Current Streak (Cycles)', '${settings.currentStreak}'),
            const SizedBox(height: 12),
            _buildAnalyticRow('Session Duration Default', '${settings.focusDuration.round()} minutes'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: Theme.of(context).primaryColor)),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primary = Theme.of(context).primaryColor;
    final Color secondary = isDark ? darkAccent1 : lightAccent1;
    final Color breakColor = isDark ? darkBreakColor : lightBreakColor;
    final Color bgColor = isDark ? darkBackground : lightBackground;
    final Color cardColor = isDark ? darkCard : lightCard;
    final Color secondaryCard = isDark ? darkSecondaryCard : lightSecondaryCard;
    final Color textColor = isDark ? darkText : lightText;
    final Color secondaryTextColor = isDark ? Colors.white54 : lightText.withOpacity(0.6);

    // Determine the initial seconds for the current phase (used for _getProgress calculation)
    int initialSeconds = _totalMinutes * 60;
    if (_isBreak) {
      initialSeconds = (appStateNotifier.value.totalSessionsCompleted % 4 == 0)
          ? _longBreakMinutes * 60
          : _shortBreakMinutes * 60;
    }
    double currentProgress = 1 - (_remainingSeconds / (initialSeconds > 0 ? initialSeconds : 1));

    final totalSessions = appStateNotifier.value.totalSessionsCompleted;
    final currentStreak = appStateNotifier.value.currentStreak;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.5,
            colors: [
              _isTimerRunning
                  ? (isDark ? const Color(0xFF1A2F42) : primary.withOpacity(0.1))
                  : cardColor,
              bgColor,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // Top Bar with Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStatCard('Completed', totalSessions.toString(), Icons.check_circle, primary, secondaryCard, textColor, secondaryTextColor, isDark),
                      const SizedBox(width: 15),
                      _buildStatCard('Streak', '$currentStreak', Icons.local_fire_department, breakColor, secondaryCard, textColor, secondaryTextColor, isDark),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Rocket Icon with Animation
                  AnimatedBuilder(
                    animation: _rocketController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _rocketController.value * 5),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isBreak
                                  ? [breakColor, darkAccent2]
                                  : [primary, secondary],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: (_isBreak
                                    ? breakColor
                                    : primary)
                                    .withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Icon(
                            _isBreak ? Icons.coffee : Icons.rocket_launch,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 15),

                  // Title
                  Text(
                    _isBreak
                        ? 'Break Time'
                        : (_isTimerRunning ? 'Focus Mode Active' : 'Setup Focus Session'),
                    style: TextStyle(
                      fontSize: 14,
                      color: secondaryTextColor,
                    ),
                  ),

                  // Current time display (using total minutes for setup screen)
                  const SizedBox(height: 10),
                  Text(
                    _isTimerRunning || _isBreak
                        ? _formatTime(_remainingSeconds)
                        : '$_totalMinutes minutes',
                    style: TextStyle(
                      fontSize: _isTimerRunning || _isBreak ? 56 : 28,
                      fontWeight: FontWeight.bold,
                      color: _isBreak ? breakColor : textColor,
                      letterSpacing: _isTimerRunning || _isBreak ? 2 : 1,
                    ),
                  ),

                  if (_isTimerRunning || _isBreak)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        _isBreak
                            ? 'Take a rest, you earned it!'
                            : 'Stay focused, you got this!',
                        style: TextStyle(
                          fontSize: 14,
                          color: secondaryTextColor,
                        ),
                      ),
                    ),

                  const SizedBox(height: 30),

                  // Circular Timer with Arcs
                  SizedBox(
                    height: 320,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Background Circle
                        CustomPaint(
                          size: const Size(320, 320),
                          painter: BackgroundCirclePainter(secondaryCard),
                        ),

                        // Progress Arc
                        CustomPaint(
                          size: const Size(320, 320),
                          painter: ProgressArcPainter(
                            progress: currentProgress,
                            isRunning: _isTimerRunning,
                            isBreak: _isBreak,
                            primaryColor: primary,
                            breakColor: breakColor,
                            secondaryColor: secondary,
                          ),
                        ),

                        // Timer Circle
                        AnimatedBuilder(
                          animation: _isTimerRunning ? _pulseController : const AlwaysStoppedAnimation(1.0),
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _isTimerRunning ? _pulseController.value : 1.0,
                              child: Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: cardColor,
                                  border: Border.all(
                                    color: secondaryCard,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.5),
                                      blurRadius: 30,
                                      spreadRadius: 5,
                                    ),
                                    if (_isTimerRunning)
                                      BoxShadow(
                                        color: (_isBreak
                                            ? breakColor
                                            : primary)
                                            .withOpacity(0.3),
                                        blurRadius: 40,
                                        spreadRadius: 10,
                                      ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _isBreak ? 'Break' : 'Focus',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: secondaryTextColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (_isTimerRunning || _isPaused)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: secondaryCard.withOpacity(0.5),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 8,
                                                height: 8,
                                                decoration: BoxDecoration(
                                                  color: _isPaused
                                                      ? breakColor
                                                      : secondary,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                _isPaused ? 'Paused' : 'Running',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: secondaryTextColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        // Control buttons (only show when not running or on break)
                        if (!_isTimerRunning && !_isBreak) ...[
                          Positioned(
                            top: 30,
                            child: _buildControlButton(Icons.add, () => _updateMinutes(5), primary),
                          ),
                          Positioned(
                            right: 30,
                            child: _buildControlButton(Icons.add, () => _updateMinutes(1), primary),
                          ),
                          Positioned(
                            bottom: 30,
                            child: _buildControlButton(Icons.remove, () => _updateMinutes(-5), primary),
                          ),
                          Positioned(
                            left: 30,
                            child: _buildControlButton(Icons.remove, () => _updateMinutes(-1), primary),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Timer Control Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Action buttons when running
                      if (_isTimerRunning || _isPaused) ...[
                        _buildActionButton(
                          icon: _isPaused ? Icons.play_arrow : Icons.pause,
                          label: _isPaused ? 'Resume' : 'Pause',
                          onTap: _isPaused ? _resumeTimer : _pauseTimer,
                          color: breakColor,
                        ),
                        const SizedBox(width: 15),
                        _buildActionButton(
                          icon: Icons.stop,
                          label: 'Stop',
                          onTap: _stopTimer,
                          color: darkAccent2,
                        ),
                        // Action buttons when on break (but not running/paused)
                      ] else if (_isBreak) ...[
                        _buildActionButton(
                          icon: Icons.skip_next,
                          label: 'Skip Break',
                          onTap: () {
                            setState(() {
                              _isBreak = false;
                              _remainingSeconds = _totalMinutes * 60;
                            });
                          },
                          color: darkAccent2, // Red for skip
                        ),
                        const SizedBox(width: 15),
                        _buildActionButton(
                          icon: Icons.play_arrow,
                          label: 'Start Break',
                          onTap: _startTimer,
                          color: primary, // Blue/Green for start break
                        ),
                        // Main Start Button (shown when ready to start focus)
                      ] else ...[
                        GestureDetector(
                          onTap: _startTimer,
                          child: Container(
                            width: MediaQuery.of(context).size.width - 40,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [primary, secondary],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: primary.withOpacity(0.4),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.play_arrow, color: Colors.white, size: 24),
                                const SizedBox(width: 8),
                                Text(
                                  'Start Focus Session (${_formatTime(_totalMinutes * 60)})',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 25),

                  // Quick Presets (only show when not running)
                  if (!_isTimerRunning && !_isBreak) ...[
                    _buildPresetsCard(primary, cardColor, secondaryCard, textColor, secondaryTextColor),
                    const SizedBox(height: 20),
                  ],

                  // App Blocking Section
                  _buildAppBlockingCard(primary, secondaryCard, textColor, secondaryTextColor),

                  const SizedBox(height: 25),

                  // View Analytics
                  TextButton.icon(
                    onPressed: () {
                      _showAnalyticsDialog();
                    },
                    icon: Icon(Icons.analytics, size: 18, color: secondaryTextColor),
                    label: Text(
                      'View Analytics',
                      style: TextStyle(
                        fontSize: 14,
                        color: secondaryTextColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Widget Builders for FocusSessionScreen (omitted for brevity in markdown) ---

  Widget _buildStatCard(String label, String value, IconData icon, Color primary, Color secondaryCard, Color textColor, Color secondaryTextColor, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
        decoration: BoxDecoration(
          color: secondaryCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? darkSecondaryCard : lightSecondaryCard,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, darkAccent1],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      color: secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onTap, Color primary) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: primary.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Icon(
          icon,
          color: primary,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPresetButton(String title, String subtitle, bool isSelected, Color primary) {
    return GestureDetector(
      onTap: () => _selectPreset(title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [primary, darkAccent1],
                )
              : null,
          color: isSelected ? null : Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? primary : Theme.of(context).colorScheme.surface,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: primary.withOpacity(0.3),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? Colors.white70 : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.4),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetsCard(Color primary, Color cardColor, Color secondaryCard, Color textColor, Color secondaryTextColor) {
    // Determine the subtitle for the Custom button based on current _totalMinutes
    final customSubtitle = '$_totalMinutes min';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: secondaryCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.timer, color: primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Quick Presets',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _buildPresetButton(
                  'Pomodoro',
                  '25 min',
                  _selectedPreset == 'Pomodoro',
                  primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPresetButton(
                  'Deep Focus',
                  '90 min',
                  _selectedPreset == 'Deep Focus',
                  primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildPresetButton(
                  'Short Sprint',
                  '15 min',
                  _selectedPreset == 'Short Sprint',
                  primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPresetButton(
                  'Custom',
                  customSubtitle,
                  _selectedPreset == 'Custom' ||
                      !['Pomodoro', 'Deep Focus', 'Short Sprint'].contains(_selectedPreset),
                  primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAppBlockingCard(Color primary, Color secondaryCard, Color textColor, Color secondaryTextColor) {
    final Map<String, IconData> appIcons = {
      'Discord': Icons.discord,
      'Instagram': Icons.camera_alt,
      'YouTube': Icons.play_arrow,
      'WhatsApp': Icons.chat,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: secondaryCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.surface,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.block,
                    color: _isAppBlockingEnabled ? primary : secondaryTextColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'App Blocking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Block Distracting Apps',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: _toggleAppBlocking,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 56,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: _isAppBlockingEnabled
                        ? LinearGradient(
                            colors: [primary, darkAccent1],
                          )
                        : null,
                    color: _isAppBlockingEnabled
                        ? null
                        : Theme.of(context).colorScheme.surface,
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 300),
                    alignment: _isAppBlockingEnabled
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      width: 26,
                      height: 26,
                      margin: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // App Icons
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: _blockedApps.map((app) {
              return _buildAppIcon(app, appIcons[app]!, _isAppBlockingEnabled);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAppIcon(String appName, IconData icon, bool isBlockingEnabled) {
    final Map<String, Color> appColors = {
      'Discord': const Color(0xFF5865F2),
      'Instagram': const Color(0xFFE4405F),
      'YouTube': const Color(0xFFFF0000),
      'WhatsApp': const Color(0xFF25D366),
    };

    final Color appColor = appColors[appName]!;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Opacity(
          opacity: isBlockingEnabled ? 1.0 : 0.5,
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: appColor,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: isBlockingEnabled
                      ? [
                          BoxShadow(
                            color: appColor.withOpacity(0.4),
                            blurRadius: 12,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
                child: Icon(icon, color: Colors.white, size: 30),
              ),
              const SizedBox(height: 6),
              Text(
                appName,
                style: TextStyle(
                  fontSize: 10,
                  color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (isBlockingEnabled)
          Positioned(
            top: -5,
            right: -5,
            child: GestureDetector(
              onTap: () => _removeApp(appName),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF6B6B), Color(0xFFFF4444)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF4444).withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAnalyticRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).colorScheme.surface),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7), fontSize: 14),
          ),
          Text(
            value,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Custom Painters ---

class BackgroundCirclePainter extends CustomPainter {
  final Color trackColor;

  BackgroundCirclePainter(this.trackColor);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 30;

    // Background track
    final trackPaint = Paint()
      ..color = trackColor.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
  }

  @override
  bool shouldRepaint(covariant BackgroundCirclePainter oldDelegate) => oldDelegate.trackColor != trackColor;
}

class ProgressArcPainter extends CustomPainter {
  final double progress;
  final bool isRunning;
  final bool isBreak;
  final Color primaryColor;
  final Color breakColor;
  final Color secondaryColor;

  ProgressArcPainter({
    required this.progress,
    required this.isRunning,
    required this.isBreak,
    required this.primaryColor,
    required this.breakColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 30;

    final List<Color> colors = isBreak
        ? [breakColor, darkAccent2] // Red for break
        : [primaryColor, secondaryColor];

    // Progress arc
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: colors,
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // Glowing effect when running
    if (isRunning && progress > 0) {
      final glowPaint = Paint()
        ..shader = LinearGradient(
          colors: [
            colors.first.withOpacity(0.5),
            colors.last.withOpacity(0.5),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: radius))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 25
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        glowPaint,
      );
    }

    // Progress indicator circle
    if (progress > 0) {
      final indicatorAngle = -math.pi / 2 + sweepAngle;
      final indicatorX = center.dx + radius * math.cos(indicatorAngle);
      final indicatorY = center.dy + radius * math.sin(indicatorAngle);

      final indicatorPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(Offset(indicatorX, indicatorY), 8, indicatorPaint);
    }
  }

  @override
  bool shouldRepaint(ProgressArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isRunning != isRunning ||
        oldDelegate.isBreak != isBreak ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.breakColor != breakColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}

// =========================================================================
// 4. PROFILE PAGE
// =========================================================================

class ProfilePage extends StatefulWidget {
  final int initialScreenIndex;
  const ProfilePage({super.key, required this.initialScreenIndex});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  late AnimationController _avatarController;
  late AnimationController _cardController;
  late AnimationController _floatingController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _avatarController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _cardController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _scaleAnimation = CurvedAnimation(
      parent: _avatarController,
      curve: Curves.elasticOut,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeIn),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardController, curve: Curves.easeOut));

    _avatarController.forward();
    _cardController.forward();
  }

  @override
  void dispose() {
    _avatarController.dispose();
    _cardController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  void _navigateToSettings() {
    final mainScreenState = context.findAncestorStateOfType<_MainScreenState>();
    if (mainScreenState != null) {
      mainScreenState._onItemTapped(2); // Index 2 is Settings
    }
  }

  void _handleLogout() {
    isAuthenticatedNotifier.value = false;
  }


  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardColor = isDark ? darkCard : lightCard;
    final Color background = isDark ? darkBackground : lightBackground;
    final Color primary = Theme.of(context).primaryColor;

    return ValueListenableBuilder<AppSettings>(
      valueListenable: appStateNotifier,
      builder: (context, settings, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  background,
                  isDark ? darkCard : lightSecondaryCard,
                  background,
                ],
              ),
            ),
            child: Stack(
              children: [
                // Animated background particles (only visible in Dark Mode)
                if (isDark)
                  ...List.generate(20, (index) => _buildFloatingParticle(index, primary)),

                SafeArea(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 20),
                          _buildAvatar(settings.avatarColor, primary),
                          const SizedBox(height: 16),
                          Text(
                            settings.username,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: isDark ? darkText : lightText,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 30),
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: _buildJourneyCard(cardColor, primary, isDark, settings),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: _buildStreakCard(cardColor, isDark, settings),
                            ),
                          ),
                          const SizedBox(height: 20),
                          SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: _buildAchievements(cardColor, isDark, settings),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Row(
                            children: [
                              Expanded(
                                child: _buildPrimaryButton('Settings', _navigateToSettings, primary),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSecondaryButton('Log Out', _handleLogout, primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingParticle(int index, Color primary) {
    final random = math.Random(index);
    final size = random.nextDouble() * 4 + 2;
    final left = random.nextDouble() * 350;
    final top = random.nextDouble() * 700;

    return Positioned(
      left: left,
      top: top,
      child: AnimatedBuilder(
        animation: _floatingController,
        builder: (context, child) {
          final double sineOffset = random.nextDouble() * 0.5;
          final double cosOffset = random.nextDouble() * 0.5;

          return Transform.translate(
            offset: Offset(
              math.sin(_floatingController.value * 2 * math.pi + sineOffset) * 10,
              math.cos(_floatingController.value * 2 * math.pi + cosOffset) * 10,
            ),
            child: Opacity(
              opacity: 0.3,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: primary.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(Color avatarColor, Color primary) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color innerColor = isDark ? darkCard : lightCard;

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              avatarColor,
              primary.withOpacity(0.8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: avatarColor.withOpacity(0.5),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: innerColor,
          ),
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            radius: 60,
            backgroundColor: Colors.transparent,
            child: Icon(
              Icons.person,
              size: 70,
              color: avatarColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJourneyCard(Color cardColor, Color primary, bool isDark, AppSettings settings) {
    final Color textColor = isDark ? darkText : lightText;
    final Color progressBg = isDark ? darkBackground.withOpacity(0.5) : lightSecondaryCard;

    // Mock calculations for display
    const int maxLevelXP = 1000;
    const int currentLevel = 3; // Hardcoded for aesthetics
    final int mockXP = settings.totalFocusMinutes * 2;
    final double progress = (mockXP % maxLevelXP) / maxLevelXP;

    // Total focus hours/minutes
    final int totalMinutes = settings.totalFocusMinutes;
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;
    final String totalTimeText = '${hours}h ${minutes}m';

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primary.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(isDark ? 0.1 : 0.05),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Journey',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.shield,
                  color: primary,
                  size: 32,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Level $currentLevel: Challenger ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const Text('🏆', style: TextStyle(fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 1500),
                        tween: Tween(begin: 0.0, end: progress),
                        builder: (context, value, child) {
                          return LinearProgressIndicator(
                            value: value,
                            backgroundColor: progressBg,
                            valueColor: AlwaysStoppedAnimation<Color>(primary),
                            minHeight: 8,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                        'XP: ${mockXP % maxLevelXP} / $maxLevelXP',
                        style: TextStyle(
                          fontSize: 12,
                          color: textColor.withOpacity(0.6),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  const Icon(
                    Icons.monetization_on,
                    color: Colors.amber,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    totalTimeText,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCard(Color cardColor, bool isDark, AppSettings settings) {
    final Color accentColor = isDark ? darkAccent1 : lightAccent1; // Green accent
    final Color textColor = isDark ? darkText : lightText;
    final Color progressBg = isDark ? darkBackground.withOpacity(0.5) : lightSecondaryCard;
    final Color secondaryAccent = isDark ? darkAccent2 : lightAccent2; // Red accent

    final int completedSessions = settings.totalSessionsCompleted;
    final int streak = settings.currentStreak;
      
    // Mock daily goal logic: assume 6 sessions (3 hours) per day, today's progress is 2 sessions
    const int dailyGoalSessions = 6;  
    const int mockTodaySessions = 2;  
    final double dailyProgress = mockTodaySessions / dailyGoalSessions;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: secondaryAccent.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [secondaryAccent, secondaryAccent.withOpacity(0.8)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: secondaryAccent.withOpacity(0.5),
                          blurRadius: 15,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.local_fire_department,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Sessions',
                        style: TextStyle(
                          fontSize: 14,
                          color: textColor.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$completedSessions',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Current Streak",
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$streak cycles',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Daily Progress Indicator
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Daily Goal Progress: $mockTodaySessions / $dailyGoalSessions sessions',
                style: TextStyle(
                  fontSize: 14,
                  color: textColor.withOpacity(0.8),
                ),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: TweenAnimationBuilder<double>(
                  duration: const Duration(milliseconds: 1500),
                  tween: Tween(begin: 0.0, end: dailyProgress),
                  builder: (context, value, child) {
                    return LinearProgressIndicator(
                      value: value,
                      backgroundColor: progressBg,
                      valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                      minHeight: 8,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievements(Color cardColor, bool isDark, AppSettings settings) {
    final Color textColor = isDark ? darkText : lightText;
    final Color primary = Theme.of(context).primaryColor;

    // Dynamic Badges based on mock stats
    final bool hasNightOwl = settings.totalSessionsCompleted >= 5;
    final bool hasDailyFocus = settings.totalFocusMinutes >= 60;
    final bool hasConsistency = settings.currentStreak >= 1;
    final bool hasTimeMaster = settings.totalFocusMinutes >= 180;

    List<_BadgeData> badges = [
      _BadgeData(Icons.nightlight_round, 'Night Owl', const Color(0xFF6C63FF), hasNightOwl, 0),
      _BadgeData(Icons.calendar_today, 'Daily Focus', const Color(0xFF00D9FF), hasDailyFocus, 200),
      _BadgeData(Icons.fitness_center, 'Consistency\nKing', const Color(0xFFFFD700), hasConsistency, 400),
      _BadgeData(Icons.timer, 'Time Master', const Color(0xFF00FFA3), hasTimeMaster, 600),
    ];

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Achievements & Badges',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: badges.map((badge) => _buildBadge(badge, isDark, textColor)).toList(),
          ),
        ],
      ),
    );
  }
}

// Helper class for badge data
class _BadgeData {
  final IconData icon;
  final String label;
  final Color color;
  final bool unlocked;
  final int delay;

  _BadgeData(this.icon, this.label, this.color, this.unlocked, this.delay);
}

// Separate widget for better readability and animation control
Widget _buildBadge(_BadgeData badge, bool isDark, Color textColor) {
  final Color effectColor = badge.unlocked ? badge.color : Colors.white10;

  return TweenAnimationBuilder<double>(
    duration: Duration(milliseconds: 800 + badge.delay),
    tween: Tween(begin: 0.0, end: 1.0),
    curve: Curves.elasticOut,
    builder: (context, value, child) {
      return Transform.scale(
        scale: value,
        child: Opacity(
          opacity: badge.unlocked ? 1.0 : 0.5,
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: effectColor.withOpacity(isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: effectColor.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: effectColor.withOpacity(isDark ? 0.3 : 0.1),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(badge.icon, color: badge.unlocked ? badge.color : Colors.white54, size: 32),
              ),
              const SizedBox(height: 8),
              Text(
                badge.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: textColor.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

// Common Button Widgets (Duplicated for consistency)
Widget _buildPrimaryButton(String text, VoidCallback onTap, Color primary) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primary, darkAccent1],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: primary.withOpacity(0.4),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _buildSecondaryButton(String text, VoidCallback onTap, Color primary) {
  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: primary, width: 2),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primary,
              letterSpacing: 1,
            ),
          ),
        ),
      ),
    ),
  );
}

// =========================================================================
// 5. SETTINGS PAGE
// =========================================================================

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _showAvatarPicker(AppSettings settings) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).colorScheme.surface,
          title: Text('Select Avatar Color', style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color)),
          content: Wrap(
            spacing: 10,
            children: List.generate(avatarColors.length, (index) {
              final color = avatarColors[index];
              return GestureDetector(
                onTap: () {
                  appStateNotifier.value = settings.copyWith(avatarIndex: index);
                  Navigator.of(context).pop();
                },
                child: CircleAvatar(
                  radius: 25,
                  backgroundColor: color,
                  child: settings.avatarIndex == index
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Close', style: TextStyle(color: Theme.of(context).primaryColor)),
            ),
          ],
        );
      },
    );
  }

  void _navigateToHelpAndSupport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HelpAndSupportPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardColor = isDark ? darkCard : lightCard;
    final Color background = isDark ? darkBackground : lightBackground;
    final Color primary = Theme.of(context).primaryColor;
    final Color textColor = isDark ? darkText : lightText;
    final Color secondaryCard = isDark ? darkSecondaryCard : lightSecondaryCard;

    return ValueListenableBuilder<AppSettings>(
      valueListenable: appStateNotifier,
      builder: (context, settings, child) {
        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  background,
                  isDark ? darkCard : lightSecondaryCard,
                  background,
                ],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        // Back button removed since this is a top-level tab, but keeping the layout
                        const SizedBox(width: 8),
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Content
                  Expanded(
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Account Section
                            _buildSectionTitle('Account', textColor),
                            const SizedBox(height: 12),
                            _buildAccountCard(cardColor, primary, textColor, settings),
                            const SizedBox(height: 24),

                            // App Preferences
                            _buildSectionTitle('App Preferences', textColor),
                            const SizedBox(height: 12),
                            _buildPreferencesCard(cardColor, primary, textColor, settings),
                            const SizedBox(height: 24),

                            // Pomodoro Timer Defaults
                            _buildSectionTitle('Pomodoro Timer Defaults', textColor),
                            const SizedBox(height: 12),
                            _buildTimerCard(cardColor, primary, textColor, secondaryCard, settings),
                            const SizedBox(height: 24),

                            // Gamification
                            _buildSectionTitle('Gamification', textColor),
                            const SizedBox(height: 12),
                            _buildGamificationCard(cardColor, primary, textColor, settings),
                            const SizedBox(height: 30),

                            // Bottom Buttons
                            Row(
                              children: [
                                Expanded(
                                  // --- UPDATED to navigate to new page ---
                                  child: _buildPrimaryButton('Help & Support', () => _navigateToHelpAndSupport(context), primary),
                                  // ----------------------------------------
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildSecondaryButton('Log Out', () => isAuthenticatedNotifier.value = false, primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- Utility Widgets (Duplicated from ProfilePage for single-file self-containment) ---

  Widget _buildPrimaryButton(String text, VoidCallback onTap, Color primary) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primary, darkAccent1],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: primary.withOpacity(0.4),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Center(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecondaryButton(String text, VoidCallback onTap, Color primary) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: primary, width: 2),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primary,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: textColor.withOpacity(0.7),
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required Color iconColor,
    required Color cardColor,
    required Color textColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Material(
      color: cardColor,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 20.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(
      color: Theme.of(context).textTheme.bodyLarge?.color?.withOpacity(0.12),
      height: 1,
      thickness: 1,
    );
  }

  Widget _buildCustomSwitch(bool value, Function(bool) onChanged, Color primary) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value ? primary : (Theme.of(context).brightness == Brightness.dark ? Colors.white24 : Colors.black12),
          boxShadow: value
              ? [
                  BoxShadow(
                    color: primary.withOpacity(0.5),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : [],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Content Widgets ---

  Widget _buildAccountCard(Color cardColor, Color primary, Color textColor, AppSettings settings) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            _buildSettingsItem(
              icon: Icons.person_outline,
              title: 'Edit Profile (Avatar)',
              iconColor: primary,
              cardColor: cardColor,
              textColor: textColor,
              onTap: () => _showAvatarPicker(settings),
              trailing: CircleAvatar(
                radius: 12,
                backgroundColor: settings.avatarColor,
                child: const Icon(Icons.edit, size: 10, color: Colors.white),
              ),
            ),
            _buildDivider(),
            _buildSettingsItem(
              icon: Icons.lock_outline,
              title: 'Change Password',
              iconColor: primary,
              cardColor: cardColor,
              textColor: textColor,
              onTap: () { /* Placeholder for password change modal/screen */ },
              trailing: Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.5), size: 18),
            ),
            _buildDivider(),
            _buildSettingsItem(
              icon: Icons.mail_outline,
              title: 'Email Notifications',
              iconColor: primary,
              cardColor: cardColor,
              textColor: textColor,
              onTap: () { /* Placeholder for notification settings modal/screen */ },
              trailing: Icon(Icons.arrow_forward_ios, color: textColor.withOpacity(0.5), size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreferencesCard(Color cardColor, Color primary, Color textColor, AppSettings settings) {
    void updateThemeMode(bool value) {
      final newMode = value ? ThemeMode.dark : ThemeMode.light;
      appStateNotifier.value = settings.copyWith(themeMode: newMode);
    }

    void updateFocusSounds(bool value) {
      appStateNotifier.value = settings.copyWith(focusModeSounds: value);
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
        ],
      ),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 20),
      child: Column(
        children: [
          // Dark Mode Toggle
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF8E53).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    (settings.themeMode == ThemeMode.dark) ? '🌙' : '☀️',
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Dark Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor)),
                ),
                _buildCustomSwitch(settings.themeMode == ThemeMode.dark, updateThemeMode, primary),
              ],
            ),
          ),

          _buildDivider(),

          // Focus Mode Sounds Toggle
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: darkAccent1.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.volume_up, color: darkAccent1, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Focus Mode Sounds', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor)),
                      Text('Choose sounds from our sound packs.', style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.5))),
                    ],
                  ),
                ),
                _buildCustomSwitch(settings.focusModeSounds, updateFocusSounds, darkAccent1),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerCard(Color cardColor, Color primary, Color textColor, Color trackColor, AppSettings settings) {
    // --- FIX APPLIED HERE ---
    const double minFocus = 10.0;
    const double maxFocus = 60.0;
    final double safeFocusDuration = settings.focusDuration.clamp(minFocus, maxFocus);
    // ------------------------

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Focus Duration Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Focus Duration (mins)', style: TextStyle(fontSize: 14, color: textColor.withOpacity(0.7))),
              Text('${settings.focusDuration.round()} min', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primary)),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: primary,
              inactiveTrackColor: trackColor,
              thumbColor: primary,
              overlayColor: primary.withOpacity(0.3),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              // Use the CLAMPED value here for the initial position, but use the original value if it falls within the current range.
              value: safeFocusDuration,
              min: minFocus,
              max: maxFocus,
              divisions: (maxFocus - minFocus).toInt(), // 50 divisions for 10 to 60
              label: safeFocusDuration.round().toString(),
              onChanged: (value) {
                // When changed, update the global state with the new value.
                appStateNotifier.value = settings.copyWith(focusDuration: value);
              },
            ),
          ),
          const SizedBox(height: 20),

          // Short Break Slider
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Short Break (mins)', style: TextStyle(fontSize: 14, color: textColor.withOpacity(0.7))),
              Text('${settings.shortBreak.round()} min', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkAccent1)),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: darkAccent1,
              inactiveTrackColor: trackColor,
              thumbColor: darkAccent1,
              overlayColor: darkAccent1.withOpacity(0.3),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: settings.shortBreak,
              min: 1,
              max: 15,
              divisions: 14,
              label: settings.shortBreak.round().toString(),
              onChanged: (value) {
                appStateNotifier.value = settings.copyWith(shortBreak: value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGamificationCard(Color cardColor, Color primary, Color textColor, AppSettings settings) {
    void updateLeaderboard(bool value) {
      appStateNotifier.value = settings.copyWith(showLeaderboard: value);
    }

    void updateReminders(bool value) {
      appStateNotifier.value = settings.copyWith(dailyGoalReminders: value);
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primary.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(color: primary.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.emoji_events, color: primary, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Show Leaderboard Rank', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor)),
                        Text('Display your rank among other users.', style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.5))),
                      ],
                    ),
                  ),
                  _buildCustomSwitch(settings.showLeaderboard, updateLeaderboard, primary),
                ],
              ),
            ),
            _buildDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: darkAccent1.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.notifications_active, color: darkAccent1, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Daily Goal Reminders', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: textColor)),
                        Text('Receive notifications to meet your daily focus goal.', style: TextStyle(fontSize: 12, color: textColor.withOpacity(0.5))),
                      ],
                    ),
                  ),
                  _buildCustomSwitch(settings.dailyGoalReminders, updateReminders, darkAccent1),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 8. HELP AND SUPPORT PAGE (NEW SECTION)
// =========================================================================

class HelpAndSupportPage extends StatefulWidget {
  const HelpAndSupportPage({super.key});

  @override
  State<HelpAndSupportPage> createState() => _HelpAndSupportPageState();
}

class _HelpAndSupportPageState extends State<HelpAndSupportPage> with SingleTickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  final List<Map<String, String>> faqs = [
    {
      'question': 'How does the Pomodoro timer work?',
      'answer': 'The classic Pomodoro technique uses a 25-minute focus session followed by a 5-minute short break. After four sessions, you get a longer break (default 15 minutes). Our app lets you customize these durations in Settings.',
    },
    {
      'question': 'What is "App Blocking"?',
      'answer': 'App Blocking is a feature designed to prevent distractions. When active, it attempts to block access to pre-selected distracting apps (like social media) for the duration of your focus session, helping you maintain deep work.',
    },
    {
      'question': 'How is my "Streak" calculated?',
      'answer': 'Your streak is calculated based on completed cycles. One cycle is typically four focus sessions followed by one long break. Maintaining a streak encourages daily consistency and dedication to your focus goals.',
    },
    {
      'question': 'How do I change my avatar color?',
      'answer': 'You can change your avatar color in the Settings tab, under the "Account" section. Tap "Edit Profile (Avatar)" to choose from the available color palettes.',
    },
    {
      'question': 'My timer isn\'t running correctly.',
      'answer': 'Please ensure the app has the necessary background permissions. On some devices, battery optimization settings can interfere with background timers. Check your device settings for "Focus Fiesta" permissions.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _handleContactSupport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Simulating sending email to support...'),
        backgroundColor: darkAccent1,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color cardColor = isDark ? darkCard : lightCard;
    final Color background = isDark ? darkBackground : lightBackground;
    final Color primary = Theme.of(context).primaryColor;
    final Color textColor = isDark ? darkText : lightText;
    final Color secondaryTextColor = isDark ? Colors.white70 : lightText.withOpacity(0.7);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Help & Support',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              background,
              isDark ? darkCard : lightSecondaryCard,
              background,
            ],
          ),
        ),
        child: SafeArea(
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Frequently Asked Questions (FAQ)',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // FAQ List - Animated Accordion
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: primary.withOpacity(0.3), width: 1),
                      boxShadow: [
                        BoxShadow(color: primary.withOpacity(0.1), blurRadius: 10, spreadRadius: 1),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Column(
                        children: faqs.map((faq) {
                          return _AnimatedExpansionTile(
                            question: faq['question']!,
                            answer: faq['answer']!,
                            primaryColor: primary,
                            textColor: textColor,
                            secondaryTextColor: secondaryTextColor,
                            cardColor: cardColor,
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 30),

                  // Contact Support CTA
                  Text(
                    'Still need help?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: primary,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Our support team is ready to assist you. Send us a message and we\'ll get back to you right away.',
                    style: TextStyle(
                      fontSize: 14,
                      color: secondaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Animated Button
                  _buildPrimaryButton('Contact Support via Email', _handleContactSupport, primary),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Custom Animated Expansion Tile for smooth FAQ experience
class _AnimatedExpansionTile extends StatefulWidget {
  final String question;
  final String answer;
  final Color primaryColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color cardColor;

  const _AnimatedExpansionTile({
    required this.question,
    required this.answer,
    required this.primaryColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.cardColor,
  });

  @override
  State<_AnimatedExpansionTile> createState() => __AnimatedExpansionTileState();
}

class __AnimatedExpansionTileState extends State<_AnimatedExpansionTile> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  late Animation<double> _iconTurns;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeInQuad));
    _iconTurns = _controller.drive(Tween<double>(begin: 0.0, end: 0.5).chain(CurveTween(curve: Curves.easeIn)));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 20, top: 8),
      child: Text(
        widget.answer,
        style: TextStyle(
          fontSize: 15,
          color: widget.secondaryTextColor.withOpacity(0.8),
          height: 1.5,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: widget.cardColor,
          child: InkWell(
            onTap: _handleTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              child: Row(
                children: [
                  Icon(
                    Icons.help_outline,
                    color: widget.primaryColor,
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.question,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: widget.textColor,
                      ),
                    ),
                  ),
                  RotationTransition(
                    turns: _iconTurns,
                    child: Icon(
                      Icons.expand_more,
                      color: widget.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ClipRect(
          child: Align(
            alignment: Alignment.center,
            heightFactor: _heightFactor.value,
            child: _buildContent(),
          ),
        ),
        Divider(
          color: widget.textColor.withOpacity(0.1),
          height: 1,
          thickness: 1,
          indent: 20,
          endIndent: 20,
        ),
      ],
    );
  }
}

// =========================================================================
// 6. LOGIN PAGE AND HELPERS
// =========================================================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  late AnimationController _rocketController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _buttonController;
  late AnimationController _sparkleController;

  late Animation<double> _rocketAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _buttonScale;
  late Animation<double> _sparkleRotation;

  @override
  void initState() {
    super.initState();

    // Mock login credentials for testing
    _emailController.text = 'user@focus.ninja';
    _passwordController.text = 'password';

    // Rocket floating animation
    _rocketController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _rocketAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _rocketController, curve: Curves.easeInOut),
    );

    // Fade in animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    // Slide up animation
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    // Button pulse animation
    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _buttonScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
    );

    // Sparkle rotation
    _sparkleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    _sparkleRotation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      _sparkleController,
    );

    // Start animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _rocketController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _buttonController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  void _handleLogin() {
    // Mock authentication logic
    const String mockEmail = 'user@focus.ninja';
    const String mockPassword = 'password';

    if (_emailController.text == mockEmail && _passwordController.text == mockPassword) {
      // Success: Navigate to MainScreen by updating global auth state
      isAuthenticatedNotifier.value = true;
    } else {
      // Show error message using SnackBar (since alert() is forbidden)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login Failed: Invalid email or password.'),
          backgroundColor: Color(0xFFFF6B6B),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _navigateToSignup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignupPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = darkPrimary;
    final accentColor = darkAccent1;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.5, -0.3),
            radius: 1.2,
            colors: [
              Color(0xFF1a2332),
              Color(0xFF0a0e1a),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated stars background
            ...List.generate(50, (index) {
              return TwinklingStarWidget(
                key: ValueKey(index),
                left: (index * 37) % MediaQuery.of(context).size.width,
                top: (index * 53) % MediaQuery.of(context).size.height,
                delay: index * 50,
              );
            }),
            // Animated sparkle decoration
            Positioned(
              right: 30,
              bottom: 50,
              child: AnimatedBuilder(
                animation: _sparkleRotation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _sparkleRotation.value,
                    child: Icon(
                      Icons.auto_awesome,
                      color: Colors.white.withOpacity(0.4),
                      size: 40,
                    ),
                  );
                },
              ),
            ),
            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Animated Rocket Icon
                          AnimatedBuilder(
                            animation: _rocketAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, _rocketAnimation.value),
                                child: Hero(
                                  tag: 'rocket',
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [primaryColor, accentColor],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: primaryColor.withOpacity(0.3),
                                          blurRadius: 20,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.rocket_launch,
                                      size: 50,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          // Title with fade
                          const Text(
                            'Focus Fiesta',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 48),
                          // Heading
                          const Text(
                            'Conquer JEE with Focus',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 48),
                          // Email TextField with animation
                          _AnimatedTextField(
                            controller: _emailController,
                            hintText: 'Email',
                            keyboardType: TextInputType.emailAddress,
                            delay: 200,
                            focusColor: primaryColor,
                            baseColor: accentColor,
                          ),
                          const SizedBox(height: 20),
                          // Password TextField with animation
                          _AnimatedTextField(
                            controller: _passwordController,
                            hintText: 'Password',
                            obscureText: true,
                            delay: 400,
                            focusColor: primaryColor,
                            baseColor: accentColor,
                          ),
                          const SizedBox(height: 32),
                          // Animated Login Button
                          AnimatedBuilder(
                            animation: _buttonScale,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _buttonScale.value,
                                child: Container(
                                  width: double.infinity,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [primaryColor, accentColor],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryColor.withOpacity(0.4),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _handleLogin,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: const Text(
                                      'Login',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          // Forgot Password
                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Forgot Password functionality TBD.'),
                                  duration: Duration(milliseconds: 800),
                                ),
                              );
                            },
                            child: Text(
                              'Forgot Password?',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.7),
                              ),
                            ),
                          ),
                          const SizedBox(height: 32),
                          // Social Login Buttons with stagger animation
                          Row(
                            children: [
                              Expanded(
                                child: _AnimatedSocialButton(
                                  icon: Icons.g_mobiledata, // Placeholder for Google Icon
                                  label: 'Google',
                                  delay: 600,
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Google Sign-in TBD.'),
                                        duration: Duration(milliseconds: 800),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _AnimatedSocialButton(
                                  icon: Icons.apple,
                                  label: 'Apple',
                                  delay: 800,
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Apple Sign-in TBD.'),
                                        duration: Duration(milliseconds: 800),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 32),
                          // Sign up text (Now navigates)
                          TextButton(
                            onPressed: _navigateToSignup,
                            child: Text(
                              "Don't have an account? Sign up now.",
                              style: TextStyle(
                                fontSize: 16,
                                color: primaryColor.withOpacity(0.9),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =========================================================================
// 7. SIGNUP PAGE
// =========================================================================

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> with TickerProviderStateMixin {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  late AnimationController _rocketController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _buttonController;
  late AnimationController _sparkleController;

  late Animation<double> _rocketAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _buttonScale;
  late Animation<double> _sparkleRotation;

  @override
  void initState() {
    super.initState();

    // Initialize all controllers
    _rocketController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);
    _rocketAnimation = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _rocketController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeIn),
    );

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _buttonController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);
    _buttonScale = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
    );

    _sparkleController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat();
    _sparkleRotation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      _sparkleController,
    );

    // Start initial animations
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _rocketController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _buttonController.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  void _handleSignup() {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration Failed: Passwords do not match.'),
          backgroundColor: Color(0xFFFF6B6B),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    if (_usernameController.text.isEmpty || _emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Registration Failed: Please fill in all fields.'),
          backgroundColor: Color(0xFFFF6B6B),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    
    // Mock successful registration and login:
    appStateNotifier.value = appStateNotifier.value.copyWith(username: _usernameController.text);
    isAuthenticatedNotifier.value = true;
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = darkPrimary;
    final accentColor = darkAccent1;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Create Account',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.5, -0.3),
            radius: 1.2,
            colors: [
              Color(0xFF1a2332),
              Color(0xFF0a0e1a),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated stars background
            ...List.generate(50, (index) {
              return TwinklingStarWidget(
                key: ValueKey(index),
                left: (index * 37) % MediaQuery.of(context).size.width,
                top: (index * 53) % MediaQuery.of(context).size.height,
                delay: index * 50,
              );
            }),
            // Animated sparkle decoration
            Positioned(
              left: 30,
              top: 50,
              child: AnimatedBuilder(
                animation: _sparkleRotation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: -_sparkleRotation.value,
                    child: Icon(
                      Icons.star,
                      color: darkAccent1.withOpacity(0.5),
                      size: 40,
                    ),
                  );
                },
              ),
            ),
            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Animated Rocket Icon
                          AnimatedBuilder(
                            animation: _rocketAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(0, _rocketAnimation.value),
                                child: Hero(
                                  tag: 'rocket',
                                  child: Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [primaryColor, accentColor],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: primaryColor.withOpacity(0.3),
                                          blurRadius: 20,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.rocket_launch,
                                      size: 50,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'Launch Your Focus Journey',
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 40),

                          // --- Animated Input Fields (Staggered Entry) ---

                          // Username
                          _AnimatedTextField(
                            controller: _usernameController,
                            hintText: 'Username (FocusNinja)',
                            keyboardType: TextInputType.text,
                            delay: 200,
                            focusColor: primaryColor,
                            baseColor: accentColor,
                          ),
                          const SizedBox(height: 16),

                          // Email
                          _AnimatedTextField(
                            controller: _emailController,
                            hintText: 'Email Address',
                            keyboardType: TextInputType.emailAddress,
                            delay: 400,
                            focusColor: primaryColor,
                            baseColor: accentColor,
                          ),
                          const SizedBox(height: 16),

                          // Password
                          _AnimatedTextField(
                            controller: _passwordController,
                            hintText: 'Password',
                            obscureText: true,
                            delay: 600,
                            focusColor: primaryColor,
                            baseColor: accentColor,
                          ),
                          const SizedBox(height: 16),

                          // Confirm Password
                          _AnimatedTextField(
                            controller: _confirmPasswordController,
                            hintText: 'Confirm Password',
                            obscureText: true,
                            delay: 800,
                            focusColor: primaryColor,
                            baseColor: accentColor,
                          ),
                          const SizedBox(height: 32),

                          // Animated Signup Button
                          AnimatedBuilder(
                            animation: _buttonScale,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _buttonScale.value,
                                child: Container(
                                  width: double.infinity,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [primaryColor, accentColor],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                    borderRadius: BorderRadius.circular(30),
                                    boxShadow: [
                                      BoxShadow(
                                        color: primaryColor.withOpacity(0.4),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton(
                                    onPressed: _handleSignup,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                    ),
                                    child: const Text(
                                      'Sign Up & Launch',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),

                          // Login Link
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Already have an account? Log In.',
                              style: TextStyle(
                                fontSize: 16,
                                color: primaryColor.withOpacity(0.9),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Twinkling star widget
class TwinklingStarWidget extends StatefulWidget {
  final double left;
  final double top;
  final int delay;

  const TwinklingStarWidget({
    super.key,
    required this.left,
    required this.top,
    required this.delay,
  });

  @override
  State<TwinklingStarWidget> createState() => _TwinklingStarWidgetState();
}

class _TwinklingStarWidgetState extends State<TwinklingStarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: 1500 + (widget.delay % 1000)),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    Future.delayed(Duration(milliseconds: widget.delay % 1000), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.left,
      top: widget.top,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Opacity(
            opacity: _animation.value,
            child: Container(
              width: 2,
              height: 2,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(_animation.value * 0.5),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// Animated TextField
class _AnimatedTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int delay;
  final Color focusColor;
  final Color baseColor;

  const _AnimatedTextField({
    required this.controller,
    required this.hintText,
    this.obscureText = false,
    this.keyboardType,
    required this.delay,
    required this.focusColor,
    required this.baseColor,
  });

  @override
  State<_AnimatedTextField> createState() => _AnimatedTextFieldState();
}

class _AnimatedTextFieldState extends State<_AnimatedTextField>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              width: _isFocused ? 2.5 : 2,
              color: _isFocused ? widget.focusColor : widget.baseColor,
            ),
            color: const Color(0xFF1a2332).withOpacity(0.5),
            boxShadow: _isFocused
                ? [
                    BoxShadow(
                      color: widget.focusColor.withOpacity(0.3),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Focus(
            onFocusChange: (hasFocus) {
              setState(() {
                _isFocused = hasFocus;
              });
            },
            child: TextField(
              controller: widget.controller,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 16,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Animated Social Button
class _AnimatedSocialButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final int delay;

  const _AnimatedSocialButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.delay,
  });

  @override
  State<_AnimatedSocialButton> createState() => _AnimatedSocialButtonState();
}

class _AnimatedSocialButtonState extends State<_AnimatedSocialButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFF2a2f3d),
            borderRadius: BorderRadius.circular(30),
          ),
          child: ElevatedButton(
            onPressed: widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.icon,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    widget.label,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}