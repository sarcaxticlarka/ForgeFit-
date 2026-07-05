import '../models/routine.dart';
import '../models/workout_session.dart';
import '../models/set_log.dart';
import '../models/body_measurement.dart';

abstract class DatabaseService {
  Future<void> init();
  
  // Body Measurement Methods
  Future<int> insertMeasurement(BodyMeasurement measurement);
  Future<List<BodyMeasurement>> getMeasurements();

  // Routine Methods
  Future<int> insertRoutine(Routine routine);
  Future<List<Routine>> getAllRoutines();

  // Session Methods
  Future<int> startSession({int? routineId, String? routineName});
  Future<void> endSession(int sessionId);
  Future<void> deleteSession(int sessionId);
  Future<List<WorkoutSession>> getAllSessions();

  // Set Methods
  Future<int> insertSet(SetLog setLog);
  Future<List<SetLog>> getSetsForSession(int sessionId);
  Future<SetLog?> getLastPerformance(String exerciseId);
  Future<double> getMaxWeightForExercise(String exerciseId);
  Future<List<Map<String, dynamic>>> getWeightHistory(String exerciseId);

  // User Exercises
  Future<void> insertUserExercise(Map<String, dynamic> exercise);
  Future<List<Map<String, dynamic>>> getAllUserExercises();

  // Utility
  Future<void> clearAllData();
  Future<void> close();
}
