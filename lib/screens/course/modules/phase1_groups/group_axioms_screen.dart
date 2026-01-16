import 'package:flutter/material.dart';
import '../../content/napkin_chapter_1.dart';
import '../../napkin_reader_screen.dart';

// REPLACED BY NAPKIN READER ARCHITECTURE
// This file is kept as a redirect fallback in case old routing logic persists.

class GroupAxiomsScreen extends StatelessWidget {
  // Ignore module param if passed
  const GroupAxiomsScreen({super.key, dynamic module});

  @override
  Widget build(BuildContext context) {
    // Directly return the Reader Screen with Chapter 1 content
    return const NapkinReaderScreen(content: napkinChapter1Content);
  }
}
