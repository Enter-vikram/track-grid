import 'dart:math';
import 'package:flutter/material.dart';

import 'models/day_summary.dart';
import 'data/fake_day_data.dart';

import 'widgets/summary_card.dart';
import 'widgets/year_grid.dart';
import 'widgets/app_row.dart';

import 'permissions/usage_access_permission.dart';
import 'services/app_state_service.dart';
import 'services/spotify_sync_service.dart';
import 'pages/onboarding_page.dart';

import 'core/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final seen = await AppStateService.hasSeenOnboarding();
  SpotifySyncService.startMockSync();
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
    // Simulate permission check
    final granted = await UsageAccessPermission.isGranted();
    setState(() {
      hasPermission = granted;
      if (granted) {
        days = generateFakeYearData();
      } else {
        days = []; // Empty state
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (days == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final today = days!.isNotEmpty ? days!.last : null;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Today",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 16),

              /// SUMMARY
              if (today != null)
                SummaryCard(today: today)
              else
                _buildEmptyState("No data available for today."),

              const SizedBox(height: 16),

              /// 🔐 USAGE ACCESS PERMISSION CTA
              if (!hasPermission)
                Card(
                  color: AppColors.primaryCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.divider),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Screen Time Access",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Enable Usage Access to track app usage accurately.",
                          style: TextStyle(color: AppColors.secondaryText),
                        ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () async {
                            await UsageAccessPermission.openSettings();
                            _loadData();
                          },
                          child: const Text(
                            "Enable Usage Access",
                            style: TextStyle(color: AppColors.buttonText),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 20),

              /// SPOTIFY INTEGRATION
              StreamBuilder<SpotifyState>(
                stream: SpotifySyncService.stream,
                builder: (context, snapshot) {
                  final state = snapshot.data;
                  return Card(
                    color: AppColors.primaryCard,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: AppColors.divider),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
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
                          Row(
                            children: [
                              Icon(
                                Icons.music_note,
                                color: state != null
                                    ? AppColors.spotifyIcon
                                    : AppColors.mutedText,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state != null
                                      ? "🎵 Playing: ${state.title} by ${state.artist}"
                                      : "🎵 Waiting for sync...",
                                  style: TextStyle(
                                    color: state != null
                                        ? AppColors.primaryText
                                        : AppColors.mutedText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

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
                    ),
                    child: Row(
                      children: [
                        _buildTab("Fitness", mode == 0, () => setState(() => mode = 0)),
                        _buildTab("Screen", mode == 1, () => setState(() => mode = 1)),
                        _buildTab("Combined", mode == 2, () => setState(() => mode = 2)),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              /// YEAR GRID
              YearGrid(days: days!, mode: mode),

              const SizedBox(height: 20),

              /// APP USAGE (REPORTS & LIMITS)
              Card(
                color: AppColors.primaryCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: AppColors.divider),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "App Usage Reports",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryText,
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text(
                              "Set Limits",
                              style: TextStyle(color: AppColors.buttonText),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (hasPermission) ...[
                        const AppRow("Instagram", "1h 32m"),
                        const AppRow("YouTube", "1h 10m"),
                        const AppRow("Chrome", "48m"),
                        const AppRow("WhatsApp", "32m"),
                      ] else
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              "No usage data. Enable permissions above.",
                              style: TextStyle(color: AppColors.mutedText),
                            ),
                          ),
                        ),
                      const Divider(height: 32, color: AppColors.divider),
                      const Text(
                        "Downtime: Scheduled (10 PM - 7 AM)",
                        style: TextStyle(color: AppColors.mutedText, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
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
          color: active ? AppColors.activeTabBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppColors.primaryText : AppColors.secondaryText,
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

