// The code in this file sets up the page where users can chat with each other
// to coordinate item pickup or otherwise
//
// Right now just has placeholder text for page to exist
import 'package:flutter/material.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chat')),
      body: const Center(child: Text('This is the Messaging screen')),
    );
  }
}