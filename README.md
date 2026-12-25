# Bouncer

A Flutter bouncing-ball game controlled by tilting the phone. Move the paddle,
keep the ball from reaching the bottom, and destroy all the blocks.

The Flutter app is in the [`bouncer/`](./bouncer) folder.

## Screenshots

| Main menu | Game | Pause menu |
| --- | --- | --- |
| ![Main menu](./screenshots/main-menu.jpeg) | ![Game](./screenshots/game.jpeg) | ![Pause menu](./screenshots/pause-menu.jpeg) |

## How to play

- Tap **Start game** to begin.
- Tilt the phone **right** to move the paddle right, **left** to move it left.
- The ball bounces off the walls, the blocks, and the paddle.
- Each block disappears when hit (+10 points).
- Ball reaches the bottom: **"You lost!"**
- All blocks destroyed: **"You Won!"**
- Tap **Play again** to restart.
- Use the pause button to resume, restart, or quit back to the start screen.

## Run it

Use a **physical Android phone** (emulators have no accelerometer) with
USB debugging enabled.

```sh
cd bouncer
flutter pub get
flutter devices
flutter run -d <device-id>
```

## Code map

```text
bouncer/lib/
  main.dart                    Starts the app
  app.dart                     Theme and root widget
  game/
    game_screen.dart           Score, status, remaining blocks
    game_board.dart            Ball, paddle, blocks, physics, sensor
    game_outcome.dart          playing / won / lost
    board_grid_painter.dart    Background dots
bouncer/test/widget_test.dart  Widget tests (sensor is simulated)
```

## Run the tests

```sh
cd bouncer
flutter test
```
