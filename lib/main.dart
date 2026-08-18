import 'package:flutter/material.dart';

import 'screens/quiz_screen.dart';
import 'state/quiz_controller.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const EndlessLearnApp());
}

class EndlessLearnApp extends StatefulWidget {
  const EndlessLearnApp({super.key});

  @override
  State<EndlessLearnApp> createState() => _EndlessLearnAppState();
}

class _EndlessLearnAppState extends State<EndlessLearnApp> {
  final QuizController _controller = QuizController();

  @override
  void initState() {
    super.initState();
    _controller.init();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Endless Learn',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (!_controller.ready) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          return QuizScreen(controller: _controller);
        },
      ),
    );
  }
}
