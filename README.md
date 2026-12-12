# Roulette Mobile App
A neon-themed roulette game built with Flutter. The app provides a focused, landscape-only casino experience with animated wheel spins, direct number betting, common outside bets, preset bet amounts, and balance tracking.
## Features
- **Complete betting interface**
  - Enter a custom wager or choose a quick bet of $10, $50, $100, or $500.
  - Bet on any number from 0 to 36.
  - Bet on Red, Black, Even, or Odd.
  - Number and type selections are mutually exclusive, preventing conflicting bets.
- **Wheel and game feedback**
  - Animated roulette-wheel spin that lasts three seconds.
  - Clear status messages for successful bets, wins, losses, insufficient funds, and missing selections.
  - Last winning number highlighted on the betting table.
- **Payout and balance system**
  - Starts with a $1,000 balance.
  - Straight-number wins pay 35:1.
  - Red, Black, Even, and Odd wins pay 1:1.
  - Zero is green and does not qualify as red, black, even, or odd.
  - Automatically enters game-over mode when the balance reaches zero.
  - Reset restores the starting balance and clears the current table state.
- **Responsive neon UI**
  - Animated diagonal gradient background on the main menu.
  - Cyan, green, red, and black visual styles with glow and highlight effects.
  - Split wheel-and-betting-table layout that adapts to the available screen size.
  - Landscape orientation and immersive sticky fullscreen mode.
  - Numeric keyboard support with tap-anywhere focus dismissal.
## Tech Stack
- Flutter
- Dart
## Getting Started
### Prerequisites
- Flutter SDK
- An Android, iOS, web, or desktop development target supported by your Flutter installation
From the repository root, run:
```bash
cd mobile_application_project
flutter doctor
flutter pub get
flutter run
```
The app targets a landscape layout. On a physical or virtual device, run it in either landscape orientation.
## Project Structure
```text
```text
mobile_application_project/
ÃÄÄ lib/
³   ÃÄÄ main.dart           # App entry point and global screen configuration
³   ÀÄÄ pages/
³       ÃÄÄ home.dart       # Main menu, animated background, and neon controls
³       ÀÄÄ play_screen.dart # Roulette gameplay, betting, payouts, and reset logic
ÀÄÄ assets/
    ÀÄÄ roulette_wheel.png  # Wheel image used during play
```
```
## Gameplay
1. Select **Play** from the main menu.
2. Enter a wager or use one of the quick-bet values.
3. Choose a number or one of the four bet types.
4. Press **Spin**.
5. Wait for the wheel animation to finish and review the result.
6. If the balance reaches zero, press **Reset Game** to start again with $1,000.
