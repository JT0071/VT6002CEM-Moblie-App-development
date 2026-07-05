import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ChatStorageService {
  static const String _key = 'chat_sessions';

  static Future<List<dynamic>> getSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    return raw == null ? [] : jsonDecode(raw);
  }

  static Future<void> saveSessions(List<dynamic> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(sessions));
  }

  static Future<Map<String, dynamic>> createSession({
    String? title,
  }) async {
    final sessions = await getSessions();

    final newSession = {
      'chatId': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title ?? 'New Chat',
      'createdAt': DateTime.now().toIso8601String(),
      'messages': [],
    };

    sessions.add(newSession);
    await saveSessions(sessions);

    return newSession;
  }

  static Future<void> saveMessage({
    required String chatId,
    required String sender,
    required String text,
  }) async {
    final sessions = await getSessions();

    final index = sessions.indexWhere((item) => item['chatId'] == chatId);

    if (index == -1) return;

    final session = sessions[index];

    if ((session['title'] == 'New Chat' || session['title'] == null) &&
        sender == 'user') {
      session['title'] = text.length > 28 ? '${text.substring(0, 28)}...' : text;
    }

    session['messages'].add({
      'sender': sender,
      'text': text,
      'time': DateTime.now().toIso8601String(),
    });

    sessions[index] = session;
    await saveSessions(sessions);
  }

  static Future<void> deleteSession(String chatId) async {
    final sessions = await getSessions();
    sessions.removeWhere((item) => item['chatId'] == chatId);
    await saveSessions(sessions);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
