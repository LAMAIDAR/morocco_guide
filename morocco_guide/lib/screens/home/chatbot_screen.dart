import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../core/app_theme.dart';

// ─── Modèle message ──────────────────────────────────────────────────────────
class ChatMessage {
  final String text;
  final bool isUser;
  final String? mode; // 'ai' | 'local' | 'local_fallback'

  const ChatMessage({required this.text, required this.isUser, this.mode});

  Map<String, dynamic> toJson() => {'text': text, 'isUser': isUser};
}

// ─── Service API chatbot ──────────────────────────────────────────────────────
class ChatService {
  // ⚠️  Remplace par l'IP de ta machine en dev (pas localhost sur Android)
  // Exemple émulateur Android : http://10.0.2.2:3000
  // Exemple réseau local      : http://192.168.1.XX:3000
  static const String _baseUrl = 'http://localhost:8080/chat';

  static Future<Map<String, dynamic>> sendMessage({
    required String message,
    required List<ChatMessage> history,
    required bool useAI,
  }) async {
    final response = await http
        .post(
          Uri.parse(_baseUrl),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'message': message,
            'useAI': useAI,
            // On envoie les 10 derniers messages pour le contexte
            'history': history.takeLast(10).map((m) => m.toJson()).toList(),
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Erreur serveur ${response.statusCode}');
  }
}

// ─── Écran Chatbot ────────────────────────────────────────────────────────────
class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});
  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  bool _isTyping = false;
  bool _useAI = false; // false = mode local, true = mode IA avancée
  String _currentMode =
      ''; // affichage du mode utilisé pour la dernière réponse

  final _messages = <ChatMessage>[
    const ChatMessage(
      text:
          'Salam ! 🇲🇦 Je suis votre guide du Maroc.\n'
          'Posez-moi des questions sur les villes, monuments, restaurants ou hôtels !',
      isUser: false,
    ),
  ];

  // Chips de suggestions rapides
  static const _suggestions = [
    'Que visiter à Marrakech ?',
    'Culture marocaine',
    'Météo au Maroc',
    'Meilleur restaurant à Fès',
    'Transport au Maroc',
    'Hôtel à Chefchaouen',
  ];

  // ── Envoi d'un message ────────────────────────────────────────────────────
  Future<void> _send([String? suggestion]) async {
    final text = suggestion ?? _ctrl.text.trim();
    if (text.isEmpty || _isTyping) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isTyping = true;
    });
    _ctrl.clear();
    _scrollToBottom();

    try {
      final result = await ChatService.sendMessage(
        message: text,
        history: _messages,
        useAI: _useAI,
      );

      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _currentMode = result['mode'] ?? '';
        _messages.add(
          ChatMessage(
            text: result['reply'] ?? 'Erreur de réponse.',
            isUser: false,
            mode: _currentMode,
          ),
        );
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(
          const ChatMessage(
            text:
                '⚠️ Connexion impossible au serveur.\n'
                'Vérifiez que le backend Express est lancé.',
            isUser: false,
            mode: 'error',
          ),
        );
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 120), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Badge mode (IA / Local) ───────────────────────────────────────────────
  Widget _modeBadge(String? mode) {
    if (mode == null || mode.isEmpty) return const SizedBox.shrink();
    final isAi = mode == 'ai';
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isAi ? AppTheme.secondaryLight : AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isAi
              ? AppTheme.secondaryColor.withOpacity(0.65)
              : AppTheme.primaryColor.withOpacity(0.65),
        ),
      ),
      child: Text(
        isAi ? '✨ IA avancée' : '📦 Mode local',
        style: TextStyle(
          fontSize: 10,
          color: isAi ? AppTheme.secondaryColor : AppTheme.primaryColor,
        ),
      ),
    );
  }

  // ── Bulle de message ──────────────────────────────────────────────────────
  Widget _buildBubble(ChatMessage msg) {
    final isUser = msg.isUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            margin: const EdgeInsets.only(bottom: 2),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isUser ? AppTheme.primaryColor : Colors.grey.shade100,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
          // Badge mode sous les messages du bot
          if (!isUser) _modeBadge(msg.mode),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  // ── Indicateur "typing" ───────────────────────────────────────────────────
  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) => _dot(i)),
        ),
      ),
    );
  }

  Widget _dot(int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + index * 150),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.grey.shade400,
        shape: BoxShape.circle,
      ),
    );
  }

  // ── Build principal ───────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              radius: 16,
              child: Icon(
                Icons.smart_toy,
                color: AppTheme.primaryColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            const Text('Guide Morocco AI'),
          ],
        ),
        actions: [
          // Toggle Local / IA dans l'AppBar
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Row(
              children: [
                Text(
                  _useAI ? 'IA' : 'Local',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(width: 4),
                Switch(
                  value: _useAI,
                  activeColor: AppTheme.secondaryColor,
                  onChanged: (val) => setState(() => _useAI = val),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Bandeau mode actif
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            color: _useAI ? AppTheme.secondaryLight : AppTheme.primaryLight,
            child: Text(
              _useAI
                  ? '✨ Mode IA avancée — Réponses enrichies par Claude AI'
                  : '📦 Mode local — Fonctionne sans connexion internet',
              style: TextStyle(
                fontSize: 11,
                color: _useAI ? AppTheme.secondaryColor : AppTheme.primaryColor,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Liste des messages
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == _messages.length) return _buildTypingIndicator();
                return _buildBubble(_messages[i]);
              },
            ),
          ),

          // Chips de suggestions
          if (_messages.length <= 2)
            SizedBox(
              height: 40,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                itemCount: _suggestions.length,
                itemBuilder: (ctx, i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(
                      _suggestions[i],
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _send(_suggestions[i]),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 4),

          // Zone de saisie
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey.shade200)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _send(),
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      hintText: 'Ex: Que visiter à Marrakech ?',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: AppTheme.primaryColor,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 18),
                    onPressed: _send,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }
}

// Extension utilitaire
extension IterableTakeLast<T> on List<T> {
  List<T> takeLast(int n) => length <= n ? this : sublist(length - n);
}
