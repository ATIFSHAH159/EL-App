import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../Theme/App_colors.dart';

class Chatbot extends StatefulWidget {
  final String initialMood;

  const Chatbot({super.key, this.initialMood = ''});

  @override
  State<Chatbot> createState() => _ChatbotState();
}

class _ChatbotState extends State<Chatbot> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String _preferredLang = 'en';
  final String _apiKey = ''; // Add your Together API key here

  @override
  void initState() {
    super.initState();
    _messages.add(
      ChatMessage(
        role: 'bot',
        text:
            'Hello, my friend. I am here with you. How are you feeling today?',
        timestamp: DateTime.now(),
      ),
    );

    if (widget.initialMood.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendInitialMood();
      });
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendInitialMood() async {
    final userText = 'I feel ${widget.initialMood}';
    setState(() {
      _messages.add(
        ChatMessage(role: 'user', text: userText, timestamp: DateTime.now()),
      );
      _messages.add(
        ChatMessage(
          role: 'bot',
          text: 'Thinking...',
          timestamp: DateTime.now(),
          isTyping: true,
        ),
      );
      _isLoading = true;
    });

    _scrollToBottom();
    final reply = await _generateReply(userText);

    setState(() {
      _messages.removeWhere((m) => m.isTyping);
      _messages.add(
        ChatMessage(role: 'bot', text: reply, timestamp: DateTime.now()),
      );
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _detectLanguage(String text) {
    final urduPattern = RegExp(r'[\u0600-\u06FF]');
    final urduHints = RegExp(
      r'(آپ|کیسے|کیوں|اداس|خوش|ٹھیک|السلام|صبح بخیر|شام بخیر)',
      caseSensitive: false,
    );

    if (urduPattern.hasMatch(text) || urduHints.hasMatch(text)) {
      return 'ur';
    }
    return 'en';
  }

  String _buildSystemPrompt(String moodEmoji, String lang) {
    final moodLine = moodEmoji.isNotEmpty
        ? 'User mood emoji: $moodEmoji. Interpret and adapt tone with empathy.'
        : 'No emoji given.';

    final common =
        '''You are Elderlyze Companion, a warm and mature companion for older adults (40+). 
Be gentle, empathetic, natural, and conversational.''';

    final bilingual =
        'Always reply in the same language as the user (Urdu or English). Never mix languages.';

    final style = '''Replies should be short (3–4 sentences):
1) Acknowledge feelings softly. 
2) Offer one gentle suggestion (reflection, gratitude, memory, prayer, routine, stretching, tea, journaling). 
3) End with a natural follow-up question.''';

    final langPref = lang == 'ur'
        ? 'Respond strictly in Urdu.'
        : 'Respond strictly in English.';

    return '$common\n$bilingual\n$style\n$moodLine\n$langPref';
  }

  Future<String> _generateReply(String userText) async {
    final lang = _detectLanguage(userText);
    setState(() => _preferredLang = lang);

    final moodEmoji = widget.initialMood;
    final systemPrompt = _buildSystemPrompt(moodEmoji, lang);

    if (_apiKey.isEmpty) {
      return lang == 'ur'
          ? 'میں آپ کے ساتھ ہوں۔ کیا آپ مزید بانٹنا چاہیں گے؟'
          : 'I am here with you. Would you like to share a bit more?';
    }

    try {
      final response = await http.post(
        Uri.parse('https://api.together.xyz/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: json.encode({
          'model': 'meta-llama/Llama-3-8b-chat-hf',
          'messages': [
            {'role': 'system', 'content': systemPrompt},
            ..._messages
                .where((m) => !m.isTyping)
                .map(
                  (m) => {
                    'role': m.role == 'bot' ? 'assistant' : 'user',
                    'content': m.text,
                  },
                ),
            {'role': 'user', 'content': userText},
          ],
          'temperature': 0.8,
          'max_tokens': 350,
          'top_p': 0.9,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final content = data['choices'][0]['message']['content']?.trim() ?? '';
        if (content.isNotEmpty) return content;
      }

      return lang == 'ur'
          ? 'میں سن رہا ہوں۔ کیا آپ تھوڑا اور بتانا چاہیں گے؟'
          : 'I am listening. Would you like to share more?';
    } catch (e) {
      print('Error: $e');
      return lang == 'ur'
          ? 'معذرت، کچھ مسئلہ آ گیا ہے۔ دوبارہ کوشش کریں۔'
          : 'Sorry, something went wrong. Please try again.';
    }
  }

  void _handleSend() async {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isLoading) return;

    setState(() {
      _messages.add(
        ChatMessage(role: 'user', text: text, timestamp: DateTime.now()),
      );
      _messages.add(
        ChatMessage(
          role: 'bot',
          text: _preferredLang == 'ur' ? 'سوچ رہا ہوں…' : 'Thinking…',
          timestamp: DateTime.now(),
          isTyping: true,
        ),
      );
      _isLoading = true;
    });

    _inputController.clear();
    _scrollToBottom();

    final reply = await _generateReply(text);

    setState(() {
      _messages.removeWhere((m) => m.isTyping);
      _messages.add(
        ChatMessage(role: 'bot', text: reply, timestamp: DateTime.now()),
      );
      _isLoading = false;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.primary600,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('🤖', style: TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            const Text(
              'Elderlyze',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) =>
                  _buildMessageBubble(_messages[index]),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputController,
                    decoration: InputDecoration(
                      hintText: _preferredLang == 'ur'
                          ? 'یہاں لکھیں…'
                          : 'Write a message…',
                      hintStyle: TextStyle(color: AppColors.muted),
                      filled: true,
                      fillColor: AppColors.bg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _handleSend(),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      _isLoading ? Icons.hourglass_empty : Icons.send,
                      color: Colors.white,
                    ),
                    onPressed: _isLoading ? null : _handleSend,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isBot = message.role == 'bot';
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isBot
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: [
          if (isBot)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Text('🤖', style: TextStyle(fontSize: 20)),
            ),
          if (isBot) const SizedBox(width: 12),
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isBot ? Colors.white : AppColors.primary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  fontSize: 16,
                  color: isBot ? AppColors.text : Colors.white,
                  height: 1.4,
                ),
              ),
            ),
          ),
          if (!isBot) const SizedBox(width: 12),
          if (!isBot)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.person, size: 20, color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}

class ChatMessage {
  final String role;
  final String text;
  final DateTime timestamp;
  final bool isTyping;

  ChatMessage({
    required this.role,
    required this.text,
    required this.timestamp,
    this.isTyping = false,
  });
}
