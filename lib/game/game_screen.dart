import 'package:bouncer/game/game_board.dart';
import 'package:bouncer/game/game_outcome.dart';
import 'package:bouncer/game/game_theme.dart';
import 'package:flutter/material.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GameTheme _theme = GameTheme.retro;
  Color get _mint => _theme.accent;
  Color get _muted => _theme.muted;

  int _score = 0;
  GameOutcome _outcome = GameOutcome.playing;
  bool _started = false;
  bool _isPaused = false;
  int _gameKey = 0;

  void _updateScore(int score) {
    setState(() => _score = score);
  }

  void _updateOutcome(GameOutcome outcome) {
    setState(() => _outcome = outcome);
  }

  void _startGame() {
    setState(() {
      _started = true;
      _isPaused = false;
      _score = 0;
      _outcome = GameOutcome.playing;
    });
  }

  void _restartGame() {
    setState(() {
      _gameKey++;
      _isPaused = false;
      _score = 0;
      _outcome = GameOutcome.playing;
    });
  }

  void _quitGame() {
    setState(() {
      _started = false;
      _isPaused = false;
      _score = 0;
      _outcome = GameOutcome.playing;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _theme.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          child: _started
              ? Stack(
                  children: [
                    Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 16),
                        Expanded(
                          child: GameBoard(
                            key: ValueKey(_gameKey),
                            isPaused: _isPaused,
                            theme: _theme,
                            onScoreChanged: _updateScore,
                            onGameOver: _updateOutcome,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildFooter(),
                      ],
                    ),
                    if (_isPaused) _buildPauseMenu(),
                  ],
                )
              : _buildStartScreen(),
        ),
      ),
    );
  }

  Widget _buildStartScreen() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(child: _buildStartContent()),
        ),
      ),
    );
  }

  Widget _buildStartContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 6),
          child: Text(
            'BOUNCER',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 38,
              fontWeight: FontWeight.w900,
              letterSpacing: 6,
            ),
          ),
        ),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: _startGame,
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('START GAME'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(190, 54),
            backgroundColor: _mint,
            foregroundColor: _theme.background,
            textStyle: const TextStyle(
              fontWeight: FontWeight.w900,
              letterSpacing: 1.2,
            ),
          ),
        ),
        const SizedBox(height: 30),
        _buildThemePicker(),
      ],
    );
  }

  Widget _buildThemePicker() {
    return Column(
      children: [
        Text(
          'STYLE',
          style: TextStyle(
            color: _muted,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.7,
          ),
        ),
        const SizedBox(height: 10),
        for (final theme in GameTheme.all)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              width: 270,
              child: OutlinedButton(
                key: ValueKey('theme-${theme.name}'),
                onPressed: () => setState(() => _theme = theme),
                style: OutlinedButton.styleFrom(
                  backgroundColor: identical(theme, _theme)
                      ? theme.accent
                      : theme.surface,
                  foregroundColor: identical(theme, _theme)
                      ? theme.background
                      : Colors.white,
                  side: BorderSide(color: theme.border),
                  minimumSize: const Size.fromHeight(44),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      backgroundColor: identical(theme, _theme)
                          ? theme.background
                          : theme.accent,
                      radius: 6,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        theme.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPauseMenu() {
    return Positioned.fill(
      child: ColoredBox(
        color: _theme.background.withValues(alpha: 0.9),
        child: Center(
          child: Container(
            width: 280,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: _theme.surface,
              borderRadius: BorderRadius.circular(_theme.radius(22)),
              border: Border.all(color: _theme.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => setState(() => _isPaused = false),
                    child: const Text('RESUME'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _restartGame,
                    child: const Text('RESTART'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: _quitGame,
                    child: const Text('QUIT TO MENU'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({bool showPauseButton = true}) {
    return Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'BOUNCER',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 2.2,
              ),
            ),
            Text(
              _theme.name.toUpperCase(),
              style: TextStyle(
                color: _muted,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.7,
              ),
            ),
          ],
        ),
        const Spacer(),
        if (showPauseButton) ...[
          IconButton(
            key: const ValueKey('pause-game'),
            tooltip: 'Pause game',
            onPressed: _outcome == GameOutcome.playing
                ? () => setState(() => _isPaused = true)
                : null,
            icon: const Icon(Icons.pause_rounded),
          ),
          const SizedBox(width: 4),
        ],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _theme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _theme.border),
          ),
          child: Text(
            _score.toString().padLeft(4, '0'),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.screen_rotation_alt_rounded, color: _muted, size: 17),
        const SizedBox(width: 8),
        Text(
          'Tilt your device to move the paddle',
          style: TextStyle(
            color: _muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
