import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/workout_provider.dart';
import '../../providers/exercise_provider.dart';
import '../../core/app_theme.dart';
import '../../models/set_log.dart';
import '../../models/workout_session.dart';
import '../widgets/rest_timer_overlay.dart';

class ActiveWorkoutScreen extends StatefulWidget {
  const ActiveWorkoutScreen({super.key});

  @override
  State<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends State<ActiveWorkoutScreen> {
  late Stopwatch _stopwatch;
  late Timer _timer;
  String _timeString = '00:00:00';
  bool _isRunning = true;
  
  final Map<String, List<SetController>> _exerciseSets = {};
  final Map<String, SetLog?> _lastPerformances = {};
  
  int _currentExerciseIndex = 0;
  List<String> _activeExerciseIds = [];

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _isRunning) {
        setState(() {
          _timeString = _formatDuration(_stopwatch.elapsed);
        });
      }
    });

    final workoutProvider = context.read<WorkoutProvider>();
    final session = workoutProvider.activeSession;
    
    if (session?.routineId != null) {
      final routine = workoutProvider.routines.firstWhere((r) => r.id == session!.routineId);
      _activeExerciseIds = List.from(routine.exerciseIds);
    }

    _initializeSets();
  }

  Future<void> _initializeSets() async {
    final workoutProvider = context.read<WorkoutProvider>();
    for (var id in _activeExerciseIds) {
      final lastPerf = await workoutProvider.getLastPerformance(id);
      setState(() {
        _lastPerformances[id] = lastPerf;
        _exerciseSets[id] = List.generate(3, (index) => SetController(
          weight: lastPerf?.weight.toString() ?? '',
          reps: lastPerf?.reps.toString() ?? '',
        ));
      });
    }
  }

  String _formatDuration(Duration duration) {
    return [
      duration.inHours,
      duration.inMinutes.remainder(60),
      duration.inSeconds.remainder(60)
    ].map((seg) => seg.toString().padLeft(2, '0')).join(':');
  }

  @override
  void dispose() {
    _timer.cancel();
    for (var sets in _exerciseSets.values) {
      for (var ctrl in sets) {
        ctrl.dispose();
      }
    }
    super.dispose();
  }

  void _addSet(String exerciseId) {
    HapticFeedback.lightImpact();
    setState(() {
      final lastSet = _exerciseSets[exerciseId]!.last;
      _exerciseSets[exerciseId]!.add(
        SetController(weight: lastSet.weightController.text, reps: lastSet.repsController.text),
      );
    });
  }

  void _completeSet(String exerciseId, int setIndex) async {
    final controller = _exerciseSets[exerciseId]![setIndex];
    if (controller.isCompleted) return;

    if (controller.weightController.text.isEmpty || controller.repsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter weight and reps')),
      );
      return;
    }

    HapticFeedback.lightImpact();
    
    final workoutProvider = context.read<WorkoutProvider>();
    final session = workoutProvider.activeSession!;
    
    final setLog = SetLog(
      sessionId: session.id!,
      exerciseId: exerciseId,
      weight: double.parse(controller.weightController.text),
      reps: int.parse(controller.repsController.text),
      timestamp: DateTime.now(),
      isCompleted: true,
    );

    await workoutProvider.logSet(setLog);

    setState(() {
      controller.isCompleted = true;
    });

    _showRestTimer();
  }

  void _showRestTimer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RestTimerOverlay(
        initialSeconds: 90,
        onFinished: () {
          Navigator.pop(context);
          HapticFeedback.mediumImpact();
        },
      ),
    );
  }

  Future<void> _finishWorkout() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('FINISH WORKOUT?'),
        content: const Text('Are you sure you want to end this session?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('FINISH')),
        ],
      ),
    );

    if (result == true) {
      final session = await context.read<WorkoutProvider>().finishWorkout();
      if (mounted && session != null) {
        _showSummary(session);
      }
    }
  }

  void _showSummary(WorkoutSession session) {
    final best1RM = session.sets.isEmpty 
        ? 0.0 
        : session.sets.map((s) => s.estimated1RM).reduce((a, b) => a > b ? a : b);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Center(child: Text('WORKOUT SUMMARY', style: Theme.of(context).textTheme.titleLarge)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, size: 64, color: AppTheme.primary),
            const SizedBox(height: 20),
            _summaryRow('TOTAL VOLUME', '${session.totalVolume.toStringAsFixed(0)} kg'),
            _summaryRow('BEST 1RM', '${best1RM.toStringAsFixed(1)} kg'),
            _summaryRow('TOTAL SETS', '${session.sets.length}'),
            _summaryRow('DURATION', _timeString),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Exit workout screen
              },
              child: const Text('BACK TO DASHBOARD'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          Text(value, style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
    );
  }

  void _openExercisePicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgLight,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('ADD EXERCISE', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            ),
            Expanded(
              child: Consumer<ExerciseProvider>(
                builder: (context, provider, child) => Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: TextField(
                        onChanged: (val) => provider.updateSearch(val),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          prefixIcon: const Icon(Icons.search, size: 16),
                          filled: true,
                          fillColor: AppTheme.surface,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.border)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.border)),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 40,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        children: [
                          ChoiceChip(
                            label: const Text('ALL', style: TextStyle(fontSize: 10)),
                            selected: provider.selectedBodyPart == null,
                            onSelected: (_) => provider.setBodyPart(null),
                            selectedColor: AppTheme.primary,
                            backgroundColor: AppTheme.surface,
                          ),
                          const SizedBox(width: 8),
                          ...provider.bodyParts.map((part) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(part.toUpperCase(), style: const TextStyle(fontSize: 10)),
                              selected: provider.selectedBodyPart == part,
                              onSelected: (_) => provider.setBodyPart(part),
                              selectedColor: AppTheme.primary,
                              backgroundColor: AppTheme.surface,
                            ),
                          )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: provider.exercises.length,
                        itemBuilder: (context, index) {
                          final ex = provider.exercises[index];
                          return ListTile(
                            onTap: () async {
                              final lastPerf = await context.read<WorkoutProvider>().getLastPerformance(ex.id);
                              setState(() {
                                _activeExerciseIds.add(ex.id);
                                _lastPerformances[ex.id] = lastPerf;
                                _exerciseSets[ex.id] = List.generate(3, (index) => SetController(
                                  weight: lastPerf?.weight.toString() ?? '',
                                  reps: lastPerf?.reps.toString() ?? '',
                                ));
                              });
                              Navigator.pop(context);
                            },
                            title: Text(ex.name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: Text(ex.category.toUpperCase(), style: const TextStyle(fontSize: 10)),
                          );
                        },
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
  }

  @override
  Widget build(BuildContext context) {
    if (_activeExerciseIds.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.bgLight,
        appBar: AppBar(title: const Text('ACTIVE SESSION'), backgroundColor: AppTheme.bgLight),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.fitness_center, size: 64, color: AppTheme.textSecondary),
              const SizedBox(height: 24),
              const Text('NO EXERCISES ADDED', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _openExercisePicker,
                icon: const Icon(Icons.add),
                label: const Text('ADD EXERCISE'),
              ),
            ],
          ),
        ),
      );
    }

    final currentExerciseId = _activeExerciseIds[_currentExerciseIndex];

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.bgLight,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.watch<WorkoutProvider>().activeSession?.routineName?.toUpperCase() ?? 'ACTIVE SESSION',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_isRunning ? Icons.pause_circle_outline : Icons.play_circle_outline, color: AppTheme.primary, size: 26),
            onPressed: () {
              setState(() {
                _isRunning = !_isRunning;
                if (_isRunning) {
                  _stopwatch.start();
                } else {
                  _stopwatch.stop();
                }
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSpecsPillsRow(context),
          const SizedBox(height: 16),
          _buildExerciseHorizontalList(context),
          const SizedBox(height: 16),
          Expanded(
            child: _buildSetsTable(currentExerciseId),
          ),
          _buildStartWorkoutSliderButton(),
        ],
      ),
    );
  }

  Widget _buildSpecsPillsRow(BuildContext context) {
    final activeSession = context.watch<WorkoutProvider>().activeSession;
    final totalVol = activeSession?.totalVolume.toStringAsFixed(0) ?? '0';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _specsPill(icon: Icons.local_fire_department, label: 'Using up', value: '$totalVol kcal', color: AppTheme.accentOrange),
          _specsPill(icon: Icons.access_time_filled, label: 'Duration', value: _timeString.substring(3), color: AppTheme.accentPurple),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.border),
            ),
            child: const Icon(Icons.music_note, color: AppTheme.primary, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _specsPill({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold),
          ),
          Text(
            value,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseHorizontalList(BuildContext context) {
    final colors = [AppTheme.pastelPurple, AppTheme.surface, AppTheme.pastelGreen];
    final borderColors = [AppTheme.primary, AppTheme.border, AppTheme.accent];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _activeExerciseIds.length,
        itemBuilder: (context, index) {
          final id = _activeExerciseIds[index];
          final ex = context.read<ExerciseProvider>().getExerciseById(id);
          if (ex == null) return const SizedBox();

          final isSelected = index == _currentExerciseIndex;
          
          // Count completed sets
          final sets = _exerciseSets[id] ?? [];
          final completedSets = sets.where((s) => s.isCompleted).length;
          final totalSets = sets.length;

          final cardColor = isSelected ? colors[index % colors.length] : AppTheme.surface;
          final borderColor = isSelected ? borderColors[index % borderColors.length] : AppTheme.border;

          return GestureDetector(
            onTap: () => setState(() => _currentExerciseIndex = index),
            child: Container(
              width: 170,
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: borderColor, width: 2),
                boxShadow: isSelected ? [
                  BoxShadow(color: borderColor.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4))
                ] : [],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          ex.name.toUpperCase(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.2),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$totalSets sets, 12 reps',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Circle indicator showing completed set counts
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          value: totalSets == 0 ? 0 : completedSets / totalSets,
                          strokeWidth: 4,
                          backgroundColor: AppTheme.border,
                          valueColor: AlwaysStoppedAnimation<Color>(isSelected ? AppTheme.primary : AppTheme.accent),
                        ),
                      ),
                      Text(
                        '$completedSets',
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                      )
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSetsTable(String exerciseId) {
    final sets = _exerciseSets[exerciseId] ?? [];
    final lastPerf = _lastPerformances[exerciseId];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.border),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
            child: Row(
              children: [
                SizedBox(width: 40, child: Text('SET', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold))),
                Expanded(child: Text('PREVIOUS', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                SizedBox(width: 80, child: Text('WEIGHT (KG)', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                SizedBox(width: 70, child: Text('REPS', style: TextStyle(color: AppTheme.textSecondary, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                SizedBox(width: 32),
              ],
            ),
          ),
          const Divider(color: AppTheme.border, height: 16),
          ...sets.asMap().entries.map((entry) {
            final index = entry.key;
            final controller = entry.value;
            final isCompleted = controller.isCompleted;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
              decoration: BoxDecoration(
                color: isCompleted ? AppTheme.accent.withOpacity(0.06) : AppTheme.bgLight.withOpacity(0.4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isCompleted ? AppTheme.accent : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isCompleted ? AppTheme.accent : AppTheme.bgLight,
                      shape: BoxShape.circle,
                      border: Border.all(color: isCompleted ? AppTheme.accent : AppTheme.border),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isCompleted ? AppTheme.bgLight : AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      lastPerf != null ? '${lastPerf.weight} / ${lastPerf.reps}' : '--',
                      style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  _buildInputField(controller.weightController, '0', isCompleted, width: 70),
                  const SizedBox(width: 10),
                  _buildInputField(controller.repsController, '0', isCompleted, width: 60),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      isCompleted ? Icons.check_circle : Icons.check_circle_outline,
                      color: isCompleted ? AppTheme.accent : AppTheme.textSecondary,
                    ),
                    onPressed: () => _completeSet(exerciseId, index),
                    constraints: const BoxConstraints(),
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            );
          }).toList(),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _addSet(exerciseId),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.bgLight,
              foregroundColor: AppTheme.primary,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
            ),
            child: const Text('ADD SET', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(TextEditingController controller, String hint, bool disabled, {required double width}) {
    return Container(
      width: width,
      height: 36,
      decoration: BoxDecoration(
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: disabled ? AppTheme.accent.withOpacity(0.3) : AppTheme.border),
      ),
      child: TextField(
        controller: controller,
        enabled: !disabled,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: disabled ? AppTheme.accent : AppTheme.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppTheme.textSecondary.withOpacity(0.3)),
          contentPadding: EdgeInsets.zero,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildStartWorkoutSliderButton() {
    final isLast = _currentExerciseIndex == _activeExerciseIds.length - 1;

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: GestureDetector(
        onTap: isLast 
            ? _finishWorkout 
            : () => setState(() => _currentExerciseIndex++),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Arrow circle indicator
              Container(
                width: 44,
                height: 44,
                margin: const EdgeInsets.only(left: 6),
                decoration: const BoxDecoration(
                  color: AppTheme.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_forward, color: AppTheme.bgLight, size: 20),
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 50.0),
                    child: Text(
                      isLast ? 'COMPLETE WORKOUT' : 'NEXT EXERCISE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 0.5,
                      ),
                    ),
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

class SetController {
  final TextEditingController weightController;
  final TextEditingController repsController;
  bool isCompleted;

  SetController({String weight = '', String reps = '', this.isCompleted = false})
      : weightController = TextEditingController(text: weight),
        repsController = TextEditingController(text: reps);

  void dispose() {
    weightController.dispose();
    repsController.dispose();
  }
}
