import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  ChatUser currentUser = ChatUser(id: "0", firstName: "User");
  ChatUser geminiUser = ChatUser(id: "1", firstName: "Gemini");

  List<ChatMessage> messages = [];

  final Gemini gemini = Gemini.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Gemini Chat"),
      ),
      body: _buildUI(),
    );
  }

  Widget _buildUI() {
    return DashChat(
      currentUser: currentUser,
      onSend: onSend,
      messages: messages,
    );
  }

  /// Called whenever user sends a message
  void onSend(ChatMessage chatMessage) {
    setState(() {
      messages.insert(0, chatMessage);
    });

    // Send to Gemini
    gemini.prompt(parts: [Part.text(chatMessage.text)]).then((value) {
      if (value?.output != null && value!.output!.isNotEmpty) {
        final reply = value.output!;

        final msg = ChatMessage(
          user: geminiUser,
          createdAt: DateTime.now(),
          text: reply,
        );

        setState(() {
          messages.insert(0, msg);
        });
      }
    }).catchError((e) {
      final errMsg = ChatMessage(
        user: geminiUser,
        createdAt: DateTime.now(),
        text: "⚠️ Error: $e",
      );

      setState(() {
        messages.insert(0, errMsg);
      });
    });
  }
}
