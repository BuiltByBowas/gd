import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../providers/app_state_provider.dart';
import '../providers/cart_provider.dart';

// ═══════════════════════════════════════════════════════════════════════════════
//  HeroCarousel
// ═══════════════════════════════════════════════════════════════════════════════

class HeroCarousel extends StatefulWidget {
  const HeroCarousel({super.key});

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _progressController;
  Timer? _timer;
  int _currentPage = 0;
  bool _isHovered = false;

  static const _autoPlayDuration = Duration(seconds: 4);

  final List<Map<String, dynamic>> _slides = [
    {
      'type': 'game',
      'color': const Color(0xFF5b6aff),
    },
    {
      'type': 'video',
      'asset': 'assets/hero/hero1.mp4',
      'color': const Color(0xFFef4444),
      'label': '▶ FEATURED VIDEO',
      'title': 'Next-Gen Performance',
      'description':
      'Experience blazing fast speeds with our newest hardware lineup.',
    },
    {
      'type': 'video',
      'asset': 'assets/hero/hero2.mp4',
      'color': const Color(0xFF10b981),
      'label': '▶ IN ACTION',
      'title': 'Seamless Connectivity',
      'description':
      'Watch how our smart devices sync perfectly with your daily routine.',
    },
    {
      'type': 'image',
      'asset': 'assets/hero/hero3.jpg',
      'color': const Color(0xFFf59e0b),
      'label': '✨ EXCLUSIVE DROP',
      'title': 'Premium Aesthetics',
      'description':
      'Designed to turn heads. Crafted from aerospace-grade aluminum.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressController = AnimationController(
      vsync: this,
      duration: _autoPlayDuration,
    );
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _progressController.forward(from: 0);
    _timer = Timer.periodic(_autoPlayDuration, (timer) {
      if (_isHovered || !mounted) return;
      _pageController.nextPage(
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _progressController.stop();
  }

  void _resumeTimer() {
    _progressController.forward(from: _progressController.value);
    _timer = Timer.periodic(
      Duration(
          milliseconds: ((_autoPlayDuration.inMilliseconds) *
              (1 - _progressController.value))
              .round()),
          (timer) {
        if (!mounted) return;
        _pageController.nextPage(
          duration: const Duration(milliseconds: 650),
          curve: Curves.easeInOutCubic,
        );
        timer.cancel();
        _startTimer();
      },
    );
  }

  void _onPageChanged(int index) {
    if (!mounted) return;
    setState(() => _currentPage = index);
    _progressController.forward(from: 0);
    context.read<AppStateProvider>().updateTheme(
      _slides[index]['color'],
      const Color(0xFFF8FAFC),
    );
  }

  void _goToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 768;
        final height = isDesktop ? 420.0 : 560.0; // Increased to fit avatars comfortably
        final color = _slides[_currentPage]['color'] as Color;

        return MouseRegion(
          onEnter: (_) => setState(() {
            _isHovered = true;
            _pauseTimer();
          }),
          onExit: (_) => setState(() {
            _isHovered = false;
            _resumeTimer();
          }),
          child: Container(
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.28),
                  blurRadius: 32,
                  spreadRadius: -4,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    itemCount: _slides.length,
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) =>
                        _buildSlide(index, isDesktop),
                  ),

                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    height: 80,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.40),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    bottom: 18,
                    left: 0,
                    right: 0,
                    child: _NavigationDots(
                      currentIndex: _currentPage,
                      total: _slides.length,
                      color: color,
                      progressController: _progressController,
                      onDotTap: _goToPage,
                    ),
                  ),

                  if (isDesktop) ...[
                    _NavigationArrow(
                      isLeft: true,
                      isVisible: _isHovered,
                      color: color,
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOutCubic,
                        );
                        _startTimer();
                      },
                    ),
                    _NavigationArrow(
                      isLeft: false,
                      isVisible: _isHovered,
                      color: color,
                      onPressed: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeInOutCubic,
                        );
                        _startTimer();
                      },
                    ),
                  ],

                  Positioned(
                    top: 16,
                    right: 20,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.18), width: 1),
                      ),
                      child: Text(
                        '${_currentPage + 1} / ${_slides.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlide(int index, bool isDesktop) {
    final slide = _slides[index];
    final color = slide['color'] as Color;

    if (slide['type'] == 'game') {
      return DiscountTicTacToeGame(
        primaryColor: color,
        onWin: () {
          // 1. Show the success notification
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Text('🎉', style: TextStyle(fontSize: 20)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '15% OFF unlocked! Automatically applied to orders above ₹499!',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF10b981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              duration: const Duration(seconds: 4),
            ),
          );

          // 2. Automatically smooth scroll down to the products!
          final scrollable = Scrollable.maybeOf(context);
          if (scrollable != null) {
            scrollable.position.animateTo(
              scrollable.position.pixels + 600, // Scrolls down 600px into the products
              duration: const Duration(milliseconds: 1000),
              curve: Curves.easeInOutCubic,
            );
          }
        },
      );
    }

    final Widget mediaWidget = slide['type'] == 'video'
        ? _AutoPlayingVideo(assetPath: slide['asset'])
        : Image.asset(
      slide['asset'],
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
    );

    Widget textContent = _SlideTextContent(
      label: slide['label'],
      title: slide['title'],
      description: slide['description'],
      accentColor: color,
      isDesktop: isDesktop,
    );

    return Container(
      color: Colors.black,
      child: isDesktop
          ? Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 8,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    color.withOpacity(0.18),
                    color.withOpacity(0.08),
                  ],
                ),
              ),
              child: textContent,
            ),
          ),
          Expanded(
            flex: 12,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: mediaWidget,
              ),
            ),
          ),
        ],
      )
          : Column(
        children: [
          Expanded(
            flex: 11,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: mediaWidget,
              ),
            ),
          ),
          Expanded(
            flex: 9,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withOpacity(0.18),
                    color.withOpacity(0.30),
                  ],
                ),
              ),
              child: textContent,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Slide Text Content
// ═══════════════════════════════════════════════════════════════════════════════

class _SlideTextContent extends StatelessWidget {
  final String label;
  final String title;
  final String description;
  final Color accentColor;
  final bool isDesktop;

  const _SlideTextContent({
    required this.label,
    required this.title,
    required this.description,
    required this.accentColor,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 40 : 20,
        isDesktop ? 28 : 16,
        isDesktop ? 24 : 20,
        isDesktop ? 40 : 16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
          ),
          SizedBox(height: isDesktop ? 20 : 12),

          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: isDesktop ? 38 : 24,
              fontWeight: FontWeight.w900,
              height: 1.08,
              letterSpacing: -0.5,
              shadows: const [
                Shadow(
                    color: Color(0x66000000),
                    blurRadius: 8,
                    offset: Offset(0, 2)),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: isDesktop ? 14 : 8),

          Text(
            description,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: isDesktop ? 15 : 13,
              height: 1.5,
              fontWeight: FontWeight.w400,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          if (isDesktop) ...[
            const SizedBox(height: 28),
            _SlideCtaButton(color: accentColor),
          ],
        ],
      ),
    );
  }
}

class _SlideCtaButton extends StatefulWidget {
  final Color color;
  const _SlideCtaButton({required this.color});

  @override
  State<_SlideCtaButton> createState() => _SlideCtaButtonState();
}

class _SlideCtaButtonState extends State<_SlideCtaButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: _hovered ? Colors.white : Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: _hovered
              ? [
            BoxShadow(
              color: Colors.white.withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            )
          ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SHOP NOW',
              style: TextStyle(
                color: _hovered ? widget.color : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              transform: Matrix4.translationValues(
                  _hovered ? 4 : 0, 0, 0),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: _hovered ? widget.color : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Navigation Dots
// ═══════════════════════════════════════════════════════════════════════════════

class _NavigationDots extends StatelessWidget {
  final int currentIndex;
  final int total;
  final Color color;
  final AnimationController progressController;
  final ValueChanged<int> onDotTap;

  const _NavigationDots({
    required this.currentIndex,
    required this.total,
    required this.color,
    required this.progressController,
    required this.onDotTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (index) {
        final isActive = currentIndex == index;
        return GestureDetector(
          onTap: () => onDotTap(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: isActive ? 36 : 8,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              color: Colors.white.withOpacity(isActive ? 0 : 0.45),
            ),
            child: isActive
                ? ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AnimatedBuilder(
                animation: progressController,
                builder: (_, __) => LinearProgressIndicator(
                  value: progressController.value,
                  backgroundColor:
                  Colors.white.withOpacity(0.30),
                  valueColor:
                  AlwaysStoppedAnimation<Color>(color),
                  minHeight: 8,
                ),
              ),
            )
                : null,
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Navigation Arrow
// ═══════════════════════════════════════════════════════════════════════════════

class _NavigationArrow extends StatefulWidget {
  final bool isLeft;
  final bool isVisible;
  final Color color;
  final VoidCallback onPressed;

  const _NavigationArrow({
    required this.isLeft,
    required this.isVisible,
    required this.color,
    required this.onPressed,
  });

  @override
  State<_NavigationArrow> createState() => _NavigationArrowState();
}

class _NavigationArrowState extends State<_NavigationArrow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      bottom: 0,
      left: widget.isLeft ? 12 : null,
      right: widget.isLeft ? null : 12,
      child: Center(
        child: AnimatedOpacity(
          opacity: widget.isVisible ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 200),
          child: MouseRegion(
            onEnter: (_) => setState(() => _hovered = true),
            onExit: (_) => setState(() => _hovered = false),
            child: GestureDetector(
              onTap: widget.onPressed,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _hovered
                      ? widget.color
                      : Colors.black.withOpacity(0.35),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 12,
                    )
                  ],
                ),
                child: Icon(
                  widget.isLeft
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Auto-Playing Video
// ═══════════════════════════════════════════════════════════════════════════════

class _AutoPlayingVideo extends StatefulWidget {
  final String assetPath;
  const _AutoPlayingVideo({required this.assetPath});

  @override
  State<_AutoPlayingVideo> createState() => _AutoPlayingVideoState();
}

class _AutoPlayingVideoState extends State<_AutoPlayingVideo> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    try {
      _controller =
          VideoPlayerController.asset(widget.assetPath);
      await _controller.initialize();
      _controller.setLooping(true);
      _controller.setVolume(0);
      _controller.play();
      if (mounted) setState(() => _initialized = true);
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) return _VideoErrorPlaceholder(path: widget.assetPath);
    if (!_initialized) return _VideoLoadingPlaceholder();

    return AspectRatio(
      aspectRatio: _controller.value.aspectRatio,
      child: VideoPlayer(_controller),
    );
  }
}

class _VideoLoadingPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(
                Colors.white.withOpacity(0.5)),
          ),
        ),
      ),
    );
  }
}

class _VideoErrorPlaceholder extends StatelessWidget {
  final String path;
  const _VideoErrorPlaceholder({required this.path});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_off_rounded,
                color: Colors.white.withOpacity(0.3), size: 36),
            const SizedBox(height: 8),
            Text(
              'Video unavailable',
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Discount Tic-Tac-Toe Game
// ═══════════════════════════════════════════════════════════════════════════════

class DiscountTicTacToeGame extends StatefulWidget {
  final Color primaryColor;
  final VoidCallback onWin;

  const DiscountTicTacToeGame({
    super.key,
    required this.primaryColor,
    required this.onWin,
  });

  @override
  State<DiscountTicTacToeGame> createState() =>
      _DiscountTicTacToeGameState();
}

class _DiscountTicTacToeGameState extends State<DiscountTicTacToeGame>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late List<String> _board;
  late String _currentPlayer;
  int _winCount = 0;
  bool _gameActive = true;
  String? _winner;
  List<int>? _winningLine;

  final List<List<int>> _winningCombinations = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
    [0, 4, 8], [2, 4, 6], //           Diagonals
  ];

  @override
  void initState() {
    super.initState();
    _board = List.generate(9, (_) => '');
    _currentPlayer = 'X';
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onCellTap(int index) {
    if (_board[index].isNotEmpty || !_gameActive || _winner != null || _currentPlayer != 'X') return;

    setState(() {
      _board[index] = 'X';
      _checkWinner();
      if (_gameActive && _winner == null) {
        _currentPlayer = 'O';
        Future.delayed(const Duration(milliseconds: 600), _botMove);
      }
    });
  }

  void _botMove() {
    if (!mounted || !_gameActive || _winner != null) return;

    int move = -1;

    int findBestMove(String player) {
      for (var combo in _winningCombinations) {
        int count = 0;
        int emptyCount = 0;
        int emptyIdx = -1;
        for (int i in combo) {
          if (_board[i] == player) count++;
          else if (_board[i] == '') {
            emptyCount++;
            emptyIdx = i;
          }
        }
        if (count == 2 && emptyCount == 1) return emptyIdx;
      }
      return -1;
    }

    // 1. Try to win (Bot always takes the win if available)
    move = findBestMove('O');

    // 2. Block X from winning (Rigged based on win count)
    if (move == -1) {
      int blockMove = findBestMove('X');
      if (blockMove != -1) {
        if (_winCount == 0) {
          // First game: Bot is "dumb", 80% chance to MISS the block
          if (Random().nextInt(100) > 80) move = blockMove;
        } else {
          // Next games: Medium difficulty, 50% chance to block
          if (Random().nextInt(100) > 50) move = blockMove;
        }
      }
    }

    // 3. Random move if no win/block
    if (move == -1) {
      List<int> emptySpots = [];
      for (int i = 0; i < 9; i++) {
        if (_board[i] == '') emptySpots.add(i);
      }
      if (emptySpots.isNotEmpty) {
        move = emptySpots[Random().nextInt(emptySpots.length)];
      }
    }

    if (move != -1) {
      setState(() {
        _board[move] = 'O';
        _checkWinner();
        if (_gameActive && _winner == null) {
          _currentPlayer = 'X';
        }
      });
    }
  }

  void _checkWinner() {
    for (var combo in _winningCombinations) {
      if (_board[combo[0]] != '' &&
          _board[combo[0]] == _board[combo[1]] &&
          _board[combo[0]] == _board[combo[2]]) {
        setState(() {
          _winner = _board[combo[0]];
          _winningLine = combo;
          _gameActive = false;
        });
        if (_winner == 'X') {
          _winCount++;
          if (_winCount >= 3) {
            widget.onWin();
            context.read<CartProvider>().setDiscount(15.0); // Apply full 15% discount
          } else {
            // Incremental discount
            context.read<CartProvider>().setDiscount(_winCount * 5.0);
          }
        }
        return;
      }
    }
    if (!_board.any((cell) => cell.isEmpty)) {
      setState(() => _gameActive = false);
    }
  }

  void _resetGame() {
    setState(() {
      _board = List.generate(9, (_) => '');
      _currentPlayer = 'X';
      _winner = null;
      _winningLine = null;
      _gameActive = true;
    });
  }

  Widget _buildCell(int index) {
    final mark = _board[index];
    final isWinCell = _winningLine?.contains(index) ?? false;
    final isEmpty = mark.isEmpty;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onCellTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          // FIX 1: Use a standard curve to prevent shadow blur radius underflow
          curve: Curves.easeOut,
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: isWinCell
                ? Colors.white.withOpacity(0.28)
                : isEmpty
                ? Colors.white.withOpacity(0.10)
                : Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isWinCell
                  ? Colors.white.withOpacity(0.9)
                  : Colors.white.withOpacity(0.22),
              width: isWinCell ? 2.5 : 1.5,
            ),
            boxShadow: isWinCell
                ? [
              BoxShadow(
                color: Colors.white.withOpacity(0.2),
                blurRadius: 16, // This is what was crashing during the bouncy animation!
                spreadRadius: 2,
              )
            ]
                : [],
          ),
          child: Center(
            child: mark.isEmpty
                ? null
                : AnimatedScale(
              // FIX 2: Restored the dynamic 0.0 to 1.0 scale so pieces pop in
              scale: isEmpty ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.elasticOut, // Elastic is safe here because scale CAN be negative
              child: Text(
                mark,
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  color: mark == 'X'
                      ? const Color(0xFFFFFFFF)
                      : const Color(0xFFFCA5A5),
                  shadows: const [
                    Shadow(
                      color: Colors.black38,
                      offset: Offset(2, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  // --- NEW: Custom Avatar Builder ---
  Widget _buildAvatar(String url, double leftOffset) {
    return Positioned(
      left: leftOffset,
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withOpacity(0.8), width: 2),
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0,2))],
            image: DecorationImage(image: NetworkImage(url), fit: BoxFit.cover)
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 768;
    final boardSize = isDesktop ? 300.0 : 240.0;

    final bool isDraw = !_gameActive && _winner == null;
    final bool xWins = _winner == 'X';

    return Container(
      decoration: BoxDecoration(
        // ... gradient logic stays the same
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _GridPatternPainter(color: Colors.white.withOpacity(0.05)),
            ),
          ),

          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 32 : 20,
              vertical: 20,
            ),
            child: isDesktop
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: _buildGameInfo(isDesktop)),
                const SizedBox(width: 24),
                _buildBoard(boardSize),
              ],
            )
            // FIX: Wrapped the Column in a SingleChildScrollView so it never overflows!
                : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildGameInfo(isDesktop),
                  const SizedBox(height: 16),
                  _buildBoard(boardSize),
                  const SizedBox(height: 20),
                  _buildStatusArea(xWins, isDraw),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildGameInfo(bool isDesktop) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Top Icon & "15% OFF" Title
        Row(
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (_, __) => Transform.scale(
                scale: 1.0 + _pulseController.value * 0.08,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: Colors.white.withOpacity(0.3), width: 1.5),
                  ),
                  child: const Center(
                    child: Text('🎁', style: TextStyle(fontSize: 22)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'WIN 15% OFF',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  letterSpacing: -0.5,
                  shadows: [Shadow(color: Colors.black26, blurRadius: 8)],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        const Text(
          'Beat the AI 3 times to unlock a flat 15% discount on all orders above ₹499!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),

        // --- NEW: Avatars Row ---
        SizedBox(
          height: 48,
          child: Stack(
            children: [
              _buildAvatar('https://images.unsplash.com/photo-1546868871-7041f2a55e12?w=150&q=80', 0),
              _buildAvatar('https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=150&q=80', 32),
              _buildAvatar('https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=150&q=80', 64),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Progress indicators
        Row(
          children: List.generate(
            3,
                (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.only(right: 8),
              width: i < _winCount ? 36 : 28,
              height: 28,
              decoration: BoxDecoration(
                color: i < _winCount
                    ? Colors.white
                    : Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.white.withOpacity(i < _winCount ? 0.8 : 0.3),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: Text(
                  i < _winCount ? '✓' : '${i + 1}',
                  style: TextStyle(
                    color: i < _winCount
                        ? widget.primaryColor
                        : Colors.white.withOpacity(0.5),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),

        if (isDesktop) ...[
          const SizedBox(height: 24),
          _buildStatusArea(
            !_gameActive && _winner == 'X',
            !_gameActive && _winner == null,
          ),
        ],
      ],
    );
  }

  Widget _buildBoard(double size) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(24),
        border:
        Border.all(color: Colors.white.withOpacity(0.20), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 24,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(child: Row(children: [_buildCell(0), _buildCell(1), _buildCell(2)])),
          Expanded(child: Row(children: [_buildCell(3), _buildCell(4), _buildCell(5)])),
          Expanded(child: Row(children: [_buildCell(6), _buildCell(7), _buildCell(8)])),
        ],
      ),
    );
  }

  Widget _buildStatusArea(bool xWins, bool isDraw) {
    if (!_gameActive || _winner != null) {
      return Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: xWins
                  ? const Color(0xFF10b981)
                  : isDraw
                  ? Colors.orange.shade600
                  : Colors.red.shade700,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: (xWins ? Colors.green : Colors.orange)
                      .withOpacity(0.4),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Text(
              xWins
                  ? '🎉 You Win! $_winCount/3'
                  : isDraw
                  ? '🤝 It\'s a Draw!'
                  : '🤖 Gargi Bot Wins!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: _resetGame,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text(
              'PLAY AGAIN',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: widget.primaryColor,
              padding:
              const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              elevation: 6,
              shadowColor: Colors.black38,
            ),
          ),
        ],
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border:
        Border.all(color: Colors.white.withOpacity(0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _currentPlayer == 'X'
                  ? const Color(0xFFFFFFFF)
                  : const Color(0xFFFCA5A5),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _currentPlayer == 'X' ? 'Your turn (X)' : 'Gargi Bot is thinking...',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
//  Grid Pattern Painter
// ═══════════════════════════════════════════════════════════════════════════════

class _GridPatternPainter extends CustomPainter {
  final Color color;
  const _GridPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    const spacing = 38.0;
    final path = Path();

    for (double x = 0; x <= size.width; x += spacing) {
      path.moveTo(x, 0);
      path.lineTo(x, size.height);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      path.moveTo(0, y);
      path.lineTo(size.width, y);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _GridPatternPainter old) =>
      old.color != color;
}