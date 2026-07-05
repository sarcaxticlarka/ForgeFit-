import 'package:postgres/postgres.dart';
import 'database_service.dart';
import '../models/routine.dart';
import '../models/workout_session.dart';
import '../models/set_log.dart';
import '../models/body_measurement.dart';

class PostgresDatabaseService implements DatabaseService {
  Connection? _conn;

  Future<Connection> _getConn() async {
    if (_conn == null) {
      _conn = await Connection.open(
        Endpoint(
          host: 'ep-royal-union-atk41zes-pooler.c-9.us-east-1.aws.neon.tech',
          database: 'neondb',
          username: 'neondb_owner',
          password: 'npg_RWEKUiDGy25A',
          port: 5432,
        ),
        settings: const ConnectionSettings(sslMode: SslMode.require),
      );
    }
    return _conn!;
  }

  @override
  Future<void> init() async {
    final conn = await _getConn();
    
    // Create tables if they do not exist
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS routines (
        id SERIAL PRIMARY KEY,
        name TEXT NOT NULL,
        scheduled_days TEXT,
        created_at TIMESTAMPTZ NOT NULL
      )
    ''');

    await conn.execute('''
      CREATE TABLE IF NOT EXISTS user_exercises (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        force TEXT,
        level TEXT,
        mechanic TEXT,
        equipment TEXT,
        primary_muscles TEXT,
        secondary_muscles TEXT,
        instructions TEXT,
        category TEXT,
        images TEXT
      )
    ''');

    await conn.execute('''
      CREATE TABLE IF NOT EXISTS routine_exercises (
        id SERIAL PRIMARY KEY,
        routine_id INTEGER NOT NULL REFERENCES routines (id) ON DELETE CASCADE,
        exercise_id TEXT NOT NULL,
        position INTEGER NOT NULL
      )
    ''');

    await conn.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        id SERIAL PRIMARY KEY,
        routine_id INTEGER REFERENCES routines (id) ON DELETE SET NULL,
        routine_name TEXT,
        start_time TIMESTAMPTZ NOT NULL,
        end_time TIMESTAMPTZ
      )
    ''');

    await conn.execute('''
      CREATE TABLE IF NOT EXISTS sets (
        id SERIAL PRIMARY KEY,
        session_id INTEGER NOT NULL REFERENCES sessions (id) ON DELETE CASCADE,
        exercise_id TEXT NOT NULL,
        weight REAL NOT NULL,
        reps INTEGER NOT NULL,
        timestamp TIMESTAMPTZ NOT NULL,
        is_completed BOOLEAN NOT NULL
      )
    ''');

    await conn.execute('''
      CREATE TABLE IF NOT EXISTS body_measurements (
        id SERIAL PRIMARY KEY,
        weight REAL NOT NULL,
        neck REAL,
        waist REAL,
        hip REAL,
        height REAL,
        body_fat REAL NOT NULL,
        date TIMESTAMPTZ NOT NULL,
        is_manual_body_fat BOOLEAN NOT NULL
      )
    ''');
  }

  // Row Mapping Helpers
  Map<String, dynamic> _mapMeasurement(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'weight': (row['weight'] as num).toDouble(),
      'neck': row['neck'] != null ? (row['neck'] as num).toDouble() : null,
      'waist': row['waist'] != null ? (row['waist'] as num).toDouble() : null,
      'hip': row['hip'] != null ? (row['hip'] as num).toDouble() : null,
      'height': row['height'] != null ? (row['height'] as num).toDouble() : null,
      'bodyFat': (row['body_fat'] as num).toDouble(),
      'date': row['date'] is DateTime ? (row['date'] as DateTime).toIso8601String() : row['date'].toString(),
      'isManualBodyFat': row['is_manual_body_fat'] == true ? 1 : 0,
    };
  }

  Map<String, dynamic> _mapRoutine(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'name': row['name'],
      'scheduledDays': row['scheduled_days'],
      'createdAt': row['created_at'] is DateTime ? (row['created_at'] as DateTime).toIso8601String() : row['created_at'].toString(),
    };
  }

  Map<String, dynamic> _mapSession(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'routineId': row['routine_id'],
      'routineName': row['routine_name'],
      'startTime': row['start_time'] is DateTime ? (row['start_time'] as DateTime).toIso8601String() : row['start_time'].toString(),
      'endTime': row['end_time'] != null 
          ? (row['end_time'] is DateTime ? (row['end_time'] as DateTime).toIso8601String() : row['end_time'].toString()) 
          : null,
    };
  }

  Map<String, dynamic> _mapSet(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'sessionId': row['session_id'],
      'exerciseId': row['exercise_id'],
      'weight': (row['weight'] as num).toDouble(),
      'reps': row['reps'],
      'timestamp': row['timestamp'] is DateTime ? (row['timestamp'] as DateTime).toIso8601String() : row['timestamp'].toString(),
      'isCompleted': row['is_completed'] == true ? 1 : 0,
    };
  }

  @override
  Future<int> insertMeasurement(BodyMeasurement measurement) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named(
        'INSERT INTO body_measurements (weight, neck, waist, hip, height, body_fat, date, is_manual_body_fat) '
        'VALUES (@weight, @neck, @waist, @hip, @height, @bodyFat, @date, @isManualBodyFat) RETURNING id'
      ),
      parameters: {
        'weight': measurement.weight,
        'neck': measurement.neck,
        'waist': measurement.waist,
        'hip': measurement.hip,
        'height': measurement.height,
        'bodyFat': measurement.bodyFat,
        'date': measurement.date,
        'isManualBodyFat': measurement.isManualBodyFat,
      },
    );
    return result[0][0] as int;
  }

  @override
  Future<List<BodyMeasurement>> getMeasurements() async {
    final conn = await _getConn();
    final result = await conn.execute('SELECT * FROM body_measurements ORDER BY date DESC');
    return result.map((row) => BodyMeasurement.fromMap(_mapMeasurement(row.toColumnMap()))).toList();
  }

  @override
  Future<int> insertRoutine(Routine routine) async {
    final conn = await _getConn();
    int? routineId;
    
    await conn.runTx((session) async {
      final res = await session.execute(
        Sql.named(
          'INSERT INTO routines (name, scheduled_days, created_at) '
          'VALUES (@name, @scheduledDays, @createdAt) RETURNING id'
        ),
        parameters: {
          'name': routine.name,
          'scheduledDays': routine.scheduledDays.join(','),
          'createdAt': routine.createdAt,
        },
      );
      routineId = res[0][0] as int;
      
      for (int i = 0; i < routine.exerciseIds.length; i++) {
        await session.execute(
          Sql.named(
            'INSERT INTO routine_exercises (routine_id, exercise_id, position) '
            'VALUES (@routineId, @exerciseId, @position)'
          ),
          parameters: {
            'routineId': routineId,
            'exerciseId': routine.exerciseIds[i],
            'position': i,
          },
        );
      }
    });
    
    return routineId ?? 0;
  }

  @override
  Future<List<Routine>> getAllRoutines() async {
    final conn = await _getConn();
    final result = await conn.execute('SELECT * FROM routines ORDER BY created_at DESC');
    
    List<Routine> routines = [];
    for (var row in result) {
      final mappedRow = _mapRoutine(row.toColumnMap());
      final routineId = mappedRow['id'];
      
      final exercisesResult = await conn.execute(
        Sql.named('SELECT exercise_id FROM routine_exercises WHERE routine_id = @routineId ORDER BY position ASC'),
        parameters: {'routineId': routineId},
      );
      final exerciseIds = exercisesResult.map((e) => e[0] as String).toList();
      routines.add(Routine.fromMap(mappedRow, exerciseIds));
    }
    return routines;
  }

  @override
  Future<int> startSession({int? routineId, String? routineName}) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named(
        'INSERT INTO sessions (routine_id, routine_name, start_time) '
        'VALUES (@routineId, @routineName, @startTime) RETURNING id'
      ),
      parameters: {
        'routineId': routineId,
        'routineName': routineName,
        'startTime': DateTime.now(),
      },
    );
    return result[0][0] as int;
  }

  @override
  Future<void> endSession(int sessionId) async {
    final conn = await _getConn();
    await conn.execute(
      Sql.named('UPDATE sessions SET end_time = @endTime WHERE id = @sessionId'),
      parameters: {
        'endTime': DateTime.now(),
        'sessionId': sessionId,
      },
    );
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    final conn = await _getConn();
    await conn.execute(
      Sql.named('DELETE FROM sessions WHERE id = @sessionId'),
      parameters: {'sessionId': sessionId},
    );
  }

  @override
  Future<List<WorkoutSession>> getAllSessions() async {
    final conn = await _getConn();
    final result = await conn.execute('SELECT * FROM sessions ORDER BY start_time DESC');
    
    List<WorkoutSession> sessions = [];
    for (var row in result) {
      final mappedRow = _mapSession(row.toColumnMap());
      final sessionId = mappedRow['id'];
      final sets = await getSetsForSession(sessionId as int);
      sessions.add(WorkoutSession.fromMap(mappedRow, sets: sets));
    }
    return sessions;
  }

  @override
  Future<int> insertSet(SetLog setLog) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named(
        'INSERT INTO sets (session_id, exercise_id, weight, reps, timestamp, is_completed) '
        'VALUES (@sessionId, @exerciseId, @weight, @reps, @timestamp, @isCompleted) RETURNING id'
      ),
      parameters: {
        'sessionId': setLog.sessionId,
        'exerciseId': setLog.exerciseId,
        'weight': setLog.weight,
        'reps': setLog.reps,
        'timestamp': setLog.timestamp,
        'isCompleted': setLog.isCompleted,
      },
    );
    return result[0][0] as int;
  }

  @override
  Future<List<SetLog>> getSetsForSession(int sessionId) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named('SELECT * FROM sets WHERE session_id = @sessionId ORDER BY timestamp ASC'),
      parameters: {'sessionId': sessionId},
    );
    return result.map((row) => SetLog.fromMap(_mapSet(row.toColumnMap()))).toList();
  }

  @override
  Future<SetLog?> getLastPerformance(String exerciseId) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named('SELECT * FROM sets WHERE exercise_id = @exerciseId AND is_completed = true ORDER BY timestamp DESC LIMIT 1'),
      parameters: {'exerciseId': exerciseId},
    );
    if (result.isNotEmpty) {
      return SetLog.fromMap(_mapSet(result.first.toColumnMap()));
    }
    return null;
  }

  @override
  Future<double> getMaxWeightForExercise(String exerciseId) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named('SELECT MAX(weight) as max_weight FROM sets WHERE exercise_id = @exerciseId AND is_completed = true'),
      parameters: {'exerciseId': exerciseId},
    );
    if (result.isNotEmpty && result.first[0] != null) {
      return (result.first[0] as num).toDouble();
    }
    return 0.0;
  }

  @override
  Future<List<Map<String, dynamic>>> getWeightHistory(String exerciseId) async {
    final conn = await _getConn();
    final result = await conn.execute(
      Sql.named('SELECT weight, reps, timestamp FROM sets WHERE exercise_id = @exerciseId AND is_completed = true ORDER BY timestamp ASC'),
      parameters: {'exerciseId': exerciseId},
    );
    return result.map((row) {
      final colMap = row.toColumnMap();
      return {
        'weight': (colMap['weight'] as num).toDouble(),
        'reps': colMap['reps'] as int,
        'timestamp': colMap['timestamp'] is DateTime 
            ? (colMap['timestamp'] as DateTime).toIso8601String() 
            : colMap['timestamp'].toString(),
      };
    }).toList();
  }

  @override
  Future<void> insertUserExercise(Map<String, dynamic> exercise) async {
    final conn = await _getConn();
    await conn.execute(
      Sql.named(
        'INSERT INTO user_exercises (id, name, force, level, mechanic, equipment, primary_muscles, secondary_muscles, instructions, category, images) '
        'VALUES (@id, @name, @force, @level, @mechanic, @equipment, @primaryMuscles, @secondaryMuscles, @instructions, @category, @images) '
        'ON CONFLICT (id) DO UPDATE SET '
        'name = EXCLUDED.name, force = EXCLUDED.force, level = EXCLUDED.level, mechanic = EXCLUDED.mechanic, '
        'equipment = EXCLUDED.equipment, primary_muscles = EXCLUDED.primary_muscles, secondary_muscles = EXCLUDED.secondary_muscles, '
        'instructions = EXCLUDED.instructions, category = EXCLUDED.category, images = EXCLUDED.images'
      ),
      parameters: {
        'id': exercise['id'],
        'name': exercise['name'],
        'force': exercise['force'] ?? '',
        'level': exercise['level'] ?? '',
        'mechanic': exercise['mechanic'] ?? '',
        'equipment': exercise['equipment'] ?? '',
        'primaryMuscles': exercise['primaryMuscles'] ?? '',
        'secondaryMuscles': exercise['secondaryMuscles'] ?? '',
        'instructions': exercise['instructions'] ?? '',
        'category': exercise['category'] ?? '',
        'images': exercise['images'] ?? '',
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> getAllUserExercises() async {
    final conn = await _getConn();
    final result = await conn.execute('SELECT * FROM user_exercises');
    return result.map((row) {
      final colMap = row.toColumnMap();
      return {
        'id': colMap['id'],
        'name': colMap['name'],
        'force': colMap['force'],
        'level': colMap['level'],
        'mechanic': colMap['mechanic'],
        'equipment': colMap['equipment'],
        'primaryMuscles': colMap['primary_muscles'],
        'secondaryMuscles': colMap['secondary_muscles'],
        'instructions': colMap['instructions'],
        'category': colMap['category'],
        'images': colMap['images'],
      };
    }).toList();
  }

  @override
  Future<void> clearAllData() async {
    final conn = await _getConn();
    await conn.execute('TRUNCATE TABLE sets, sessions, routine_exercises, routines, body_measurements, user_exercises CASCADE');
  }

  @override
  Future<void> close() async {
    if (_conn != null) {
      await _conn!.close();
      _conn = null;
    }
  }
}
