import 'package:flutter/material.dart';
import '../Theme/App_colors.dart';
import 'Chatbot.dart';

class Moods extends StatefulWidget {
  const Moods({super.key});

  @override
  State<Moods> createState() => _MoodsState();
}

class _MoodsState extends State<Moods> {
  String selectedMood = '';

  final List<MoodData> allMoods = [
    MoodData(emoji: '😀', name: 'Happy'),
    MoodData(emoji: '😊', name: 'Content'),
    MoodData(emoji: '😌', name: 'Calm'),
    MoodData(emoji: '😁', name: 'Cheerful'),
    MoodData(emoji: '🙂', name: 'Okay'),
    MoodData(emoji: '😐', name: 'Neutral'),
    MoodData(emoji: '🤔', name: 'Thoughtful'),
    MoodData(emoji: '🙁', name: 'Down'),
    MoodData(emoji: '😔', name: 'Sad'),
    MoodData(emoji: '😟', name: 'Worried'),
    MoodData(emoji: '😣', name: 'Tense'),
    MoodData(emoji: '😞', name: 'Disappointed'),
    MoodData(emoji: '😤', name: 'Frustrated'),
    MoodData(emoji: '😡', name: 'Angry'),
    MoodData(emoji: '😭', name: 'Overwhelmed'),
    MoodData(emoji: '🥲', name: 'Bittersweet'),
    MoodData(emoji: '🤗', name: 'Warm'),
    MoodData(emoji: '😴', name: 'Sleepy'),
    MoodData(emoji: '😵', name: 'Dizzy'),
    MoodData(emoji: '😇', name: 'Grateful'),
  ];

  final Map<String, String> moodSuggestions = {
    '😀': 'Channel that energy: try a short gratitude note or share a win.',
    '😊': 'Enjoy the moment. A 2-minute stretch could feel great.',
    '😌': 'Lean into calm with a 3-2-4 breathing cycle.',
    '😁': 'Spread the joy—send a kind message to someone you care about.',
    '🙂': 'Nice and steady. Would you like a light reflection prompt?',
    '😐': 'Neutral is okay. A five-minute walk might brighten things.',
    '🤔': 'Whats on your mind? Jot one thought youre exploring.',
    '🙁': 'Be gentle with yourself. Try labeling the feeling in one word.',
    '😔': 'Im here. Want a supportive journaling prompt?',
    '😟': 'Try a grounding exercise: name 5 things you can see.',
    '😣': 'Release some tension with a box-breathing cycle.',
    '😞': 'Lets reframe: what would you tell a friend feeling this?',
    '😤': 'A quick shake-out and shoulder roll can help reduce stress.',
    '😡': 'Anger is valid. Would you like a guided release exercise?',
    '😭': 'Youre not alone. A soothing audio might help right now.',
    '🥲': 'Mixed feelings are real. Want a perspective-shift prompt?',
    '🤗': 'Warmth is wonderful. Consider a small act of kindness today.',
    '😴': 'Rest matters. Maybe set a reminder for wind-down time?',
    '😵': 'Pause and hydrate. A 1-minute breath check-in could help.',
    '😇': 'Gratitude time: list one small thing you appreciate.',
  };

  String get selectedName {
    if (selectedMood.isEmpty) return '';
    return allMoods.firstWhere((m) => m.emoji == selectedMood).name;
  }

  String get suggestion {
    if (selectedMood.isEmpty) {
      return 'Browse and tap any mood to get a tailored suggestion.';
    }
    return moodSuggestions[selectedMood] ?? 'Would you like a gentle check-in?';
  }

  void handleStartChat() {
    if (selectedMood.isNotEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Chatbot(initialMood: selectedMood),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Explore moods',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap a mood to get a small suggestion that meets you where you are.',
                style: TextStyle(fontSize: 16, color: AppColors.muted),
              ),
              const SizedBox(height: 32),

              // Moods Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.85,
                ),
                itemCount: allMoods.length,
                itemBuilder: (context, index) {
                  final mood = allMoods[index];
                  final isSelected = selectedMood == mood.emoji;

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedMood = mood.emoji;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            mood.emoji,
                            style: const TextStyle(fontSize: 32),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            mood.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.text,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 32),

              // Suggestion Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (selectedName.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Selected: $selectedName',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    Text(
                      suggestion,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.text,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: selectedMood.isEmpty ? null : handleStartChat,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.muted,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Start Chat',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () {
                      setState(() {
                        selectedMood = '';
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      side: BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Clear',
                      style: TextStyle(fontSize: 16, color: AppColors.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MoodData {
  final String emoji;
  final String name;

  MoodData({required this.emoji, required this.name});
}
