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
        scaffoldBackgroundColor: const Color(0xFF000000),
        cardColor: const Color(0xFF1C1C1E),
        primaryColor: const Color(0xFFFF9500), // Orange
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9500),
          brightness: Brightness.dark,
          surface: const Color(0xFF1C1C1E),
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
  late final List<DaySummary> days;

  @override
  void initState() {
    super.initState();
    days = generateFakeYearData();
  }

  @override
  Widget build(BuildContext context) {
    final today = days.last;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Today",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),

              /// SUMMARY
              SummaryCard(today: today),

              const SizedBox(height: 16),

              /// 🔐 USAGE ACCESS PERMISSION CTA
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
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
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Enable Usage Access to track app usage accurately.",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          UsageAccessPermission.openSettings();
                        },
                        child: const Text("Enable Usage Access"),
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
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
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
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(
                                Icons.music_note,
                                color: state != null ? Colors.green : Colors.grey,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  state != null
                                      ? "🎵 Playing: ${state.title} by ${state.artist}"
                                      : "🎵 Waiting for sync...",
                                  style: TextStyle(
                                    color: state != null ? Colors.white : Colors.grey,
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
                    ),
                  ),
                  ToggleButtons(
                    borderRadius: BorderRadius.circular(8),
                    isSelected: [mode == 0, mode == 1, mode == 2],
                    onPressed: (i) => setState(() => mode = i),
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text("Fitness"),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text("Screen"),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text("Combined"),
                      ),
                    ],
                  )
                ],
              ),

              const SizedBox(height: 12),

              /// YEAR GRID
              YearGrid(days: days, mode: mode),

              const SizedBox(height: 20),

              /// APP USAGE (REPORTS & LIMITS)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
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
                            ),
                          ),
                          TextButton(
                            onPressed: () {},
                            child: const Text("Set Limits", style: TextStyle(color: Color(0xFFFF9500))),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const AppRow("Instagram", "1h 32m"),
                      const AppRow("YouTube", "1h 10m"),
                      const AppRow("Chrome", "48m"),
                      const AppRow("WhatsApp", "32m"),
                      const Divider(height: 32, color: Color(0xFF2C2C2E)),
                      const Text(
                        "Downtime: Scheduled (10 PM - 7 AM)",
                        style: TextStyle(color: Colors.grey, fontSize: 13),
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
}
