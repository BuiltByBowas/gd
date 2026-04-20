import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../constants.dart';

class HeroTicTacToe extends StatefulWidget {
  const HeroTicTacToe({super.key});

  @override
  State<HeroTicTacToe> createState() => _HeroTicTacToeState();
}

class _HeroTicTacToeState extends State<HeroTicTacToe> {
  List<String> board = List.filled(9, '');
  bool userTurn = true;
  String winner = '';
  List<int> winningLine = [];
  int totalWins = 0;

  void _playMove(int index) {
    if (board[index] != '' || winner != '' || !userTurn) return;

    setState(() {
      board[index] = 'X';
      userTurn = false;
      _checkWinner();
    });

    if (winner == '') {
      Future.delayed(const Duration(milliseconds: 500), _botMove);
    } else if (winner == 'X') {
      _handleWin();
    }
  }

  void _botMove() {
    if (winner != '') return;
    List<int> emptySpots = [];
    for (int i = 0; i < 9; i++) {
      if (board[i] == '') emptySpots.add(i);
    }
    if (emptySpots.isNotEmpty) {
      int move = emptySpots[Random().nextInt(emptySpots.length)];
      setState(() {
        board[move] = 'O';
        userTurn = true;
        _checkWinner();
      });
    }
  }

  void _checkWinner() {
    List<List<int>> lines = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8],
      [0, 3, 6], [1, 4, 7], [2, 5, 8],
      [0, 4, 8], [2, 4, 6]
    ];
    for (var line in lines) {
      if (board[line[0]] != '' && board[line[0]] == board[line[1]] && board[line[1]] == board[line[2]]) {
        winner = board[line[0]];
        winningLine = line;
        return;
      }
    }
    if (!board.contains('')) winner = 'Draw';
  }

  void _handleWin() {
    setState(() {
      if (totalWins < 3) totalWins++;
    });
    context.read<CartProvider>().setDiscount(totalWins * 5.0);
  }

  void _resetGame() {
    setState(() {
      board = List.filled(9, '');
      winner = '';
      winningLine = [];
      userTurn = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
        builder: (context, constraints) {
          // Strict breakpoint sync with Carousel
          final bool isDesktop = constraints.maxWidth > 750;

          return Container(
            width: double.infinity,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            padding: EdgeInsets.all(isDesktop ? 32 : 16),
            child: isDesktop
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // GAME ON THE LEFT
                Expanded(flex: 11, child: Center(child: _buildRightPanel(isDesktop: true))),
                const SizedBox(width: 48),
                // TEXT ON THE RIGHT
                Expanded(flex: 9, child: _buildLeftPanel()),
              ],
            )
                : Center(child: _buildRightPanel(isDesktop: false)),
          );
        }
    );
  }

  // --- MARKETING TEXT (Right Panel on Desktop) ---
  Widget _buildLeftPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: greenColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: const Text('✨ Interactive Challenge', style: TextStyle(color: greenColor, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 20),
        const Text('PLAY & WIN\nDISCOUNTS', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, height: 1.0, letterSpacing: -0.5, color: textColor)),
        const SizedBox(height: 12),
        const Text('Beat our AI bot to stack your discounts. Each win grants you 5% off, up to a massive 15% discount on top tech.', style: TextStyle(fontSize: 15, color: mutedColor, height: 1.5)),
        const SizedBox(height: 32),
        _buildProgressTracker(),
      ],
    );
  }

  Widget _buildProgressTracker() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildScoreNode(1, totalWins >= 1), _buildScoreLine(totalWins >= 1),
        _buildScoreNode(2, totalWins >= 2), _buildScoreLine(totalWins >= 2),
        _buildScoreNode(3, totalWins >= 3),
        const SizedBox(width: 16),
        Text('${totalWins * 5}% OFF', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: totalWins > 0 ? greenColor : mutedColor)),
      ],
    );
  }

  Widget _buildScoreNode(int level, bool isActive) {
    return Container(
      width: 28, height: 28,
      decoration: BoxDecoration(
          color: isActive ? greenColor : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: isActive ? greenColor : borderColor, width: 2),
          boxShadow: isActive ? [BoxShadow(color: greenColor.withOpacity(0.3), blurRadius: 8)] : []
      ),
      child: Center(child: Text('$level', style: TextStyle(color: isActive ? Colors.white : mutedColor, fontWeight: FontWeight.bold, fontSize: 12))),
    );
  }

  Widget _buildScoreLine(bool isActive) {
    return Container(width: 20, height: 3, color: isActive ? greenColor : borderColor);
  }

  // --- GAME BOARD (Left Panel on Desktop / Top on Mobile) ---
  Widget _buildRightPanel({required bool isDesktop}) {
    return Container(
      width: isDesktop ? 280 : double.infinity,
      constraints: const BoxConstraints(maxWidth: 340),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDesktop) ...[
            const Text('PLAY & WIN 15% OFF', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor)),
            const SizedBox(height: 12),
            _buildProgressTracker(),
            const SizedBox(height: 16),
          ],

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              winner == '' ? (userTurn ? "Your Turn (X)" : "Bot is thinking...") : (winner == 'X' ? (totalWins == 3 ? "MAX DISCOUNT!" : "🎉 YOU WON +5%!") : winner == 'Draw' ? "IT'S A DRAW!" : "BOT WINS!"),
              key: ValueKey<String>(winner + userTurn.toString()),
              style: TextStyle(
                color: winner == 'X' ? greenColor : (winner == 'Draw' ? mutedColor : (winner == 'O' ? redColor : textColor)),
                fontWeight: FontWeight.w900, fontSize: isDesktop ? 15 : 13,
              ),
            ),
          ),
          SizedBox(height: isDesktop ? 20 : 12),

          // Forcing a 1.0 aspect ratio ensures the game NEVER stretches into ugly rectangles
          SizedBox(
            width: isDesktop ? 240 : 210,
            height: isDesktop ? 240 : 210,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 1.0
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                bool isWinningCell = winningLine.contains(index);
                bool isEmpty = board[index] == '';
                return GestureDetector(
                  onTap: () => _playMove(index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: isWinningCell ? (winner == 'X' ? greenColor.withOpacity(0.2) : redColor.withOpacity(0.2)) : const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isWinningCell ? (winner == 'X' ? greenColor : redColor) : borderColor, width: isWinningCell ? 2 : 1),
                    ),
                    child: Center(
                      child: AnimatedScale(
                        scale: isEmpty ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.elasticOut,
                        child: Text(board[index], style: TextStyle(fontSize: isDesktop ? 36 : 28, fontWeight: FontWeight.w900, color: board[index] == 'X' ? accentColor : const Color(0xFFfb923c))),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          AnimatedOpacity(
            opacity: winner != '' ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: winner != '' ? ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: totalWins == 3 ? greenColor : textColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 24 : 16, vertical: 10)
                ),
                onPressed: _resetGame,
                icon: Icon(totalWins == 3 ? Icons.check_circle : Icons.play_arrow, size: 18),
                label: Text(totalWins == 3 ? 'Keep Shopping' : 'Play Next Round', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ) : const SizedBox(height: 38),
            ),
          )
        ],
      ),
    );
  }
}