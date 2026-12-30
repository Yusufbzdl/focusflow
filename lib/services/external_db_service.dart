import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fitness_models.dart';

class ExternalDbService {
  static const _url =
      'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/dist/exercises.json';
  static const _imgBase =
      'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/';

  static MuscleRegionId _mapMuscle(String raw) {
    final m = raw.toLowerCase();
    if (m.contains('neck')) return MuscleRegionId.headNeck;
    if (m.contains('chest')) return MuscleRegionId.chest;
    if (m.contains('shoulder')) return MuscleRegionId.shoulders;
    if (m.contains('trap') || m.contains('middle back')) return MuscleRegionId.upperBack;
    if (m.contains('lat')) return MuscleRegionId.back;
    if (m.contains('lower back')) return MuscleRegionId.lowerBack;
    if (m.contains('bicep')) return MuscleRegionId.biceps;
    if (m.contains('tricep')) return MuscleRegionId.triceps;
    if (m.contains('forearm')) return MuscleRegionId.forearms;
    if (m.contains('glute') || m.contains('abductor')) return MuscleRegionId.glutes;
    if (m.contains('quad')) return MuscleRegionId.quadriceps;
    if (m.contains('hamstring')) return MuscleRegionId.hamstrings;
    if (m.contains('adductor')) return MuscleRegionId.adductors;
    if (m.contains('calv')) return MuscleRegionId.calves;
    return MuscleRegionId.core;
  }

  static String _mapEquipment(String? raw) {
    final e = (raw ?? '').toLowerCase();
    switch (e) {
      case 'barbell':
      case 'dumbbell':
      case 'cable':
      case 'machine':
      case 'bands':
        return e;
      case 'body only':
        return 'bodyweight';
      case 'kettlebells':
        return 'kettlebell';
      case 'foam roll':
        return 'foam_roll';
      default:
        return 'other';
    }
  }

  static Future<List<Exercise>> fetchWorldwideExercises() async {
    final res = await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('İndirme başarısız (HTTP ${res.statusCode})');
    }
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((item) {
      final map = item as Map<String, dynamic>;
      final prim = (map['primaryMuscles'] as List<dynamic>? ?? [])
          .map((e) => _mapMuscle(e.toString()))
          .toSet()
          .toList();
      final sec = (map['secondaryMuscles'] as List<dynamic>? ?? [])
          .map((e) => _mapMuscle(e.toString()))
          .where((m) => !prim.contains(m))
          .toSet()
          .toList();
      final images = (map['images'] as List<dynamic>? ?? []).cast<String>();
      final eq = _mapEquipment(map['equipment'] as String?);
      return Exercise(
        id: 'fedb-${map['id']}',
        name: map['name'] as String,
        nameTr: map['name'] as String,
        primaryMuscles: prim.isEmpty ? [MuscleRegionId.core] : prim,
        secondaryMuscles: sec,
        equipment: eq,
        level: (map['level'] as String?) ?? 'beginner',
        mechanic: (map['mechanic'] as String?) == 'compound' ? 'compound' : 'isolation',
        environment: eq == 'bodyweight' || eq == 'bands' ? 'home' : 'gym',
        instructionsTr: (map['instructions'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        imageUrl: images.isNotEmpty ? '$_imgBase${images.first}' : null,
      );
    }).toList();
  }
}
