import 'package:flutter/material.dart';
import 'play_screen.dart';

// Animated Background Widget
// Smooth, animated diagonal gradient background
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const AnimatedBackground({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 25),
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Alignment> _beginAnimation; // Start alignment
  late final Animation<Alignment> _endAnimation;   // End alignment

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    // Animate from top-right → bottom-left to top-left → bottom-right
    _beginAnimation = AlignmentTween(
      begin: Alignment.topRight,
      end: Alignment.topLeft,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _endAnimation = AlignmentTween(
      begin: Alignment.bottomLeft,
      end: Alignment.bottomRight,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _controller.repeat(reverse: true); // Ping-pong
  }

  @override
  void dispose() {
    _controller.dispose(); // Dispose controller when widget is removed
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: _beginAnimation.value, // Animated start alignment
              end: _endAnimation.value,     // Animated end alignment
              colors: const [
                Color(0xFF000814), // Darkest color
                Color(0xFF000F1A),
                Color(0xFF00153F),
                Color(0xFF002066), // brightest middle color
                Color(0xFF00153F),
                Color(0xFF000F1A),
                Color(0xFF000814), // Darkest color
              ],
              stops: [0.0, 0.1666, 0.3333, 0.5, 0.6666, 0.8333, 1.0],
            ),
          ),
          child: widget.child, // Display the app content on top
        );
      },
    );
  }
}

// Home Page Widget
// Main menu
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _activeOverlay; // Tracks which overlay is currently open

  // Opens an overlay (Collection, Settings, Guide)
  void _openOverlay(String overlay) {
    setState(() => _activeOverlay = overlay);
  }

  // Closes any open overlay
  void _closeOverlay() {
    setState(() => _activeOverlay = null);
  }

  // Builds the overlay content widget
  Widget _buildOverlayContent() {
    Color glowColor;
    String title;

    // Determine which overlay is active and set colors
    switch (_activeOverlay) {
      case 'collection':
        glowColor = Colors.cyanAccent;
        title = 'Collection';
        break;
      case 'settings':
        glowColor = Colors.cyanAccent;
        title = 'Settings';
        break;
      case 'guide':
        glowColor = Colors.cyanAccent;
        title = 'Guide';
        break;
      default:
        glowColor = Colors.white;
        title = 'Unknown';
    }

    return GestureDetector(
      onTap: () {}, // Prevent accidental tap-to-close
      child: Container(
        width: 650,
        height: 400,
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: glowColor, width: 3),
          boxShadow: [
            BoxShadow(
              color: glowColor.withValues(alpha: 0.7),
              blurRadius: 40,
              spreadRadius: 3,
            ),
          ],
        ),
        child: Column(
          children: [
            // Overlay Title and Close Button
            Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: glowColor,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          blurRadius: 25,
                          color: glowColor.withValues(alpha: 0.8),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: IconButton(
                    icon: Icon(Icons.close, color: glowColor, size: 32),
                    onPressed: _closeOverlay,
                    splashRadius: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            // Body content placeholder
            Expanded(
              child: Center(
                child: Text(
                  '$title overlay content',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 20,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Main menu layout
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 30),
                Text(
                  'Roulette',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 50,
                    fontWeight: FontWeight.w400,
                    shadows: [
                      Shadow(
                        blurRadius: 25,
                        color: Colors.cyanAccent.withValues(alpha: 0.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
                // Menu buttons row
                OverflowBar(
                  alignment: MainAxisAlignment.spaceEvenly,
                  overflowAlignment: OverflowBarAlignment.center,
                  overflowSpacing: 12,
                  children: [
                    // ---------------------------------------------
                    // Commented out buttons that are not in use yet
                    // ---------------------------------------------
                    //const ProfileDrawer(),
                    //NeonButton(
                    //  text: 'Collection',
                    //  onPressed: () => _openOverlay('collection'),
                    //),
                    NeonButton(
                      text: 'Play',
                      glowColor: Colors.greenAccent,
                      onPressed: () {
                        // Navigate to the PlayScreen
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PlayScreen()),
                        );
                      },
                    ),
                    //NeonButton(
                    //  text: 'Settings',
                    //  onPressed: () => _openOverlay('settings'),
                    //),
                    //NeonButton(
                    //  text: 'Guide',
                    //  onPressed: () => _openOverlay('guide'),
                    //),
                  ],
                ),
              ],
            ),
            // Overlay layer (shown when _activeOverlay is !null
            if (_activeOverlay != null)
              GestureDetector(
                onTap: _closeOverlay, // Tap outside to close
                child: AnimatedOpacity(
                  opacity: 1,
                  duration: const Duration(milliseconds: 250),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.6),
                    alignment: Alignment.center,
                    child: _buildOverlayContent(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Neon Button
// Custom button with glowing neon effect
class NeonButton extends StatefulWidget {
  final String text;
  final Color glowColor;
  final VoidCallback? onPressed;

  const NeonButton({
    super.key,
    required this.text,
    this.glowColor = Colors.blue,
    this.onPressed,
  });

  @override
  State<NeonButton> createState() => _NeonButtonState();
}

class _NeonButtonState extends State<NeonButton> {
  bool _isHovered = false; // Hover effect (for web/desktop)

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          border: Border.all(color: widget.glowColor, width: 2),
          borderRadius: BorderRadius.circular(10),
          boxShadow: _isHovered
              ? [
            BoxShadow(
              color: widget.glowColor.withValues(alpha: 0.8),
              blurRadius: 20,
              spreadRadius: 2,
            )
          ]
              : [],
        ),
        child: TextButton(
          style: TextButton.styleFrom(
            backgroundColor: Colors.black.withValues(alpha: 0.5),
            fixedSize: const Size(160, 55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: widget.onPressed,
          child: Text(
            widget.text,
            style: TextStyle(
              color: widget.glowColor,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// Profile Drawer
// Dropdown-style drawer to select player profiles
class ProfileDrawer extends StatefulWidget {
  const ProfileDrawer({super.key});

  @override
  State<ProfileDrawer> createState() => _ProfileDrawerState();
}

class _ProfileDrawerState extends State<ProfileDrawer> {
  bool _isOpen = false; // Tracks if drawer is open

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        // Drawer content
        if (_isOpen)
          Positioned(
            bottom: 65,
            child: AnimatedOpacity(
              opacity: _isOpen ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: Container(
                width: 160,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.8),
                  border: Border.all(color: Colors.cyanAccent, width: 2),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyanAccent.withValues(alpha: 0.8),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildProfileItem('Player 1'),
                    const Divider(color: Colors.cyanAccent, thickness: 1),
                    _buildProfileItem('Player 2'),
                    const Divider(color: Colors.cyanAccent, thickness: 1),
                    _buildProfileItem('Player 3'),
                  ],
                ),
              ),
            ),
          ),
        // Button to toggle drawer
        NeonButton(
          text: 'Profiles',
          glowColor: Colors.blue,
          onPressed: () => setState(() => _isOpen = !_isOpen),
        ),
      ],
    );
  }

  // Build individual profile item
  Widget _buildProfileItem(String name) {
    return InkWell(
      onTap: () => setState(() => _isOpen = false),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0),
        child: Text(
          name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            height: 2,
          ),
        ),
      ),
    );
  }
}
