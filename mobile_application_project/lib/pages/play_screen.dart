import 'dart:math';
import 'package:flutter/material.dart';

/// PlayScreen Widget
/// This is the main game screen where users can place bets and spin the roulette wheel
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with SingleTickerProviderStateMixin {
  // Game state variables
  int _balance = 1000;              // Player's current money balance
  int _currentBet = 0;              // The amount of money currently bet
  int? _selectedNumber;             // The number the player has selected (null if none)
  String? _selectedType;            // The bet type selected (Red, Black, Even, Odd)
  String _message = "";             // Message displayed to the player (wins, losses, errors)
  bool _gameOver = false;           // True when the player runs out of money
  bool _isSpinning = false;         // True while the wheel is spinning (prevents multiple spins)
  int? _lastWinningNumber;          // Stores the last winning number to highlight it

  // Animation variables for the spinning wheel
  late AnimationController _wheelController;  // Controls the animation timing
  late Animation<double> _wheelAnimation;     // The actual animation that rotates the wheel

  // Text field controller for the bet input
  final TextEditingController _betController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Initialize the wheel animation controller
    // This controls how long the wheel spins (3 seconds)
    _wheelController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    // Create the rotation animation
    // Goes from 0 to 1, which we multiply by 10*pi to get multiple full rotations
    _wheelAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _wheelController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    // Clean up controllers when the widget is removed from the screen
    _wheelController.dispose();
    _betController.dispose();
    super.dispose();
  }

  /// Handles the main spin logic
  /// This function is called when the player presses the SPIN button
  void _spinWheel() {
    // Don't allow spinning if game is over or already spinning
    if (_gameOver || _isSpinning) return;

    // Get the bet amount from the text field (default to 0 if invalid)
    _currentBet = int.tryParse(_betController.text) ?? 0;

    // Validate the bet before spinning
    if (_currentBet <= 0) {
      setState(() => _message = "Enter a bet amount!");
      return;
    }
    if (_currentBet > _balance) {
      setState(() => _message = "Insufficient balance!");
      return;
    }
    if (_selectedNumber == null && _selectedType == null) {
      setState(() => _message = "Select a number or bet type!");
      return;
    }

    // Start the spin - deduct bet and update UI
    setState(() {
      _isSpinning = true;
      _message = "Spinning...";
      _balance -= _currentBet; // Deduct bet immediately
    });

    // Start the wheel spinning animation
    _wheelController.forward(from: 0);

    // Wait 3 seconds for the animation to finish, then calculate results
    Future.delayed(const Duration(seconds: 3), () {
      // Generate a random winning number (0-36)
      int winningNumber = Random().nextInt(37);

      // Determine properties of the winning number
      bool isRed = _isRedNumber(winningNumber);
      bool isEven = winningNumber != 0 && winningNumber % 2 == 0;

      // Check if the player won and calculate payout
      bool win = false;
      int payout = 0;

      // Check if player bet on a specific number
      if (_selectedNumber != null && _selectedNumber == winningNumber) {
        win = true;
        payout = _currentBet * 36; // 35:1 payout plus original bet returned
      }
      // Check if player bet on a type (Red/Black/Even/Odd)
      else if (_selectedType != null) {
        switch (_selectedType) {
          case 'Red':
            win = isRed;
            break;
          case 'Black':
            win = !isRed && winningNumber != 0; // 0 is green, not black
            break;
          case 'Even':
            win = isEven;
            break;
          case 'Odd':
            win = !isEven && winningNumber != 0; // 0 is neither even nor odd
            break;
        }
        if (win) payout = _currentBet * 2; // 1:1 payout plus original bet returned
      }

      // Update the game state with results
      setState(() {
        _lastWinningNumber = winningNumber;

        if (win) {
          _balance += payout;
          _message = "You Won! Number: $winningNumber (+\$${payout - _currentBet})";
        } else {
          _message = "You Lost! Number: $winningNumber (-\$$_currentBet)";
        }

        // Check if player has run out of money
        if (_balance <= 0) {
          _gameOver = true;
          _message = "Game Over!";
        }

        // Reset selections and allow spinning again
        _selectedNumber = null;
        _selectedType = null;
        _betController.clear();
        _isSpinning = false;
      });
    });
  }

  /// Resets the game to initial state
  /// Called when player clicks RESET GAME button after losing all money
  void _resetGame() {
    setState(() {
      _balance = 1000;
      _gameOver = false;
      _message = "";
      _selectedNumber = null;
      _selectedType = null;
      _currentBet = 0;
      _lastWinningNumber = null;
      _betController.clear();
    });
  }

  /// Sets the bet amount to a predefined value
  /// Called when player clicks one of the quick bet buttons ($10, $50, etc.)
  void _quickBet(int amount) {
    _betController.text = amount.toString();
  }

  /// Checks if a number is red on a roulette wheel
  /// Returns true if the number is red, false if black or green (0)
  bool _isRedNumber(int number) {
    const redNumbers = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36];
    return redNumbers.contains(number);
  }

  /// Builds a button for a specific number on the roulette table
  /// Shows the number and handles selection/highlighting
  Widget _buildNumberButton(int number) {
    final isSelected = _selectedNumber == number;
    final isLastWinner = _lastWinningNumber == number;

    // Determine button color based on roulette wheel colors
    Color color;
    if (number == 0) {
      color = Colors.green.shade700;  // Green for 0
    } else if (_isRedNumber(number)) {
      color = Colors.red.shade700;    // Red numbers
    } else {
      color = Colors.grey.shade900;   // Black numbers
    }

    return Material(
      color: isSelected ? Colors.cyanAccent : color,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        // Handle button press - select this number
        onTap: _isSpinning
            ? null  // Disable button while spinning
            : () {
          setState(() {
            _selectedNumber = number;
            _selectedType = null;  // Clear type selection
            _message = "Bet on: $number";
          });
        },
        borderRadius: BorderRadius.circular(6),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            // Add special border for selected or winning numbers
            border: isSelected
                ? Border.all(color: Colors.cyan, width: 2.5)
                : isLastWinner
                ? Border.all(color: Colors.yellowAccent, width: 2)
                : null,
            // Add glow effect to winning number
            boxShadow: isLastWinner
                ? [
              BoxShadow(
                color: Colors.yellowAccent.withValues(alpha: 0.5),
                blurRadius: 8,
                spreadRadius: 1,
              )
            ]
                : null,
          ),
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a button for bet types (Red, Black, Even, Odd)
  /// These are alternative ways to bet instead of choosing a specific number
  Widget _buildTypeButton(String type) {
    final isSelected = _selectedType == type;

    // Set button color based on bet type
    Color color;
    switch (type) {
      case 'Red':
        color = Colors.red.shade700;
        break;
      case 'Black':
        color = Colors.grey.shade900;
        break;
      case 'Even':
      case 'Odd':
        color = Colors.blueGrey.shade800;
        break;
      default:
        color = Colors.grey;
    }

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected ? Colors.cyanAccent : color,
            foregroundColor: isSelected ? Colors.black : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: isSelected
                  ? const BorderSide(color: Colors.cyan, width: 2.5)
                  : BorderSide.none,
            ),
            elevation: isSelected ? 8 : 2,
          ),
          onPressed: _isSpinning
              ? null  // Disable button while spinning
              : () {
            setState(() {
              _selectedType = type;
              _selectedNumber = null;  // Clear number selection
              _message = "Bet on: $type";
            });
          },
          child: Text(
            type,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a quick bet button with a preset amount
  /// Allows players to quickly enter common bet amounts
  Widget _buildQuickBetButton(int amount) {
    return SizedBox(
      width: 52,
      height: 34,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: Colors.cyanAccent, width: 2),
          backgroundColor: Colors.black.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: _isSpinning ? null : () => _quickBet(amount),
        child: Text(
          '\$$amount',
          style: const TextStyle(
            color: Colors.cyanAccent,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Dismiss keyboard when tapping anywhere on the screen
      // This prevents overflow errors when navigating with keyboard open
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        // Prevent the screen from resizing when keyboard appears
        // This keeps all UI elements in place when typing bet amounts
        resizeToAvoidBottomInset: false,
        body: Container(
          // Gradient background matching the home screen
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Color(0xFF000814),
                Color(0xFF000F1A),
                Color(0xFF00153F),
                Color(0xFF002066),
                Color(0xFF00153F),
                Color(0xFF000F1A),
                Color(0xFF000814),
              ],
              stops: [0.0, 0.1666, 0.3333, 0.5, 0.6666, 0.8333, 1.0],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // TOP BAR - Back button and balance display
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      // Back button to return to home screen
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.cyanAccent, size: 26),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      // Balance display (centered)
                      Expanded(
                        child: Center(
                          child: Text(
                            'Balance: \$$_balance',
                            style: TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              shadows: [
                                Shadow(
                                  blurRadius: 20,
                                  color: Colors.cyanAccent.withValues(alpha: 0.6),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Spacer to keep balance centered
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // MAIN CONTENT - Split screen layout
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // LEFT PANEL - Roulette wheel and message display
                        Expanded(
                          flex: 2,  // Takes 40% of width (2 out of 5 total flex)
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.cyanAccent.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // Roulette wheel with spinning animation
                                Expanded(
                                  child: Center(
                                    child: AnimatedBuilder(
                                      animation: _wheelAnimation,
                                      builder: (context, child) {
                                        return LayoutBuilder(
                                          builder: (context, constraints) {
                                            // Calculate wheel size to fit available space
                                            double size = min(constraints.maxWidth, constraints.maxHeight);
                                            return Transform.rotate(
                                              // Rotate the wheel based on animation value
                                              angle: _wheelAnimation.value * 10 * pi,
                                              child: Container(
                                                width: size,
                                                height: size,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  border: Border.all(color: Colors.cyanAccent, width: 4),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.cyanAccent.withValues(alpha: 0.6),
                                                      blurRadius: 30,
                                                      spreadRadius: 3,
                                                    ),
                                                  ],
                                                ),
                                                child: ClipOval(
                                                  child: Image.asset(
                                                    "assets/roulette_wheel.png",
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                // Message display (shows wins, losses, errors)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    _message,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      // Color changes based on message type
                                      color: _message.contains('Won')
                                          ? Colors.greenAccent
                                          : _message.contains('Lost')
                                          ? Colors.redAccent
                                          : Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          blurRadius: 10,
                                          color: _message.contains('Won')
                                              ? Colors.greenAccent.withValues(alpha: 0.5)
                                              : _message.contains('Lost')
                                              ? Colors.redAccent.withValues(alpha: 0.5)
                                              : Colors.transparent,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // RIGHT PANEL - Betting interface
                        Expanded(
                          flex: 3,  // Takes 60% of width (3 out of 5 total flex)
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: Colors.cyanAccent.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              children: [
                                // BET INPUT ROW - Text field and quick bet buttons
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      "Bet: ",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    // Manual bet input field
                                    SizedBox(
                                      width: 90,
                                      height: 36,
                                      child: TextField(
                                        controller: _betController,
                                        enabled: !_isSpinning,
                                        keyboardType: TextInputType.number,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: "0",
                                          filled: true,
                                          fillColor: Colors.white,
                                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Quick bet buttons for common amounts
                                    _buildQuickBetButton(10),
                                    const SizedBox(width: 4),
                                    _buildQuickBetButton(50),
                                    const SizedBox(width: 4),
                                    _buildQuickBetButton(100),
                                    const SizedBox(width: 4),
                                    _buildQuickBetButton(500),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                // NUMBER GRID - All 37 numbers (0-36) in 3 rows
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, constraints) {
                                      int columns = 13;
                                      double horizontalSpacing = 3;
                                      double verticalSpacing = 3;
                                      double availableWidth = constraints.maxWidth - (horizontalSpacing * (columns - 1));
                                      double buttonWidth = availableWidth / columns;
                                      double buttonHeight = min(buttonWidth * 0.95, 36);

                                      return Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          // Row 1: Numbers 0-12
                                          SizedBox(
                                            height: buttonHeight,
                                            child: Row(
                                              children: List.generate(13, (i) {
                                                return Expanded(
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: horizontalSpacing / 2),
                                                    child: _buildNumberButton(i),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                          SizedBox(height: verticalSpacing),
                                          // Row 2: Numbers 13-25
                                          SizedBox(
                                            height: buttonHeight,
                                            child: Row(
                                              children: List.generate(13, (i) {
                                                return Expanded(
                                                  child: Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: horizontalSpacing / 2),
                                                    child: _buildNumberButton(i + 13),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ),
                                          SizedBox(height: verticalSpacing),
                                          // Row 3: Numbers 26-36 (only 11 numbers, centered)
                                          SizedBox(
                                            height: buttonHeight,
                                            child: Row(
                                              children: [
                                                ...List.generate(11, (i) {
                                                  return Expanded(
                                                    child: Padding(
                                                      padding: EdgeInsets.symmetric(horizontal: horizontalSpacing / 2),
                                                      child: _buildNumberButton(i + 26),
                                                    ),
                                                  );
                                                }),
                                                // Empty spacers to center the 11 buttons
                                                const Spacer(),
                                                const Spacer(),
                                              ],
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // BET TYPE BUTTONS - Red, Black, Even, Odd
                                SizedBox(
                                  height: 48,
                                  child: Row(
                                    children: [
                                      _buildTypeButton('Red'),
                                      _buildTypeButton('Black'),
                                      _buildTypeButton('Even'),
                                      _buildTypeButton('Odd'),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // SPIN/RESET BUTTON - Main action button
                                if (_gameOver)
                                // Show reset button when game is over
                                  ElevatedButton(
                                    onPressed: _resetGame,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orangeAccent,
                                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 8,
                                    ),
                                    child: const Text(
                                      "RESET GAME",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  )
                                else
                                // Show spin button during normal play
                                  ElevatedButton(
                                    onPressed: _isSpinning ? null : _spinWheel,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.greenAccent,
                                      disabledBackgroundColor: Colors.grey.shade700,
                                      padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 8,
                                      shadowColor: Colors.greenAccent.withValues(alpha: 0.5),
                                    ),
                                    child: Text(
                                      _isSpinning ? "SPINNING..." : "SPIN",
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}