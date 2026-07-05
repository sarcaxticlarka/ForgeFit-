import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';
import '../models/routine.dart';
import '../models/workout_session.dart';
import '../models/set_log.dart';
import '../models/body_measurement.dart';

class WebDatabaseService implements DatabaseService {
  late SharedPreferences _prefs;
  
  List<BodyMeasurement> _measurements = [];
  List<Routine> _routines = [];
  List<WorkoutSession> _sessions = [];
  List<SetLog> _sets = [];
  List<Map<String, dynamic>> _userExercises = [];

  int _nextId = 1;

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Load measurements
    final measurementsStr = _prefs.getString('web_measurements');
    if (measurementsStr != null) {
      final List<dynamic> decoded = json.decode(measurementsStr);
      _measurements = decoded.map((item) => BodyMeasurement.fromMap(Map<String, dynamic>.from(item))).toList();
    }

    // Load routines
    final routinesStr = _prefs.getString('web_routines');
    if (routinesStr != null) {
      final List<dynamic> decoded = json.decode(routinesStr);
      _routines = decoded.map((item) {
        final map = Map<String, dynamic>.from(item);
        final List<String> exerciseIds = List<String>.from(map['exerciseIds'] ?? []);
        return Routine.fromMap(map, exerciseIds);
      }).toList();
    }

    // Load sets
    final setsStr = _prefs.getString('web_sets');
    if (setsStr != null) {
      final List<dynamic> decoded = json.decode(setsStr);
      _sets = decoded.map((item) => SetLog.fromMap(Map<String, dynamic>.from(item))).toList();
    }

    // Load sessions
    final sessionsStr = _prefs.getString('web_sessions');
    if (sessionsStr != null) {
      final List<dynamic> decoded = json.decode(sessionsStr);
      _sessions = decoded.map((item) {
        final map = Map<String, dynamic>.from(item);
        final sessionId = map['id'] as int;
        final sessionSets = _sets.where((s) => s.sessionId == sessionId).toList();
        return WorkoutSession.fromMap(map, sets: sessionSets);
      }).toList();
    }

    // Load user exercises
    final userExercisesStr = _prefs.getString('web_user_exercises');
    if (userExercisesStr != null) {
      final List<dynamic> decoded = json.decode(userExercisesStr);
      _userExercises = decoded.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    // Find next auto-increment ID
    for (var m in _measurements) {
      if (m.id != null && m.id! >= _nextId) _nextId = m.id! + 1;
    }
    for (var r in _routines) {
      if (r.id != null && r.id! >= _nextId) _nextId = r.id! + 1;
    }
    for (var s in _sessions) {
      if (s.id != null && s.id! >= _nextId) _nextId = s.id! + 1;
    }
    for (var st in _sets) {
      if (st.id != null && st.id! >= _nextId) _nextId = st.id! + 1;
    }
  }

  Future<void> _saveMeasurements() async {
    final list = _measurements.map((m) => m.toMap()).toList();
    await _prefs.setString('web_measurements', json.encode(list));
  }

  Future<void> _saveRoutines() async {
    final list = _routines.map((r) {
      final map = r.toMap();
      map['exerciseIds'] = r.exerciseIds; // Include in JSON explicitly
      return map;
    }).toList();
    await _prefs.setString('web_routines', json.encode(list));
  }

  Future<void> _saveSessions() async {
    final list = _sessions.map((s) => s.toMap()).toList();
    await _prefs.setString('web_sessions', json.encode(list));
  }

  Future<void> _saveSets() async {
    final list = _sets.map((s) => s.toMap()).toList();
    await _prefs.setString('web_sets', json.encode(list));
  }

  Future<void> _saveUserExercises() async {
    await _prefs.setString('web_user_exercises', json.encode(_userExercises));
  }

  @override
  Future<int> insertMeasurement(BodyMeasurement measurement) async {
    final newId = _nextId++;
    final newMeasurement = BodyMeasurement(
      id: newId,
      weight: measurement.weight,
      neck: measurement.neck,
      waist: measurement.waist,
      hip: measurement.hip,
      height: measurement.height,
      bodyFat: measurement.bodyFat,
      date: measurement.date,
      isManualBodyFat: measurement.isManualBodyFat,
    );
    _measurements.insert(0, newMeasurement);
    await _saveMeasurements();
    return newId;
  }

  @override
  Future<List<BodyMeasurement>> getMeasurements() async {
    return List.from(_measurements);
  }

  @override
  Future<int> insertRoutine(Routine routine) async {
    final newId = _nextId++;
    final newRoutine = Routine(
      id: newId,
      name: routine.name,
      exerciseIds: routine.exerciseIds,
      scheduledDays: routine.scheduledDays,
      createdAt: routine.createdAt,
    );
    _routines.insert(0, newRoutine);
    await _saveRoutines();
    return newId;
  }

  @override
  Future<List<Routine>> getAllRoutines() async {
    return List.from(_routines);
  }

  @override
  Future<int> startSession({int? routineId, String? routineName}) async {
    final newId = _nextId++;
    final newSession = WorkoutSession(
      id: newId,
      routineId: routineId,
      routineName: routineName,
      startTime: DateTime.now(),
      sets: [],
    );
    _sessions.insert(0, newSession);
    await _saveSessions();
    return newId;
  }

  @override
  Future<void> endSession(int sessionId) async {
    final index = _sessions.indexWhere((s) => s.id == sessionId);
    if (index != -1) {
      final s = _sessions[index];
      _sessions[index] = WorkoutSession(
        id: s.id,
        routineId: s.routineId,
        routineName: s.routineName,
        startTime: s.startTime,
        endTime: DateTime.now(),
        sets: s.sets,
      );
      await _saveSessions();
    }
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    _sessions.removeWhere((s) => s.id == sessionId);
    _sets.removeWhere((s) => s.sessionId == sessionId);
    await _saveSessions();
    await _saveSets();
  }

  @override
  Future<List<WorkoutSession>> getAllSessions() async {
    // Refresh sets for sessions
    final List<WorkoutSession> updated = [];
    for (var s in _sessions) {
      final sessionSets = _sets.where((st) => st.sessionId == s.id).toList();
      updated.add(WorkoutSession(
        id: s.id,
        routineId: s.routineId,
        routineName: s.routineName,
        startTime: s.startTime,
        endTime: s.endTime,
        sets: sessionSets,
      ));
    }
    _sessions = updated;
    return List.from(_sessions);
  }

  @override
  Future<int> insertSet(SetLog setLog) async {
    final newId = _nextId++;
    final newSet = SetLog(
      id: newId,
      sessionId: setLog.sessionId,
      exerciseId: setLog.exerciseId,
      weight: setLog.weight,
      reps: setLog.reps,
      timestamp: setLog.timestamp,
      isCompleted: setLog.isCompleted,
    );
    _sets.add(newSet);
    await _saveSets();
    return newId;
  }

  @override
  Future<List<SetLog>> getSetsForSession(int sessionId) async {
    return _sets.where((s) => s.sessionId == sessionId).toList();
  }

  @override
  Future<SetLog?> getLastPerformance(String exerciseId) async {
    final exerciseSets = _sets.where((s) => s.exerciseId == exerciseId && s.isCompleted).toList();
    if (exerciseSets.isEmpty) return null;
    exerciseSets.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return exerciseSets.first;
  }

  @override
  Future<double> getMaxWeightForExercise(String exerciseId) async {
    final completedSets = _sets.where((s) => s.exerciseId == exerciseId && s.isCompleted).toList();
    if (completedSets.isEmpty) return 0.0;
    double max = 0.0;
    for (var s in completedSets) {
      if (s.weight > max) max = s.weight;
    }
    return max;
  }

  @override
  Future<List<Map<String, dynamic>>> getWeightHistory(String exerciseId) async {
    final completedSets = _sets.where((s) => s.exerciseId == exerciseId && s.isCompleted).toList();
    completedSets.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return completedSets.map((s) => {
      'weight': s.weight,
      'reps': s.reps,
      'timestamp': s.timestamp.toIso8601String(),
    }).toList();
  }

  @override
  Future<void> insertUserExercise(Map<String, dynamic> exercise) async {
    final id = exercise['id'];
    _userExercises.removeWhere((item) => item['id'] == id);
    _userExercises.add(exercise);
    await _saveUserExercises();
  }

  @override
  Future<List<Map<String, dynamic>>> getAllUserExercises() async {
    return List.from(_userExercises);
  }

  @override
  Future<void> clearAllData() async {
    _measurements.clear();
    _routines.clear();
    _sessions.clear();
    _sets.clear();
    _userExercises.clear();
    await _prefs.remove('web_measurements');
    await _prefs.remove('web_routines');
    await _prefs.remove('web_sessions');
    await _prefs.remove('web_sets');
    await _prefs.remove('web_user_exercises');
  }

  @override
  Future<void> close() async {}
}
