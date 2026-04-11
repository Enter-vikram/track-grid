import 'package:flutter/material.dart';

import 'models/day_summary.dart';
import 'widgets/summary_card.dart';
import 'widgets/year_grid.dart';

import 'services/app_state_service.dart';
import 'services/fitness_service.dart';
import 'services/screen_time_service.dart';
import 'services/spotify_sync_service.dart';
import 'services/permission_service.dart';
import 'pages/onboarding_page.dart';

import 'core/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final seen = await AppStateService.hasSeenOnboarding();
  runApp(TrackGridApp(seen: seen));
}

class TrackGridApp extends StatelessWidget {
  final bool seen;

  const TrackGridApp({super.key, required this.seen});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: AppColors.appBackground,
        cardColor: AppColors.primaryCard,
        dividerColor: AppColors.divider,
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: AppColors.primaryText),
          bodyMedium: TextStyle(color: AppColors.primaryText),
          titleLarge: TextStyle(color: AppColors.primaryText),
        ),
        colorScheme: const ColorScheme.dark(
          surface: AppColors.primaryCard,
          onSurface: AppColors.primaryText,
          primary: AppColors.buttonText,
        ),
      ),
      home: seen
          ? const DashboardPage()
          : OnboardingPage(
              onDone: () async {
                await AppStateService.markOnboardingSeen();
                runApp(const TrackGridApp(seen: true));
              },
            ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int mode = 0; // 0 = fitness, 1 = screen, 2 = combined
  List<DaySummary>? days;
  bool hasPermission = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Check permissions first
      final fitnessPermission = await PermissionService.hasFitnessPermission();
      final usagePermission = await PermissionService.hasUsagePermission();
      
      setState(() {
        hasPermission = usagePermission;
      });

      // Always create today's entry even with no data
      final today = DateTime.now();
      final todayEntry = DaySummary(
        date: DateTime(today.year, today.month, today.day),
      );

      List<DaySummary> allDays = [todayEntry];

      // Load fitness data if permission granted
      if (fitnessPermission) {
        try {
          final fitnessDays = await FitnessService.loadFitnessDays();
          if (fitnessDays.isNotEmpty) {
            allDays = fitnessDays;
          }
        } catch (e) {
          // Keep default today entry
        }
      }

      // Load screen time data if permission granted
      if (usagePermission) {
        try {
          allDays = await ScreenTimeService.loadScreenTimeDays(allDays);
        } catch (e) {
          // Keep existing data
        }
      }

      // Load app usage data
      // Removed app_usage dependency due to build issues

      setState(() {
        days = allDays;
      });
    } catch (e) {
      // Fallback to minimal today entry
      final today = DateTime.now();
      setState(() {
        days = [DaySummary(date: DateTime(today.year, today.month, today.day))];
        hasPermission = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (days == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final today = days!.isNotEmpty ? days!.last : null;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;
    final isTablet = screenWidth > 600 && screenWidth <= 1200;
    final isMobile = screenWidth <= 600;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : isTablet ? 20 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isDesktop ? 800 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Image.asset(
                      'assets/icon.png',
                      width: 32,
                      height: 32,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    "Today",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                ],
              ),
              SizedBox(height: isMobile ? 12 : 14),

              /// SUMMARY
              if (today != null)
                SummaryCard(today: today),

              const SizedBox(height: 14),

              /// SCREEN TIME ACCESS
              if (!hasPermission)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.primaryCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Screen Time Access",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Enable Usage Access to track app usage accurately.",
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () async {
                          final granted = await PermissionService.requestUsagePermission();
                          if (granted) {
                            await _loadData();
                          }
                        },
                        child: const Text(
                          "Enable Usage Access",
                          style: TextStyle(
                            color: AppColors.buttonText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 14),

              /// SPOTIFY
              StreamBuilder<SpotifyState?>(
                stream: SpotifySyncService.stream,
                builder: (context, snapshot) {
                  final spotifyState = snapshot.data;
                  
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.primaryCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Spotify",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (spotifyState == null) ...[
                          TextButton(
                            onPressed: () async {
                              await SpotifySyncService.connect();
                            },
                            child: const Text(
                              "Connect Spotify",
                              style: TextStyle(
                                color: AppColors.buttonText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ] else if (!spotifyState.isPlaying) ...[
                          Row(
                            children: [
                              Icon(
                                Icons.music_note,
                                color: AppColors.mutedText,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Nothing playing",
                                style: TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ] else ...[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                spotifyState.title,
                                style: const TextStyle(
                                  color: AppColors.primaryText,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                spotifyState.artist,
                                style: const TextStyle(
                                  color: AppColors.mutedText,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      SpotifySyncService.togglePlayback();
                                    },
                                    icon: Icon(
                                      spotifyState.isPlaying 
                                          ? Icons.pause 
                                          : Icons.play_arrow,
                                      color: AppColors.spotifyIcon,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              /// GRID HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Year Overview",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryText,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.divider),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTab("Fitness", mode == 0,
                            () => setState(() => mode = 0)),
                        _buildTab("Screen", mode == 1,
                            () => setState(() => mode = 1)),
                        _buildTab("Combined", mode == 2,
                            () => setState(() => mode = 2)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// YEAR GRID
              YearGrid(days: days!, mode: mode),

              const SizedBox(height: 28),

              /// APP USAGE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.primaryCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.divider),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "App Usage",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "App usage tracking temporarily disabled",
                      style: TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color:
              active ? AppColors.activeTabBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color:
                active ? AppColors.primaryText : AppColors.secondaryText,
            fontSize: 13,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.primaryCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: AppColors.mutedText),
        ),
      ),
    );
  }
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    final squareSize = size.width / 3;
    final radius = squareSize * 0.15;
    
    // Draw grid squares
    for (int row = 0; row < 3; row++) {
      for (int col = 0; col < 3; col++) {
        final x = col * squareSize;
        final y = row * squareSize;
        
        // Center square is orange, others are dark
        paint.color = (row == 1 && col == 1) ? const Color(0xFFFF6B35) : const Color(0xFF3A3F4A);
        
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, squareSize * 0.9, squareSize * 0.9),
            Radius.circular(radius),
          ),
          paint,
        );
      }
    }
    
    // Draw white accent lines
    paint.color = Colors.white;
    paint.strokeWidth = 1.5;
    paint.strokeCap = StrokeCap.round;
    
    // Top right diagonal
    canvas.drawLine(
      Offset(squareSize * 2.2, squareSize * 0.2),
      Offset(squareSize * 2.7, squareSize * 0.7),
      paint,
    );
    
    // Bottom left diagonal
    canvas.drawLine(
      Offset(squareSize * 0.2, squareSize * 2.7),
      Offset(squareSize * 0.7, squareSize * 2.2),
      paint,
    );
    
    // Center circle and line
    paint.style = PaintingStyle.stroke;
    canvas.drawCircle(
      Offset(squareSize * 1.5, squareSize * 1.5),
      squareSize * 0.25,
      paint,
    );
    
    paint.style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(squareSize * 1.25, squareSize * 1.25),
      Offset(squareSize * 1.75, squareSize * 1.75),
      paint,
    );
  }
  
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
