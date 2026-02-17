import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Fonction utilitaire pour convertir en DateTime de façon sécurisée
DateTime? _toDateTime(dynamic value) {
  if (value == null) return null;
  
  if (value is Timestamp) {
    return value.toDate();
  } else if (value is String) {
    try {
      return DateTime.parse(value);
    } catch (e) {
      print('Erreur de parsing de date: $e');
      return null;
    }
  } else if (value is DateTime) {
    return value;
  }
  return null;
}

// Modèle pour l'historique d'une sourate
class SurahHistory {
  final DateTime date;
  final String action;
  final String? notes;

  SurahHistory({
    required this.date,
    required this.action,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'action': action,
      'notes': notes,
    };
  }

  factory SurahHistory.fromMap(Map<String, dynamic> map) {
    return SurahHistory(
      date: _toDateTime(map['date']) ?? DateTime.now(),
      action: map['action'] ?? '',
      notes: map['notes'],
    );
  }
}

// Modèle pour une sourate avec son historique
class SurahDetail {
  final String name;
  bool isMemorized;
  DateTime? lastReviewed;
  List<SurahHistory> history;

  SurahDetail({
    required this.name,
    this.isMemorized = false,
    this.lastReviewed,
    this.history = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'memorized': isMemorized,
      'lastReviewed': lastReviewed != null ? Timestamp.fromDate(lastReviewed!) : null,
      'history': history.map((h) => h.toMap()).toList(),
    };
  }

  factory SurahDetail.fromMap(Map<String, dynamic> map, String name) {
    // Sécurisation de lastReviewed avec la fonction utilitaire
    DateTime? lastReviewedDate = _toDateTime(map['lastReviewed']);

    // Sécurisation de l'historique
    List<SurahHistory> historyList = [];
    if (map['history'] != null && map['history'] is List) {
      historyList = (map['history'] as List)
          .where((item) => item is Map<String, dynamic>)
          .map((item) => SurahHistory.fromMap(item as Map<String, dynamic>))
          .toList();
    }

    return SurahDetail(
      name: name,
      isMemorized: map['memorized'] ?? false,
      lastReviewed: lastReviewedDate,
      history: historyList,
    );
  }

  // Ajouter une entrée dans l'historique
  void addHistory(String action, {String? notes}) {
    history.insert(0, SurahHistory(
      date: DateTime.now(),
      action: action,
      notes: notes,
    ));
    
    if (action == 'memorized' || action == 'reviewed') {
      lastReviewed = DateTime.now();
    }
  }
}

// Modèle principal StudentModel
class StudentModel {
  final String id;
  final String name;
  final String parentId;
  final String mahdaraId;
  int progress;
  final DateTime createdAt;
  final String? customMention;
  
  // Champ pour la présence
  final Map<String, bool>? attendance;

  // Champs pour le niveau et les sourates
  final String? level;
  final int totalSurahs;
  final int memorizedSurahs;
  final Map<String, dynamic>? surahProgress;
  final DateTime? updatedAt;

  StudentModel({
    required this.id,
    required this.name,
    required this.parentId,
    required this.mahdaraId,
    this.progress = 0,
    required this.createdAt,
    this.customMention,
    this.attendance,
    this.level,
    this.totalSurahs = 0,
    this.memorizedSurahs = 0,
    this.surahProgress,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'parentId': parentId,
      'mahdaraId': mahdaraId,
      'progress': progress,
      'createdAt': Timestamp.fromDate(createdAt),
      'customMention': customMention,
      'attendance': attendance,
      'level': level,
      'totalSurahs': totalSurahs,
      'memorizedSurahs': memorizedSurahs,
      'surahProgress': surahProgress,
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : FieldValue.serverTimestamp(),
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map, String id) {
    return StudentModel(
      id: id,
      name: map['name'] ?? '',
      parentId: map['parentId'] ?? '',
      mahdaraId: map['mahdaraId'] ?? '',
      progress: map['progress'] ?? 0,
      customMention: map['customMention'],
      createdAt: _toDateTime(map['createdAt']) ?? DateTime.now(),
      attendance: _parseAttendance(map['attendance']),
      level: map['level'],
      totalSurahs: map['totalSurahs'] ?? 0,
      memorizedSurahs: map['memorizedSurahs'] ?? 0,
      surahProgress: _parseSurahProgress(map['surahProgress']),
      updatedAt: _toDateTime(map['updatedAt']),
    );
  }

  static Map<String, bool>? _parseAttendance(dynamic attendanceData) {
    if (attendanceData == null || attendanceData is! Map) return null;
    
    final Map<String, bool> result = {};
    (attendanceData as Map).forEach((key, value) {
      if (value is bool) {
        result[key.toString()] = value;
      }
    });
    return result;
  }

  static Map<String, dynamic>? _parseSurahProgress(dynamic progressData) {
    if (progressData == null || progressData is! Map) return null;
    
    final Map<String, dynamic> result = {};
    (progressData as Map).forEach((key, value) {
      if (value is Map<String, dynamic>) {
        result[key.toString()] = value;
      }
    });
    return result;
  }

  // Getter pour la mention
  String? get mention => customMention;

  // ========== MÉTHODES POUR LA PRÉSENCE ==========

  bool isPresentOn(String date) {
    if (attendance == null) return false;
    return attendance![date] ?? false;
  }

  int get totalPresentDays {
    if (attendance == null) return 0;
    return attendance!.values.where((present) => present).length;
  }

  int get totalAbsentDays {
    if (attendance == null) return 0;
    return attendance!.values.where((present) => !present).length;
  }

  double get attendanceRate {
    final total = totalPresentDays + totalAbsentDays;
    if (total == 0) return 0;
    return (totalPresentDays / total) * 100;
  }

  // ========== MÉTHODES POUR LES SOURATES ==========

  // Récupérer le détail d'une sourate
  SurahDetail? getSurahDetail(String surahName) {
    if (surahProgress == null || !surahProgress!.containsKey(surahName)) {
      return null;
    }
    
    final data = surahProgress![surahName];
    if (data == null || data is! Map<String, dynamic>) {
      return null;
    }
    
    return SurahDetail.fromMap(data, surahName);
  }

  // Mettre à jour une sourate avec historique
  StudentModel updateSurahWithHistory(
    String surahName, 
    bool isMemorized, 
    {String? notes}
  ) {
    final updatedSurahProgress = Map<String, dynamic>.from(surahProgress ?? {});
    
    // Récupérer ou créer le détail de la sourate
    SurahDetail detail;
    if (updatedSurahProgress.containsKey(surahName)) {
      final existingData = updatedSurahProgress[surahName];
      if (existingData is Map<String, dynamic>) {
        detail = SurahDetail.fromMap(existingData, surahName);
      } else {
        detail = SurahDetail(name: surahName);
      }
    } else {
      detail = SurahDetail(name: surahName);
    }
    
    // Ajouter à l'historique
    final action = isMemorized ? 'memorized' : 'unmemorized';
    detail.addHistory(action, notes: notes);
    detail.isMemorized = isMemorized;
    
    // Mettre à jour
    updatedSurahProgress[surahName] = detail.toMap();

    // Recalculer le nombre de sourates mémorisées
    int newMemorizedCount = 0;
    updatedSurahProgress.forEach((key, value) {
      if (value is Map<String, dynamic> && value['memorized'] == true) {
        newMemorizedCount++;
      }
    });

    return copyWith(
      surahProgress: updatedSurahProgress,
      memorizedSurahs: newMemorizedCount,
      progress: totalSurahs > 0 ? ((newMemorizedCount / totalSurahs) * 100).round() : progress,
    );
  }

  // Ajouter une révision à une sourate
  StudentModel addReviewToSurah(String surahName, {String? notes}) {
    final updatedSurahProgress = Map<String, dynamic>.from(surahProgress ?? {});
    
    if (updatedSurahProgress.containsKey(surahName)) {
      final existingData = updatedSurahProgress[surahName];
      if (existingData is Map<String, dynamic>) {
        final detail = SurahDetail.fromMap(existingData, surahName);
        detail.addHistory('reviewed', notes: notes);
        updatedSurahProgress[surahName] = detail.toMap();
      }
    }
    
    return copyWith(surahProgress: updatedSurahProgress);
  }

  // Obtenir l'historique complet d'une sourate
  List<SurahHistory> getSurahHistory(String surahName) {
    final detail = getSurahDetail(surahName);
    return detail?.history ?? [];
  }

  // Obtenir toutes les sourates avec leurs détails
  List<SurahDetail> getAllSurahs() {
    if (surahProgress == null) return [];
    
    final List<SurahDetail> surahs = [];
    surahProgress!.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        surahs.add(SurahDetail.fromMap(value, key));
      }
    });
    
    // Trier par nom
    surahs.sort((a, b) => a.name.compareTo(b.name));
    return surahs;
  }

  // Obtenir les sourates récemment révisées
  List<SurahDetail> getRecentlyReviewedSurahs({int limit = 5}) {
    final surahs = getAllSurahs()
        .where((s) => s.lastReviewed != null)
        .toList()
        ..sort((a, b) => b.lastReviewed!.compareTo(a.lastReviewed!));
    
    return surahs.take(limit).toList();
  }

  double get surahProgressPercentage {
    if (totalSurahs == 0) return 0;
    return (memorizedSurahs / totalSurahs) * 100;
  }

  String get calculatedLevel {
    if (level != null && level!.isNotEmpty) return level!;
    
    if (totalSurahs == 0) return "غير محدد";
    
    final percentage = surahProgressPercentage;
    if (percentage >= 80) return "متقدم";
    if (percentage >= 50) return "متوسط";
    if (percentage >= 20) return "مبتدئ";
    return "جديد";
  }

  Color get levelColor {
    switch (calculatedLevel) {
      case "متقدم":
        return Colors.green;
      case "متوسط":
        return Colors.blue;
      case "مبتدئ":
        return Colors.orange;
      case "جديد":
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  int get remainingSurahs {
    return totalSurahs - memorizedSurahs;
  }

  bool? isSurahMemorized(String surahName) {
    final detail = getSurahDetail(surahName);
    return detail?.isMemorized;
  }

  DateTime? getLastReviewedDate(String surahName) {
    final detail = getSurahDetail(surahName);
    return detail?.lastReviewed;
  }

  List<String> get memorizedSurahsList {
    return getAllSurahs()
        .where((s) => s.isMemorized)
        .map((s) => s.name)
        .toList();
  }

  List<String> get unmemorizedSurahsList {
    return getAllSurahs()
        .where((s) => !s.isMemorized)
        .map((s) => s.name)
        .toList();
  }

  // ========== MÉTHODES STATISTIQUES ==========

  String get grade {
    if (progress >= 90) return "ممتاز";
    if (progress >= 80) return "جيد جداً";
    if (progress >= 70) return "جيد";
    if (progress >= 60) return "مقبول";
    if (progress >= 50) return "ضعيف";
    return "راسب";
  }

  Color get gradeColor {
    if (progress >= 90) return Colors.green;
    if (progress >= 80) return Colors.lightGreen;
    if (progress >= 70) return Colors.blue;
    if (progress >= 60) return Colors.orange;
    if (progress >= 50) return Colors.deepOrange;
    return Colors.red;
  }

  StudentModel copyWith({
    String? id,
    String? name,
    String? parentId,
    String? mahdaraId,
    int? progress,
    DateTime? createdAt,
    String? customMention,
    Map<String, bool>? attendance,
    String? level,
    int? totalSurahs,
    int? memorizedSurahs,
    Map<String, dynamic>? surahProgress,
    DateTime? updatedAt,
  }) {
    return StudentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      mahdaraId: mahdaraId ?? this.mahdaraId,
      progress: progress ?? this.progress,
      createdAt: createdAt ?? this.createdAt,
      customMention: customMention ?? this.customMention,
      attendance: attendance ?? this.attendance,
      level: level ?? this.level,
      totalSurahs: totalSurahs ?? this.totalSurahs,
      memorizedSurahs: memorizedSurahs ?? this.memorizedSurahs,
      surahProgress: surahProgress ?? this.surahProgress,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}