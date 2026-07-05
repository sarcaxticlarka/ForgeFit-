import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/workout_provider.dart';
import '../../providers/settings_provider.dart';
import '../../core/app_theme.dart';
import '../widgets/workout_card.dart';
import '../../models/workout_session.dart';
import 'active_workout_screen.dart';
import 'settings_screen.dart';
import 'ai_coach_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildDailyChallengeCard(context),
              const SizedBox(height: 24),
              _buildSectionHeader('Today Stats'),
              const SizedBox(height: 12),
              _buildStatsRow(),
              const SizedBox(height: 24),
              _buildSectionHeader('Recent Activity'),
              const SizedBox(height: 12),
              _buildMapActivityCard(context),
              const SizedBox(height: 24),
              _buildSectionHeader('Workout Routines'),
              const SizedBox(height: 12),
              _buildRoutinesQuickView(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Row(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundImage: NetworkImage('https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=150&q=80'),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => _showEditNameDialog(context, settings),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Welcome 👋', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(settings.userName, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const Spacer(),
        IconButton(
          icon: const Icon(Icons.psychology_outlined, color: AppTheme.primary, size: 26),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AICoachScreen()),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.search, color: AppTheme.textPrimary, size: 24),
          onPressed: () {},
        ),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppTheme.border),
          ),
          child: IconButton(
            icon: const Icon(Icons.notifications_none_outlined, color: AppTheme.textPrimary, size: 22),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyChallengeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, Color(0xFFC000FF)], // Ember Orange to Royal Purple
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.flash_on, color: AppTheme.accent, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'Daily Challenge',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Sprint for 30 seconds. Repeat this interval 5 times.',
            style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Avatar group overlapping
              SizedBox(
                width: 90,
                height: 30,
                child: Stack(
                  children: List.generate(4, (index) {
                    final urls = [
                      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=50&q=80',
                      'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?auto=format&fit=crop&w=50&q=80',
                      'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&w=50&q=80',
                      'https://images.unsplash.com/photo-1527983359383-4758693f760c?auto=format&fit=crop&w=50&q=80',
                    ];
                    return Positioned(
                      left: index * 18.0,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.primary, width: 2),
                        ),
                        child: CircleAvatar(
                          radius: 12,
                          backgroundImage: NetworkImage(urls[index]),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  await context.read<WorkoutProvider>().startWorkout();
                  if (context.mounted) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ActiveWorkoutScreen()),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'Done',
                        style: TextStyle(color: AppTheme.bgLight, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, color: AppTheme.bgLight, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.2),
        ),
        const Text(
          'See All >',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return SizedBox(
      height: 140,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _statCard(
            title: 'Daily Steps',
            value: '900',
            unit: 'Steps',
            icon: Icons.directions_walk,
            iconColor: AppTheme.accentOrange,
            chartWidget: SizedBox(
              height: 40,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 1),
                        FlSpot(1, 1.8),
                        FlSpot(2, 1.3),
                        FlSpot(3, 2.5),
                        FlSpot(4, 1.7),
                        FlSpot(5, 2.8),
                      ],
                      isCurved: true,
                      color: AppTheme.accent,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          _statCard(
            title: 'Calories',
            value: '150',
            unit: 'kcal',
            icon: Icons.local_fire_department,
            iconColor: AppTheme.accentOrange,
            chartWidget: SizedBox(
              height: 40,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: AppTheme.accentBlue, width: 6, borderRadius: BorderRadius.circular(2))]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 14, color: AppTheme.accentBlue, width: 6, borderRadius: BorderRadius.circular(2))]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 10, color: AppTheme.accentBlue, width: 6, borderRadius: BorderRadius.circular(2))]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 18, color: AppTheme.accentBlue, width: 6, borderRadius: BorderRadius.circular(2))]),
                    BarChartGroupData(x: 4, barRods: [BarChartRodData(toY: 13, color: AppTheme.accentBlue, width: 6, borderRadius: BorderRadius.circular(2))]),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          _statCard(
            title: 'Heart Rate',
            value: '80',
            unit: 'bpm',
            icon: Icons.favorite,
            iconColor: AppTheme.accentRed,
            chartWidget: SizedBox(
              height: 40,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 1.5),
                        FlSpot(1, 1.2),
                        FlSpot(2, 1.8),
                        FlSpot(3, 1.1),
                        FlSpot(4, 1.6),
                      ],
                      isCurved: true,
                      color: AppTheme.accentRed,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                    )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color iconColor,
    required Widget chartWidget,
  }) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 16),
              const SizedBox(width: 6),
              Text(title, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          chartWidget,
          const Spacer(),
          Row(
            textBaseline: TextBaseline.alphabetic,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            children: [
              Text(
                value,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapActivityCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          // Mock Map Preview with Custom Painter
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
            child: Container(
              height: 150,
              width: double.infinity,
              color: const Color(0xFF0F111A), // Dark map base
              child: Stack(
                children: [
                  // Vector paths representing roads
                  CustomPaint(
                    size: const Size(double.infinity, 150),
                    painter: MapRoadsPainter(),
                  ),
                  // User pins floating
                  const Positioned(
                    top: 40,
                    left: 100,
                    child: MapUserPin(url: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=40&q=80'),
                  ),
                  const Positioned(
                    bottom: 30,
                    right: 80,
                    child: MapUserPin(url: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=40&q=80'),
                  ),
                  const Positioned(
                    top: 80,
                    right: 140,
                    child: MapUserPin(url: 'https://images.unsplash.com/photo-1527983359383-4758693f760c?auto=format&fit=crop&w=40&q=80'),
                  ),
                ],
              ),
            ),
          ),
          // Jogging Info details
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.directions_run, color: AppTheme.primary, size: 20),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jogging at Park', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    SizedBox(height: 2),
                    Text('3 Apr • 07:00 am', style: TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
                  ],
                ),
                const Spacer(),
                // Avatar list
                Row(
                  children: List.generate(2, (index) {
                    final urls = [
                      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=40&q=80',
                      'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=40&q=80',
                    ];
                    return Container(
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.surface, width: 1.5),
                      ),
                      child: CircleAvatar(
                        radius: 10,
                        backgroundImage: NetworkImage(urls[index]),
                      ),
                    );
                  }),
                ),
                const SizedBox(width: 4),
                const Text('+2', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRoutinesQuickView(BuildContext context, ) {
    return Consumer<WorkoutProvider>(
      builder: (context, provider, child) {
        if (provider.routines.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: const Center(
              child: Text('No routines configured yet.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            ),
          );
        }

        return Column(
          children: provider.routines.take(2).map((routine) {
            return WorkoutCard(
              session: WorkoutSession(
                routineId: routine.id,
                routineName: routine.name,
                startTime: DateTime.now(),
                sets: [],
              ),
              onTap: () async {
                await provider.startWorkout(routine: routine);
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const ActiveWorkoutScreen()),
                  );
                }
              },
            );
          }).toList(),
        );
      },
    );
  }

  void _showEditNameDialog(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(text: settings.userName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Name', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: InputDecoration(
            hintText: 'Enter your name',
            filled: true,
            fillColor: AppTheme.bgLight,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.border)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                settings.updateUserName(controller.text.trim());
              }
              Navigator.pop(context);
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }
}

// Custom Painter to draw stylized vector roads (Dark Mode)
class MapRoadsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1E2230) // Dark Slate Roads
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path1 = Path();
    path1.moveTo(0, 40);
    path1.quadraticBezierTo(size.width * 0.4, 20, size.width * 0.6, 90);
    path1.quadraticBezierTo(size.width * 0.8, 140, size.width, 100);
    canvas.drawPath(path1, paint);

    final path2 = Path();
    path2.moveTo(size.width * 0.3, 0);
    path2.lineTo(size.width * 0.5, size.height);
    canvas.drawPath(path2, paint);

    final trackPaint = Paint()
      ..color = AppTheme.primary.withOpacity(0.3) // Glowing Ember Track
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path3 = Path();
    path3.moveTo(30, 150);
    path3.quadraticBezierTo(120, 60, size.width * 0.5, 80);
    path3.quadraticBezierTo(size.width * 0.75, 90, size.width - 20, 20);
    canvas.drawPath(path3, trackPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Widget to render user avatars as pins on the map mockup
class MapUserPin extends StatelessWidget {
  final String url;
  const MapUserPin({super.key, required this.url});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppTheme.surface, // Carbon frame
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 6,
            spreadRadius: 1,
          )
        ],
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppTheme.primary,
          shape: BoxShape.circle,
        ),
        child: CircleAvatar(
          radius: 12,
          backgroundImage: NetworkImage(url),
        ),
      ),
    );
  }
}
