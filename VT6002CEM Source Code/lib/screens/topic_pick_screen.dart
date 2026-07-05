import 'package:flutter/material.dart';

import '../examples/basic_chat.dart';

class TopicPickScreen extends StatelessWidget {
  const TopicPickScreen({
    super.key,
    required this.subject,
    required this.level,
    required this.goal,
    required this.topics,
  });

  final String subject;
  final String level;
  final String goal;
  final List<String> topics;

  void _startLearning(BuildContext context, String topic) {
    final prompt = '''
You are an AI study tutor.

Subject: $subject
Level: $level
Goal: $goal
Topic: $topic

Please teach this topic with:
1. A simple explanation
2. One example question
3. Step-by-step solution
4. One practice question
''';

    Navigator.push(
      context,
      MaterialPageRoute(
builder: (_) => BasicChatExample(
  initialPrompt: prompt,
  initialTitle: '$subject - $topic',
  visibleInitialMessage: "Let's study $topic",
),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose a Topic'),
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
                    subject,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text('$level • $goal'),
                  const SizedBox(height: 28),
                  Expanded(
                    child: ListView.builder(
                      itemCount: topics.length,
                      itemBuilder: (context, index) {
                        final topic = topics[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            leading: const Icon(Icons.topic_outlined),
                            title: Text(topic),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => _startLearning(context, topic),
                          ),
                        );
                      },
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
