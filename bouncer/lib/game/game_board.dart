import 'dart:async';
import 'dart:math' as math;

import 'package:bouncer/game/board_grid_painter.dart';
import 'package:bouncer/game/game_outcome.dart';
import 'package:bouncer/game/game_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

class GameBoard extends StatefulWidget {
  const GameBoard({
    super.key,
    required this.onScoreChanged,
    required this.onGameOver,
    this.onBlocksChanged,
    this.accelerometerEvents,
    this.isPaused = false,
    this.theme = GameTheme.retro,
  });

  final ValueChanged<int> onScoreChanged;
  final ValueChanged<GameOutcome> onGameOver;
  final ValueChanged<int>? onBlocksChanged;
  final Stream<AccelerometerEvent>? accelerometerEvents;
  final bool isPaused;
  final GameTheme theme;

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  static const _ballSize = 16.0;
  static const _ballSpeedX = 145.0;
  static const _ballSpeedY = 210.0;
  static const _blockColumns = 5;
  static const _blockRows = 4;
  static const _blockGap = 7.0;
  static const _blockStartTop = 26.0;
  static const _blockHorizontalInset = 18.0;
  static const _paddleHeight = 11.0;
  static const _paddleBottomInset = 30.0;
  static const _paddleWidthFactor = 0.3;
  static const _paddleSpeed = 480.0;
  static const _tiltDeadZone = 0.8;
  static const _gravityMagnitude = 9.8;

  late final Ticker _ticker;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  final Set<int> _remainingBlocks = Set<int>.from(
    List<int>.generate(_blockColumns * _blockRows, (index) => index),
  );
  double _boardWidth = 0;
  double _boardHeight = 0;
  double _ballLeft = 0;
  double _ballTop = 0;
  double _paddleLeft = 0;
  double _paddleDirection = 0;
  double _blockHeight = 0;
  double _velocityX = _ballSpeedX;
  double _velocityY = -_ballSpeedY;
  Duration? _lastTick;
  bool _started = false;
  GameOutcome _outcome = GameOutcome.playing;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    _accelerometerSubscription =
        (widget.accelerometerEvents ??
                accelerometerEventStream(
                  samplingPeriod: SensorInterval.gameInterval,
                ))
            .listen(
              _onAccelerometerEvent,
              onError: (Object error, StackTrace stackTrace) {
                debugPrint('Accelerometer stream error: $error');
              },
            );
  }

  @override
  void dispose() {
    _accelerometerSubscription?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPaused == oldWidget.isPaused) return;

    _lastTick = null;
    if (widget.isPaused) {
      _ticker.stop();
    } else if (_started && _outcome == GameOutcome.playing) {
      _ticker.start();
    }
  }

  void _onAccelerometerEvent(AccelerometerEvent event) {
    final horizontalTilt = event.x;
    if (horizontalTilt.abs() <= _tiltDeadZone) {
      _paddleDirection = 0;
      return;
    }

    final tiltOutsideDeadZone =
        (horizontalTilt.abs() - _tiltDeadZone) /
        (_gravityMagnitude - _tiltDeadZone);
    _paddleDirection =
        -horizontalTilt.sign * tiltOutsideDeadZone.clamp(0.0, 1.0).toDouble();
  }

  void _onTick(Duration elapsed) {
    if (_outcome != GameOutcome.playing ||
        _boardWidth <= _ballSize ||
        _boardHeight <= _ballSize) {
      return;
    }

    final previousTick = _lastTick;
    _lastTick = elapsed;
    if (previousTick == null) return;

    final deltaSeconds =
        (elapsed - previousTick).inMicroseconds /
        Duration.microsecondsPerSecond;
    final delta = deltaSeconds.clamp(0.0, 0.05).toDouble();
    final maxLeft = _boardWidth - _ballSize;
    final previousLeft = _ballLeft;
    final previousTop = _ballTop;
    var nextLeft = _ballLeft + _velocityX * delta;
    var nextTop = _ballTop + _velocityY * delta;
    final maxPaddleLeft = _boardWidth * (1 - _paddleWidthFactor);
    _paddleLeft = (_paddleLeft + _paddleDirection * _paddleSpeed * delta)
        .clamp(0.0, maxPaddleLeft)
        .toDouble();

    if (nextLeft < 0) {
      nextLeft = -nextLeft;
      _velocityX = _velocityX.abs();
    } else if (nextLeft > maxLeft) {
      nextLeft = 2 * maxLeft - nextLeft;
      _velocityX = -_velocityX.abs();
    }

    if (nextTop < 0) {
      nextTop = 0;
      _velocityY = _velocityY.abs();
    }

    _checkBlockCollisions(previousLeft, previousTop, nextLeft, nextTop);
    nextTop = _checkPaddleCollision(previousTop, nextLeft, nextTop);

    if (nextTop + _ballSize >= _boardHeight) {
      _finishGame(GameOutcome.lost);
      return;
    }

    if (_remainingBlocks.isEmpty) {
      _finishGame(GameOutcome.won);
      return;
    }

    setState(() {
      _ballLeft = nextLeft.clamp(0.0, maxLeft).toDouble();
      _ballTop = nextTop.clamp(0.0, _boardHeight - _ballSize).toDouble();
    });
  }

  void _checkBlockCollisions(
    double previousLeft,
    double previousTop,
    double nextLeft,
    double nextTop,
  ) {
    final previousBall = Rect.fromLTWH(
      previousLeft,
      previousTop,
      _ballSize,
      _ballSize,
    );
    final nextBall = Rect.fromLTWH(nextLeft, nextTop, _ballSize, _ballSize);
    for (final index in _remainingBlocks.toList()) {
      final block = _blockRect(index);
      if (!nextBall.overlaps(block)) continue;

      if (previousBall.bottom <= block.top ||
          previousBall.top >= block.bottom) {
        _velocityY = -_velocityY;
      } else {
        _velocityX = -_velocityX;
      }
      _remainingBlocks.remove(index);
      _score += 10;
      widget.onScoreChanged(_score);
      widget.onBlocksChanged?.call(_remainingBlocks.length);
      break;
    }
  }

  double _checkPaddleCollision(
    double previousTop,
    double nextLeft,
    double nextTop,
  ) {
    if (_velocityY <= 0) return nextTop;

    final paddleWidth = _boardWidth * _paddleWidthFactor;
    final paddleLeft = _paddleLeft;
    final paddleTop = _boardHeight - _paddleBottomInset - _paddleHeight;
    final previousBottom = previousTop + _ballSize;
    final nextBottom = nextTop + _ballSize;
    final overlapsPaddle =
        nextLeft + _ballSize >= paddleLeft &&
        nextLeft <= paddleLeft + paddleWidth;
    if (overlapsPaddle &&
        previousBottom <= paddleTop &&
        nextBottom >= paddleTop) {
      final ballCenter = nextLeft + _ballSize / 2;
      final paddleCenter = paddleLeft + paddleWidth / 2;
      final hitOffset = ((ballCenter - paddleCenter) / (paddleWidth / 2))
          .clamp(-1.0, 1.0)
          .toDouble();
      final speed = math.sqrt(
        _ballSpeedX * _ballSpeedX + _ballSpeedY * _ballSpeedY,
      );
      final angle = hitOffset * 1.05;
      _velocityX = speed * math.sin(angle);
      _velocityY = -speed * math.cos(angle);
      return paddleTop - _ballSize;
    }
    return nextTop;
  }

  Rect _blockRect(int index) {
    final row = index ~/ _blockColumns;
    final column = index % _blockColumns;
    final slotWidth = (_boardWidth - 2 * _blockHorizontalInset) / _blockColumns;
    final width = slotWidth - (column == _blockColumns - 1 ? 0 : _blockGap);
    return Rect.fromLTWH(
      _blockHorizontalInset + column * slotWidth,
      _blockStartTop + row * (_blockHeight + _blockGap),
      width,
      _blockHeight,
    );
  }

  void _finishGame(GameOutcome outcome) {
    _outcome = outcome;
    _ticker.stop();
    widget.onGameOver(outcome);
    setState(() {});
  }

  void _restart() {
    setState(() {
      _remainingBlocks
        ..clear()
        ..addAll(
          List<int>.generate(_blockColumns * _blockRows, (index) => index),
        );
      _ballLeft = _boardWidth * 0.48;
      _ballTop = _boardHeight * 0.56;
      _paddleLeft = _boardWidth * (1 - _paddleWidthFactor) / 2;
      _velocityX = _ballSpeedX;
      _velocityY = -_ballSpeedY;
      _lastTick = null;
      _score = 0;
      _outcome = GameOutcome.playing;
    });
    widget.onScoreChanged(0);
    widget.onGameOver(GameOutcome.playing);
    widget.onBlocksChanged?.call(_remainingBlocks.length);
    _ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final boardWidth = constraints.maxWidth;
        final boardHeight = constraints.maxHeight;
        final theme = widget.theme;
        final blockColors = theme.blockColors;
        _boardWidth = boardWidth;
        _boardHeight = boardHeight;
        if (!_started) {
          _ballLeft = boardWidth * 0.48;
          _ballTop = boardHeight * 0.56;
          _paddleLeft = boardWidth * (1 - _paddleWidthFactor) / 2;
          _started = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !widget.isPaused) _ticker.start();
          });
        } else {
          _ballLeft = _ballLeft.clamp(0.0, boardWidth - _ballSize).toDouble();
          _ballTop = _ballTop.clamp(0.0, boardHeight - _ballSize).toDouble();
          _paddleLeft = _paddleLeft
              .clamp(0.0, boardWidth * (1 - _paddleWidthFactor))
              .toDouble();
        }

        _blockHeight = (boardHeight * 0.027).clamp(9.0, 14.0).toDouble();
        final slotWidth =
            (boardWidth - 2 * _blockHorizontalInset) / _blockColumns;
        final blockRows = List.generate(
          _blockRows,
          (row) => Row(
            children: List.generate(
              _blockColumns,
              (column) => Expanded(
                child: SizedBox(
                  width: slotWidth,
                  height: _blockHeight,
                  child: _remainingBlocks.contains(row * _blockColumns + column)
                      ? Container(
                          margin: EdgeInsets.only(
                            right: column == _blockColumns - 1 ? 0 : _blockGap,
                          ),
                          decoration: BoxDecoration(
                            color:
                                blockColors[(row + column) %
                                    blockColors.length],
                            borderRadius: BorderRadius.circular(
                              theme.radius(4),
                            ),
                            boxShadow: [
                              if (theme.glow > 0)
                                BoxShadow(
                                  color:
                                      blockColors[(row + column) %
                                              blockColors.length]
                                          .withValues(
                                            alpha: (0.2 * theme.glow).clamp(
                                              0.0,
                                              0.7,
                                            ),
                                          ),
                                  blurRadius: 8 * theme.glow,
                                ),
                            ],
                          ),
                        )
                      : null,
                ),
              ),
            ),
          ),
        );

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(theme.radius(22)),
            border: Border.all(
              color: theme.border,
              width: theme.cornerRadius == 0 ? 3 : 1,
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [theme.boardTop, theme.boardBottom],
            ),
            boxShadow: [
              if (theme.glow > 0)
                BoxShadow(
                  color: theme.accent.withValues(
                    alpha: (0.12 * theme.glow).clamp(0.0, 0.4),
                  ),
                  blurRadius: 16 * theme.glow,
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(theme.radius(20)),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: BoardGridPainter(color: theme.gridDot),
                  ),
                ),
                Positioned(
                  top: _blockStartTop,
                  left: _blockHorizontalInset,
                  right: _blockHorizontalInset,
                  child: Column(
                    children: [
                      for (final row in blockRows) ...[
                        row,
                        const SizedBox(height: _blockGap),
                      ],
                    ],
                  ),
                ),
                if (_outcome != GameOutcome.playing)
                  Positioned.fill(
                    child: ColoredBox(
                      color: theme.background.withValues(alpha: 0.8),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _outcome == GameOutcome.won
                                  ? 'You Won!'
                                  : 'You lost!',
                              style: TextStyle(
                                color: theme.accent,
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 14),
                            FilledButton(
                              onPressed: _restart,
                              style: FilledButton.styleFrom(
                                backgroundColor: theme.accent,
                                foregroundColor: theme.background,
                              ),
                              child: const Text('Play again'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  key: const ValueKey('game-ball'),
                  left: _ballLeft,
                  top: _ballTop,
                  child: Container(
                    width: _ballSize,
                    height: _ballSize,
                    decoration: BoxDecoration(
                      color: theme.ball,
                      shape: theme.cornerRadius == 0
                          ? BoxShape.rectangle
                          : BoxShape.circle,
                      boxShadow: [
                        if (theme.glow > 0)
                          BoxShadow(
                            color: theme.accent.withValues(alpha: 0.75),
                            blurRadius: 18 * theme.glow,
                            spreadRadius: 2,
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  key: const ValueKey('game-paddle'),
                  left: _paddleLeft,
                  bottom: _paddleBottomInset,
                  child: Container(
                    width: boardWidth * _paddleWidthFactor,
                    height: _paddleHeight,
                    decoration: BoxDecoration(
                      color: theme.paddle,
                      borderRadius: BorderRadius.circular(theme.radius(8)),
                      boxShadow: [
                        if (theme.glow > 0)
                          BoxShadow(
                            color: theme.paddle.withValues(
                              alpha: (0.35 * theme.glow).clamp(0.0, 0.9),
                            ),
                            blurRadius: 15 * theme.glow,
                            spreadRadius: 1,
                          ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 12,
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.border,
                        borderRadius: BorderRadius.circular(theme.radius(4)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
