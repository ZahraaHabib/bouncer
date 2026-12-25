import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bouncer/app.dart';
import 'package:bouncer/game/game_board.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  testWidgets('shows a minimal start screen before the game', (tester) async {
    await tester.pumpWidget(const BouncerApp());

    expect(find.text('BOUNCER'), findsOneWidget);
    expect(find.text('START GAME'), findsOneWidget);
    expect(find.text('READY TO PLAY?'), findsNothing);
    expect(find.text('0000'), findsNothing);
    expect(find.byIcon(Icons.sports_esports_rounded), findsNothing);
    expect(find.text('Tilt your device to move the paddle'), findsNothing);
    expect(find.text('PLAYING'), findsNothing);
    expect(find.byType(GameBoard), findsNothing);
  });

  testWidgets('start screen lets you pick a style', (tester) async {
    await tester.pumpWidget(const BouncerApp());

    await tester.ensureVisible(find.byKey(const ValueKey('theme-Sunset')));
    await tester.tap(find.byKey(const ValueKey('theme-Sunset')));
    await tester.pump();

    await tester.tap(find.text('START GAME'));
    await tester.pump();
    expect(find.text('SUNSET'), findsOneWidget);
    expect(find.text('0000'), findsOneWidget);
    expect(find.text('Tilt your device to move the paddle'), findsOneWidget);
  });

  testWidgets('ball moves over time', (tester) async {
    await tester.pumpWidget(const BouncerApp());
    await tester.tap(find.text('START GAME'));
    await tester.pump();
    final ball = find.byKey(const ValueKey('game-ball'));
    final initialPosition = tester.getTopLeft(ball);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.getTopLeft(ball), isNot(initialPosition));
  });

  testWidgets('ball destroys blocks and updates score', (tester) async {
    await tester.pumpWidget(const BouncerApp());
    await tester.tap(find.text('START GAME'));
    await tester.pump();

    for (var frame = 0; frame < 40; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.text('0000'), findsNothing);
  });

  testWidgets('pause menu resumes, restarts, and quits to the start screen', (
    tester,
  ) async {
    await tester.pumpWidget(const BouncerApp());
    await tester.tap(find.text('START GAME'));
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('pause-game')));
    await tester.pump();
    expect(find.text('RESUME'), findsOneWidget);
    expect(find.text('PAUSED'), findsNothing);
    final ball = find.byKey(const ValueKey('game-ball'));
    final pausedBallPosition = tester.getTopLeft(ball);
    for (var frame = 0; frame < 10; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(tester.getTopLeft(ball), pausedBallPosition);

    await tester.tap(find.text('RESUME'));
    await tester.pump();
    expect(find.text('RESUME'), findsNothing);
    expect(find.text('PLAYING'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('pause-game')));
    await tester.pump();
    await tester.tap(find.text('RESTART'));
    await tester.pump();
    expect(find.text('0000'), findsOneWidget);
    expect(find.text('CLEAR ALL BLOCKS'), findsNothing);
    expect(find.text('PAUSED'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('pause-game')));
    await tester.pump();
    await tester.tap(find.text('QUIT TO MENU'));
    await tester.pump();
    expect(find.text('START GAME'), findsOneWidget);
    expect(find.byType(GameBoard), findsNothing);
  });

  testWidgets('accelerometer tilt moves paddle and respects board edges', (
    tester,
  ) async {
    final accelerometerEvents = StreamController<AccelerometerEvent>();
    addTearDown(accelerometerEvents.close);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GameBoard(
            onScoreChanged: (_) {},
            onGameOver: (_) {},
            accelerometerEvents: accelerometerEvents.stream,
          ),
        ),
      ),
    );

    final paddle = find.byKey(const ValueKey('game-paddle'));
    final board = find.byType(GameBoard);
    final boardWidth = tester.getSize(board).width;
    final initialLeft = tester.getTopLeft(paddle).dx;

    accelerometerEvents.add(AccelerometerEvent(-9.8, 0, 0, DateTime.now()));
    await tester.pump();
    for (var frame = 0; frame < 20; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    final rightEdgeLeft = tester.getTopLeft(paddle).dx;
    expect(rightEdgeLeft, greaterThan(initialLeft));
    expect(rightEdgeLeft, closeTo(boardWidth * 0.7, 6));

    accelerometerEvents.add(AccelerometerEvent(9.8, 0, 0, DateTime.now()));
    await tester.pump();
    for (var frame = 0; frame < 5; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(tester.getTopLeft(paddle).dx, lessThan(rightEdgeLeft));
    expect(tester.getTopLeft(paddle).dx, greaterThanOrEqualTo(0));
  });
}
