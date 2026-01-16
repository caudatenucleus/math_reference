import 'package:flutter/material.dart';

/// Model for a learning lesson
class Lesson {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final List<LessonStep> steps;
  final String? prerequisite;
  final int estimatedMinutes;

  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.steps,
    this.prerequisite,
    required this.estimatedMinutes,
  });
}

/// A single step in a lesson
class LessonStep {
  final String title;
  final String content; // Markdown-style content
  final String? latex;
  final String? imagePath;
  final LessonStepType type;
  final String? interactiveWidget; // Which widget to show
  final Map<String, dynamic>? interactiveParams;
  final ChallengeQuestion? challenge;

  const LessonStep({
    required this.title,
    required this.content,
    this.latex,
    this.imagePath,
    this.type = LessonStepType.explanation,
    this.interactiveWidget,
    this.interactiveParams,
    this.challenge,
  });
}

enum LessonStepType {
  explanation, // Text + optional formula
  visualization, // Show an interactive element
  challenge, // Ask user to solve something
  insight, // Key "aha!" moment
  realWorld, // Real-world application
}

class ChallengeQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  const ChallengeQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

/// Learning path - ordered sequence of lessons
class LearningPath {
  final String id;
  final String title;
  final String description;
  final List<String> lessonIds;
  final IconData icon;
  final Color color;

  const LearningPath({
    required this.id,
    required this.title,
    required this.description,
    required this.lessonIds,
    required this.icon,
    required this.color,
  });
}
