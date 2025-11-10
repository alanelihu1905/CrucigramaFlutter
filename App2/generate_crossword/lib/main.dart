// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widgets/crossword_puzzle_app.dart';

void main() {
  runApp(
    ProviderScope(
      child: MaterialApp(
        title: 'Crossword Puzzle',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blueGrey,
          brightness: Brightness.light,
          scaffoldBackgroundColor: Colors.transparent,
        ),
        home: const _AppBackdrop(child: CrosswordPuzzleApp()),
      ),
    ),
  );
}

/// Fondo con gradiente sutil
class _AppBackdrop extends StatelessWidget {
  const _AppBackdrop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFFEEF2F6), Color(0xFFE3EAF2)],
        ),
      ),
      child: child,
    );
  }
}
  