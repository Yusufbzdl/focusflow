import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fitness_models.dart';

/// Optional Supabase REST synchronization layer aligned with
/// `supabase/migrations/001_initial_schema.sql`.
///
/// Configured at build/run time via:
/// `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// When not configured, the app operates 100% locally with zero network calls.
class SupabaseSyncService {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static Future<bool> syncWorkoutSession({
    required String athleteId,
    required WorkoutSession session,
    required String accessToken,
  }) async {
    if (!isConfigured || accessToken.isEmpty) return false;
    final uri = Uri.parse('$supabaseUrl/rest/v1/workout_sessions');
    final res = await http.post(
      uri,
      headers: {
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal',
      },
      body: jsonEncode({
        'athlete_id': athleteId,
        'day_name': session.dayName,
        'duration_minutes': session.durationMinutes,
        'performed_at': session.date.toIso8601String(),
        'exercises_json': session.exercises.map((e) => e.toJson()).toList(),
      }),
    );
    return res.statusCode >= 200 && res.statusCode < 300;
  }

  static Future<bool> syncCheckIn({
    required String athleteId,
    required CheckInEntry entry,
    required String accessToken,
  }) async {
    if (!isConfigured || accessToken.isEmpty) return false;
    final uri = Uri.parse('$supabaseUrl/rest/v1/check_ins');
    final res = await http.post(
      uri,
      headers: {
        'apikey': supabaseAnonKey,
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
        'Prefer': 'return=minimal',
      },
      body: jsonEncode({
        'athlete_id': athleteId,
        'weight_kg': entry.weightKg,
        'waist_cm': entry.waistCm,
        'sleep_hours': entry.sleepHours,
        'energy_score': entry.energy,
        'stress_score': entry.stress,
        'notes': entry.notes,
        'recorded_at': entry.date.toIso8601String(),
      }),
    );
    return res.statusCode >= 200 && res.statusCode < 300;
  }
}
