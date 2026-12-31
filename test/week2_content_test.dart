import 'dart:convert';

import 'package:english_reels/data/models/week.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('week2.json: 6 days, each 39 cards with 10 free-set questions', () async {
    final raw = await rootBundle.loadString('assets/content/week2.json');
    final week = Week.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(week.week, 2);
    expect(week.days.map((d) => d.day), [7, 8, 9, 10, 11, 12]);
    for (final day in week.days) {
      expect(day.reels.length, 40, reason: 'day ${day.day}');
      final free = day.reels.where((r) => r.isQuestion && r.testSet == 1);
      expect(free.length, 10, reason: 'day ${day.day} free set');
      final ids = day.reels.map((r) => r.id).toSet();
      expect(ids.length, day.reels.length, reason: 'day ${day.day} unique ids');
      expect(day.reels.where((r) => r.id.endsWith('result')).length, 1);
    }
  });

  test('week3.json: 6 days, each 39 cards with 10 free-set questions', () async {
    final raw = await rootBundle.loadString('assets/content/week3.json');
    final week = Week.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(week.week, 3);
    expect(week.days.map((d) => d.day), [13, 14, 15, 16, 17, 18]);
    for (final day in week.days) {
      expect(day.reels.length, 40, reason: 'day ${day.day}');
      final free = day.reels.where((r) => r.isQuestion && r.testSet == 1);
      expect(free.length, 10, reason: 'day ${day.day} free set');
      final ids = day.reels.map((r) => r.id).toSet();
      expect(ids.length, day.reels.length, reason: 'day ${day.day} unique ids');
    }
  });

  test('week4.json: 6 days, each 39 cards with 10 free-set questions', () async {
    final raw = await rootBundle.loadString('assets/content/week4.json');
    final week = Week.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(week.week, 4);
    expect(week.days.map((d) => d.day), [19, 20, 21, 22, 23, 24]);
    for (final day in week.days) {
      expect(day.reels.length, 40, reason: 'day ${day.day}');
      final free = day.reels.where((r) => r.isQuestion && r.testSet == 1);
      expect(free.length, 10, reason: 'day ${day.day} free set');
      final ids = day.reels.map((r) => r.id).toSet();
      expect(ids.length, day.reels.length, reason: 'day ${day.day} unique ids');
    }
  });

  test('week5.json: 6 days, each 39 cards with 10 free-set questions', () async {
    final raw = await rootBundle.loadString('assets/content/week5.json');
    final week = Week.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(week.week, 5);
    expect(week.days.map((d) => d.day), [25, 26, 27, 28, 29, 30]);
    for (final day in week.days) {
      expect(day.reels.length, 40, reason: 'day ${day.day}');
      final free = day.reels.where((r) => r.isQuestion && r.testSet == 1);
      expect(free.length, 10, reason: 'day ${day.day} free set');
      final ids = day.reels.map((r) => r.id).toSet();
      expect(ids.length, day.reels.length, reason: 'day ${day.day} unique ids');
    }
  });

  test('week1.json: 5 complete days', () async {
    final raw = await rootBundle.loadString('assets/content/week1.json');
    final week = Week.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(week.days.map((d) => d.day), [1, 2, 3, 4, 5]);
    for (final day in week.days) {
      expect(day.reels.length, 40, reason: 'day ${day.day}');
    }
  });
}
