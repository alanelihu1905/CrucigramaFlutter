// Copyright 2024 The Flutter Authors.
// BSD-style license in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../config.dart'; // <-- contiene kStudentName y kStudentId
import 'crossword_generator_widget.dart';
import 'crossword_puzzle_widget.dart';
import 'puzzle_completed_widget.dart';

class CrosswordPuzzleApp extends StatelessWidget {
  const CrosswordPuzzleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return _EagerInitialization(
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 8,
          centerTitle: false,
          title: GestureDetector(
            onDoubleTap: () => _showEgg(context), // Easter egg (doble tap)
            child: Text(
              'Crossword Puzzle',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          actions: [
            IconButton(
              tooltip: '⚡',
              onPressed: () => _showEgg(context), // Easter egg (botón oculto)
              icon: const Icon(Icons.bolt_outlined, size: 20),
            ),
            _CrosswordPuzzleAppMenu(),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final workQueueAsync = ref.watch(workQueueProvider);
                        final puzzleSolved = ref.watch(
                          puzzleProvider.select((p) => p.solved),
                        );

                        return workQueueAsync.when(
                          data: (workQueue) {
                            if (puzzleSolved) {
                              return const PuzzleCompletedWidget();
                            }
                            if (workQueue.isCompleted &&
                                workQueue.crossword.characters.isNotEmpty) {
                              return const CrosswordPuzzleWidget();
                            }
                            return const CrosswordGeneratorWidget();
                          },
                          loading: () =>
                              const Center(child: CircularProgressIndicator()),
                          error: (error, stackTrace) =>
                              Center(child: Text('$error')),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEgg(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('👋 ¡Hola!'),
        content: Text('Nombre: $kStudentName\nMatrícula: $kStudentId'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _EagerInitialization extends ConsumerWidget {
  const _EagerInitialization({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(wordListProvider); // precarga del wordlist
    return child;
  }
}

class _CrosswordPuzzleAppMenu extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) => MenuAnchor(
        menuChildren: [
          for (final entry in CrosswordSize.values)
            MenuItemButton(
              onPressed: () => ref.read(sizeProvider.notifier).setSize(entry),
              leadingIcon: entry == ref.watch(sizeProvider)
                  ? const Icon(Icons.radio_button_checked_outlined)
                  : const Icon(Icons.radio_button_unchecked_outlined),
              child: Text(entry.label),
            ),
        ],
        builder: (context, controller, child) => IconButton(
          onPressed: () => controller.open(),
          icon: const Icon(Icons.settings),
        ),
      );
}
