import 'package:flutter/foundation.dart';
import 'database_service.dart';
import 'postgres_database_service.dart';
import 'web_database_service.dart';
import '../models/routine.dart';
import '../models/workout_session.dart';
import '../models/set_log.dart';
import '../models/body_measurement.dart';

export 'database_service.dart';

class DatabaseHelper implements DatabaseService {
  static final DatabaseHelper instance = DatabaseHelper._();
  
  final DatabaseService _service;
  
  DatabaseHelper._() : _service = kIsWeb ? WebDatabaseService() : PostgresDatabaseService();

  @override
  Future<void> init() => _service.init();

  @override
  Future<int> insertMeasurement(BodyMeasurement measurement) => _service.insertMeasurement(measurement);

  @override
  Future<List<BodyMeasurement>> getMeasurements() => _service.getMeasurements();

  @override
  Future<int> insertRoutine(Routine routine) => _service.insertRoutine(routine);

  @override
  Future<List<Routine>> getAllRoutines() => _service.getAllRoutines();

  @override
  Future<int> startSession({int? routineId, String? routineName}) => _service.startSession(
        routineId: routineId,
        routineName: routineName,
      );

  @override
  Future<void> endSession(int sessionId) => _service.endSession(sessionId);

  @override
  Future<void> deleteSession(int sessionId) => _service.deleteSession(sessionId);

  @override
  Future<List<WorkoutSession>> getAllSessions() => _service.getAllSessions();

  @override
  Future<int> insertSet(SetLog setLog) => _service.insertSet(setLog);

  @override
  Future<List<SetLog>> getSetsForSession(int sessionId) => _service.getSetsForSession(sessionId);

  @override
  Future<SetLog?> getLastPerformance(String exerciseId) => _service.getLastPerformance(exerciseId);

  @override
  Future<double> getMaxWeightForExercise(String exerciseId) => _service.getMaxWeightForExercise(exerciseId);

  @override
  Future<List<Map<String, dynamic>>> getWeightHistory(String exerciseId) => _service.getWeightHistory(exerciseId);

  @override
  Future<void> insertUserExercise(Map<String, dynamic> exercise) => _service.insertUserExercise(exercise);

  @override
  Future<List<Map<String, dynamic>>> getAllUserExercises() => _service.getAllUserExercises();

  @override
  Future<void> clearAllData() => _service.clearAllData();

  @override
  Future<void> close() => _service.close();
}
