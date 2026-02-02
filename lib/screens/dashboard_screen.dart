import 'package:flutter/material.dart';
import 'chat_screen.dart';

class DashboardScreen extends StatelessWidget {
  final personas = [
    {
      'name': 'healthcare',
      'color': Colors.red,
      'emoji': '🩺',
      'desc': 'Health care, your friendly medical assistant.'
    },
    {
      'name': 'it',
      'color': Colors.grey,
      'emoji': '💻',
      'desc': 'IT industry, tech support at your fingertips.'
    },
    {
      'name': 'marketing',
      'color': Colors.yellow[700],
      'emoji': '📈',
      'desc': 'Marketing, boosting your campaigns.'
    },
    {
      'name': 'social',
      'color': Colors.purple,
      'emoji': '🤝',
      'desc': 'Social Services, helping communities.'
    },
    {
      'name': 'education',
      'color': Colors.blue,
      'emoji': '📚',
      'desc': 'Education, learning made easy.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('✨ AI Persona Dashboard'),
        backgroundColor: Colors.teal,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.85,
        ),
        itemCount: personas.length,
        itemBuilder: (context, index) {
          final persona = personas[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(persona: persona['name'] as String),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: persona['color'] as Color,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    persona['emoji'] as String,
                    style: const TextStyle(fontSize: 48),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    (persona['desc'] as String),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
