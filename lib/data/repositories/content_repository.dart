import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/week.dart';

/// Loads lesson content bundled as JSON assets.
class ContentRepository {
  Future<Week> loadWeek(int week) async {
    final raw = await rootBundle.loadString('assets/content/week$week.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Week.fromJson(json);
  }
}
