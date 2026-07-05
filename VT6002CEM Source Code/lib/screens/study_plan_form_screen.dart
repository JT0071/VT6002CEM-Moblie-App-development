import 'package:flutter/material.dart';

import '../services/gemini_service.dart';
import 'topic_pick_screen.dart';

class StudyPlanFormScreen extends StatefulWidget {
  const StudyPlanFormScreen({super.key});

  @override
  State<StudyPlanFormScreen> createState() => _StudyPlanFormScreenState();
}

class _StudyPlanFormScreenState extends State<StudyPlanFormScreen> {
  final TextEditingController _subjectController = TextEditingController();

  String _level = 'High School';
  String _goal = 'Exam Revision';
  bool _isLoading = false;

  final List<String> _levels = [
    'Primary School',
    'Secondary School',
    'High School',
    'University',
    'Beginner',
  ];

  final List<String> _goals = [
    'Beginner Learning',
    'Exam Revision',
    'Practice Questions',
    'Concept Understanding',
  ];

  List<String> _parseTopics(String text) {
    return text
        .split('\n')
        .map((line) => line
            .replaceAll(RegExp(r'^[0-9]+[\.\)]\s*'), '')
            .replaceAll('-', '')
            .replaceAll('*', '')
            .trim())
        .where((line) => line.isNotEmpty)
        .take(8)
        .toList();
  }

  Future<void> _generateTopics() async {
    final subject = _subjectController.text.trim();

    if (subject.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a subject.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final prompt = '''
Generate 6 suitable study topics for the following student.

Subject: $subject
Level: $_level
Goal: $_goal

Return only topic names.
Each topic should be on a new line.
Do not include explanation.
''';

      final response = await GeminiService.askGemini(prompt);
      final topics = _parseTopics(response);

      if (!mounted) return;

      if (topics.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No topics generated. Try again.')),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TopicPickScreen(
            subject: subject,
            level: _level,
            goal: _goal,
            topics: topics,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate topics: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _subjectController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Study Plan'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tell me what you want to learn',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'The AI tutor will generate suitable topics based on your subject, level and study goal.',
                    style: TextStyle(
                      height: 1.5,
                      color: isDark ? Colors.white54 : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _subjectController,
                    decoration: InputDecoration(
                      labelText: 'Subject',
                      hintText: 'e.g. Mathematics',
                      prefixIcon: const Icon(Icons.book_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    value: _level,
                    decoration: InputDecoration(
                      labelText: 'Level',
                      prefixIcon: const Icon(Icons.school_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    items: _levels
                        .map((level) => DropdownMenuItem(
                              value: level,
                              child: Text(level),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _level = value);
                    },
                  ),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<String>(
                    value: _goal,
                    decoration: InputDecoration(
                      labelText: 'Study Goal',
                      prefixIcon: const Icon(Icons.flag_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    items: _goals
                        .map((goal) => DropdownMenuItem(
                              value: goal,
                              child: Text(goal),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _goal = value);
                    },
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _generateTopics,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        _isLoading ? 'Generating...' : 'Generate Topics',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
