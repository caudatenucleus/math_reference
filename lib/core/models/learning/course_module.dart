import 'package:flutter/material.dart';

enum ModuleDifficulty { beginner, intermediate, advanced }

class CourseModule {
  final String id;
  final String title;
  final String description;
  final String napkinChapter; // e.g., "Chapter 1"
  final String? princetonReference; // e.g., "IV.10"
  final ModuleDifficulty difficulty;
  final List<InteractiveExample> examples;
  final Color themeColor;
  final String partId; // e.g., "I", "II"
  final String partTitle; // e.g., "Groups", "Metric Spaces"
  final int chapterIndex; // e.g., 1, 2, 3

  const CourseModule({
    required this.id,
    required this.title,
    required this.description,
    required this.napkinChapter,
    this.princetonReference,
    required this.difficulty,
    required this.examples,
    required this.themeColor,
    this.partId = "I",
    this.partTitle = "Groups",
    this.chapterIndex = 1,
  });
}

class InteractiveExample {
  final String id;
  final String title;
  final String instructions;
  final ExampleType type;
  final Map<String, dynamic> initialParams;

  const InteractiveExample({
    required this.id,
    required this.title,
    required this.instructions,
    required this.type,
    this.initialParams = const {},
  });
}

enum ExampleType {
  cayleyGraph,
  metricBall,
  vectorTransformation,
  ringStructure,
  topologyDeformation,
  custom,
}
