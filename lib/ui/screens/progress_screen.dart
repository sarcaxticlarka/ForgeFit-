import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/workout_provider.dart';
import '../../providers/exercise_provider.dart';
import '../../providers/measurement_provider.dart';
import '../../core/app_theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final DateTime _today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgLight,
        title: const Text('My Activity'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today_outlined, color: AppTheme.textPrimary),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer3<WorkoutProvider, ExerciseProvider, MeasurementProvider>(
        builder: (context, workoutProvider, exerciseProvider, measurementProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _buildTimelineStrip(),
                const SizedBox(height: 24),
                _buildProgressHeader(),
                const SizedBox(height: 16),
                _buildHalfGaugeProgress(),
                const SizedBox(height: 20),
                _buildProgressStatusPill(),
                const SizedBox(height: 28),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Today Stats',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18, letterSpacing: -0.2),
                  ),
                ),
                const SizedBox(height: 14),
                _buildStatsGrid(),
                const SizedBox(height: 28),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Body Transformation',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18, letterSpacing: -0.2),
                  ),
                ),
                const SizedBox(height: 12),
                _buildBodyTransformationList(measurementProvider),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineStrip() {
    final List<DateTime> dates = List.generate(7, (i) {
      return _today.add(Duration(days: i - 3));
    });

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: dates.map((date) {
          final isToday = date.day == _today.day && date.month == _today.month && date.year == _today.year;
          return Column(
            children: [
              Text(
                DateFormat('E').format(date).substring(0, 1),
                style: TextStyle(color: isToday ? AppTheme.primary : AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isToday ? AppTheme.primary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    DateFormat('d').format(date),
                    style: TextStyle(
                      color: isToday ? Colors.white : AppTheme.textPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgressHeader() {
    return const Column(
      children: [
        Text(
          'Great Work!',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4),
        Text(
          'Your Daily Challenge\nAlmost Done 🔥',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 20, fontWeight: FontWeight.bold, height: 1.2),
        ),
      ],
    );
  }

  Widget _buildHalfGaugeProgress() {
    return SizedBox(
      width: 200,
      height: 110,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          CustomPaint(
            size: const Size(200, 100),
            painter: HalfCircleProgressPainter(
              progress: 0.65,
              progressColor: AppTheme.primary,
              backgroundColor: AppTheme.border,
            ),
          ),
          const Positioned(
            bottom: 4,
            child: Column(
              children: [
                Text(
                  '65%',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: -1),
                ),
                Text(
                  'Progress',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressStatusPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.accent,
        borderRadius: BorderRadius.circular(100),
      ),
      child: const Text(
        '35% more to finish it',
        style: TextStyle(
          color: AppTheme.bgLight,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _gridStatCard(
          title: 'Daily Steps',
          value: '900',
          unit: 'Steps',
          icon: Icons.directions_walk,
          iconColor: AppTheme.accentPurple,
          cardColor: AppTheme.pastelPurple,
        ),
        _gridStatCard(
          title: 'Calories',
          value: '150',
          unit: 'kcal',
          icon: Icons.local_fire_department,
          iconColor: AppTheme.accentOrange,
          cardColor: AppTheme.pastelOrange,
        ),
        _gridStatCard(
          title: 'Heart Rate',
          value: '80',
          unit: 'bpm',
          icon: Icons.favorite,
          iconColor: AppTheme.accentRed,
          cardColor: const Color(0xFF2C1515),
        ),
        _gridStatCard(
          title: 'Water Intake',
          value: '1.8',
          unit: 'Liters',
          icon: Icons.local_drink,
          iconColor: AppTheme.accentBlue,
          cardColor: AppTheme.pastelBlue,
        ),
      ],
    );
  }

  Widget _gridStatCard({
    required String title,
    required String value,
    required String unit,
    required IconData icon,
    required Color iconColor,
    required Color cardColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
              ),
              Icon(icon, color: iconColor, size: 18),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5),
          ),
          Text(
            unit,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyTransformationList(MeasurementProvider provider) {
    if (provider.measurements.isEmpty) {
      return Container(
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.border),
        ),
        child: const Center(
          child: Text('No measurements logged yet.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: provider.measurements.length.clamp(0, 3),
        separatorBuilder: (context, index) => const Divider(color: AppTheme.border, height: 1),
        itemBuilder: (context, index) {
          final m = provider.measurements[index];
          return ListTile(
            title: Text(
              DateFormat('MMM d, y').format(m.date),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Weight: ${m.weight} kg',
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${m.bodyFat.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const Text('BODY FAT', style: TextStyle(fontSize: 8, color: AppTheme.textSecondary, letterSpacing: 0.5)),
              ],
            ),
          );
        },
      ),
    );
  }
}

// Semicircular progress gauge painter arching upwards
class HalfCircleProgressPainter extends CustomPainter {
  final double progress;
  final Color progressColor;
  final Color backgroundColor;

  HalfCircleProgressPainter({
    required this.progress,
    required this.progressColor,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - 10;

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Draw background arc (pi to 2pi)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.1415926535,
      3.1415926535,
      false,
      backgroundPaint,
    );

    // Draw progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.1415926535,
      3.1415926535 * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
