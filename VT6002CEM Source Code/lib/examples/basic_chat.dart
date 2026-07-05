import 'package:flutter/material.dart';
import 'package:flutter_gen_ai_chat_ui/flutter_gen_ai_chat_ui.dart';

import '../services/gemini_service.dart';
import '../services/chat_storage_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class BasicChatExample extends StatefulWidget {
  const BasicChatExample({
    super.key,
this.initialPrompt,
this.initialTitle,
this.visibleInitialMessage,
  });

  final String? initialPrompt;
  final String? initialTitle;
  final String? visibleInitialMessage;

  @override
  State<BasicChatExample> createState() => _BasicChatExampleState();
}

class _BasicChatExampleState extends State<BasicChatExample> {
  final _controller = ChatMessagesController();
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = false;
  bool _drawerOpen = false;

  List<dynamic> _sessions = [];
  String? _currentChatId;
  Uint8List? _selectedImageBytes;

  static const _currentUser = ChatUser(id: 'user', name: 'You');

  static const _aiUser = ChatUser(
    id: 'ai',
    name: 'AI Tutor',
  );

  @override
  void initState() {
    super.initState();
    _loadOrCreateChat();
  }
  Future<void> _startHiddenStudyPrompt() async {
  if (_currentChatId == null || widget.initialPrompt == null) return;

  final visibleText = widget.visibleInitialMessage ?? 'Start study plan';

  _controller.addMessage(
    ChatMessage(
      text: visibleText,
      user: _currentUser,
      createdAt: DateTime.now(),
    ),
  );

  await ChatStorageService.saveMessage(
    chatId: _currentChatId!,
    sender: 'user',
    text: visibleText,
  );

  setState(() => _isLoading = true);

  try {
    final response = await GeminiService.askGemini(widget.initialPrompt!);

    if (!mounted) return;

    _controller.addMessage(
      ChatMessage(
        text: response,
        user: _aiUser,
        createdAt: DateTime.now(),
        isMarkdown: true,
      ),
    );

    await ChatStorageService.saveMessage(
      chatId: _currentChatId!,
      sender: 'ai',
      text: response,
    );

    _sessions = await ChatStorageService.getSessions();
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

Future<void> _uploadQuestionImage() async {
  if (_currentChatId == null) return;

  final XFile? image = await _picker.pickImage(source: ImageSource.gallery);

  if (image == null) return;

  final Uint8List imageBytes = await image.readAsBytes();

  const visibleText = 'Uploaded a study question image';

setState(() {
  _selectedImageBytes = imageBytes;
});

_controller.addMessage(
  ChatMessage(
    text: visibleText,
    user: _currentUser,
    createdAt: DateTime.now(),
  ),
);

  await ChatStorageService.saveMessage(
    chatId: _currentChatId!,
    sender: 'user',
    text: visibleText,
  );

  setState(() => _isLoading = true);

  try {
    final response = await GeminiService.askGeminiWithImage(
      prompt: '''
You are an AI study tutor.

The user uploaded an image of a study question.
Please:
1. Read the question from the image
2. Explain what the question is asking
3. Solve it step by step
4. Give one similar practice question
''',
      imageBytes: imageBytes,
      mimeType: 'image/jpeg',
    );

    _controller.addMessage(
      ChatMessage(
        text: response,
        user: _aiUser,
        createdAt: DateTime.now(),
        isMarkdown: true,
      ),
    );

    await ChatStorageService.saveMessage(
      chatId: _currentChatId!,
      sender: 'ai',
      text: response,
    );
  } catch (e) {
    final errorText = 'Image analysis failed: $e';

    _controller.addMessage(
      ChatMessage(
        text: errorText,
        user: _aiUser,
        createdAt: DateTime.now(),
      ),
    );
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}


  Future<void> _loadOrCreateChat() async {
    final sessions = await ChatStorageService.getSessions();

    if (widget.initialPrompt != null) {
  final newSession = await ChatStorageService.createSession(
    title: widget.initialTitle ?? 'Study Plan',
  );

  _sessions = await ChatStorageService.getSessions();
  _currentChatId = newSession['chatId'];

  setState(() {});

  WidgetsBinding.instance.addPostFrameCallback((_) {
_startHiddenStudyPrompt();
  });

  return;
}

if (sessions.isEmpty) {
  final newSession = await ChatStorageService.createSession();
      _sessions = [newSession];
      _currentChatId = newSession['chatId'];
    } else {
      _sessions = sessions;
      _currentChatId = sessions.last['chatId'];
    }

    _loadMessagesToController();
    setState(() {});
  }

  void _loadMessagesToController() {
    _controller.clearMessages();

    if (_currentChatId == null) return;

    final session = _sessions.firstWhere(
      (item) => item['chatId'] == _currentChatId,
      orElse: () => null,
    );

    if (session == null) return;

    final messages = session['messages'] as List<dynamic>;

    for (final msg in messages) {
      final sender = msg['sender'];
      final text = msg['text'];

      _controller.addMessage(
        ChatMessage(
          text: text,
          user: sender == 'user' ? _currentUser : _aiUser,
          createdAt: DateTime.tryParse(msg['time'] ?? '') ?? DateTime.now(),
          isMarkdown: sender == 'ai',
        ),
      );
    }
  }

  Future<void> _createNewChat() async {
    final newSession = await ChatStorageService.createSession();

    _sessions = await ChatStorageService.getSessions();
    _currentChatId = newSession['chatId'];

    _controller.clearMessages();

    setState(() {
      _drawerOpen = false;
    });
  }

  Future<void> _selectChat(String chatId) async {
    _sessions = await ChatStorageService.getSessions();
    _currentChatId = chatId;

    _loadMessagesToController();

    setState(() {
      _drawerOpen = false;
    });
  }

  Future<void> _deleteChat(String chatId) async {
    await ChatStorageService.deleteSession(chatId);

    _sessions = await ChatStorageService.getSessions();

    if (_sessions.isEmpty) {
      final newSession = await ChatStorageService.createSession();
      _sessions = [newSession];
      _currentChatId = newSession['chatId'];
    } else {
      _currentChatId = _sessions.last['chatId'];
    }

    _loadMessagesToController();

    setState(() {});
  }

  void _onSendMessage(ChatMessage message) async {
    if (_currentChatId == null) return;

    _controller.addMessage(message);

    await ChatStorageService.saveMessage(
      chatId: _currentChatId!,
      sender: 'user',
      text: message.text,
    );

    _sessions = await ChatStorageService.getSessions();

    setState(() => _isLoading = true);

    try {
      final response = await GeminiService.askGemini(message.text);

      if (!mounted) return;

      _controller.addMessage(
        ChatMessage(
          text: response,
          user: _aiUser,
          createdAt: DateTime.now(),
          isMarkdown: true,
        ),
      );

      await ChatStorageService.saveMessage(
        chatId: _currentChatId!,
        sender: 'ai',
        text: response,
      );

      _sessions = await ChatStorageService.getSessions();
    } catch (e) {
      if (!mounted) return;

      final errorText = 'Sorry, Gemini API failed. Error: $e';

      _controller.addMessage(
        ChatMessage(
          text: errorText,
          user: _aiUser,
          createdAt: DateTime.now(),
        ),
      );

      await ChatStorageService.saveMessage(
        chatId: _currentChatId!,
        sender: 'ai',
        text: errorText,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildChatDrawer(bool isDark) {
    return Container(
      width: 280,
      color: isDark ? const Color(0xFF1C1C2E) : Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.menu),
              title: const Text(
                'Chats',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(() => _drawerOpen = false),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _createNewChat,
                  icon: const Icon(Icons.add),
                  label: const Text('New Chat'),
                ),
              ),
            ),

            const Divider(),

            Expanded(
              child: ListView.builder(
                itemCount: _sessions.length,
                itemBuilder: (context, index) {
                  final session = _sessions[index];
                  final chatId = session['chatId'];
                  final title = session['title'] ?? 'New Chat';
                  final selected = chatId == _currentChatId;

                  return ListTile(
                    selected: selected,
                    leading: const Icon(Icons.chat_bubble_outline),
                    title: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteChat(chatId),
                    ),
                    onTap: () => _selectChat(chatId),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
leading: IconButton(
  icon: const Icon(Icons.arrow_back),
  onPressed: () {
    Navigator.pop(context);
  },
),

actions: [

  IconButton(
  icon: const Icon(Icons.image_outlined),
  tooltip: 'Upload Question Image',
  onPressed: _uploadQuestionImage,
),



  IconButton(
    icon: const Icon(Icons.menu),
    onPressed: () {
      setState(() {
        _drawerOpen = !_drawerOpen;
      });
    },
  ),

  IconButton(
    icon: const Icon(Icons.add),
    tooltip: 'New Chat',
    onPressed: _createNewChat,
  ),

  IconButton(
    icon: const Icon(Icons.delete_outline),
    tooltip: 'Delete Current Chat',
    onPressed: _currentChatId == null
        ? null
        : () => _deleteChat(_currentChatId!),
  ),
],
      ),
body: Stack(
  children: [
    Column(
      children: [
        if (_selectedImageBytes != null)
          Container(
            margin: const EdgeInsets.all(12),
            constraints: const BoxConstraints(maxHeight: 180),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(_selectedImageBytes!),
            ),
          ),

        Expanded(
          child: AiChatWidget(
            maxWidth: 720,
            currentUser: _currentUser,
            aiUser: _aiUser,
            controller: _controller,
            onSendMessage: _onSendMessage,
            loadingConfig: LoadingConfig(
              isLoading: _isLoading,
              loadingIndicator: const LoadingWidget(
                texts: ['Thinking...', 'Studying your question...'],
              ),
            ),
            enableAnimation: false,
            enableMarkdownStreaming: false,
            inputOptions: InputOptions(
              decoration: InputDecoration(
                hintText: 'Ask me anything about your study...',
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                  fontSize: 15,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: isDark
                    ? const Color(0xFF2A2A3A)
                    : const Color(0xFFF2F2F7),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              sendButtonIcon: Icons.arrow_upward_rounded,
              sendButtonColor: const Color(0xFF6366F1),
              sendButtonIconSize: 20,
              sendButtonPadding: const EdgeInsets.all(6),
              textStyle: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ],
    ),

    if (_drawerOpen)
      Positioned.fill(
        child: GestureDetector(
          onTap: () => setState(() => _drawerOpen = false),
          child: Container(color: Colors.black.withOpacity(0.25)),
        ),
      ),

    if (_drawerOpen)
      Positioned(
        left: 0,
        top: 0,
        bottom: 0,
        child: _buildChatDrawer(isDark),
      ),
  ],
),
    );
  }
}