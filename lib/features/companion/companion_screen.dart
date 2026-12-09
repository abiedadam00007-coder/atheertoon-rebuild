import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/companion/wameed_companion_widget.dart';
import '../../core/services/app_state_controller.dart';
import '../../theme/app_colors.dart';

class CompanionScreen extends StatelessWidget {
  const CompanionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final state = context.watch<AppStateController>();

    return Scaffold(
      appBar: AppBar(title: const Text('رفيقك الذكي: وميض')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: c.border),
              ),
              child: Column(
                children: [
                  WameedCompanionWidget(
                    mood: state.companionMood,
                    bond: state.companionBond,
                    size: 112,
                    onTap: state.interactWithCompanion,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'الحالة: ${state.companionMood}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'مستوى الترابط: ${state.companionBond}% • سلسلة القراءة: ${state.companionStreak} أيام',
                    style: TextStyle(color: c.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: state.interactWithCompanion,
                    icon: const Icon(Icons.favorite_rounded),
                    label: const Text('تفاعل مع وميض (+2 ترابط)'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _TicTacToeArcadeCard(),
          ],
        ),
      ),
    );
  }
}

class _TicTacToeArcadeCard extends StatefulWidget {
  const _TicTacToeArcadeCard();

  @override
  State<_TicTacToeArcadeCard> createState() => _TicTacToeArcadeCardState();
}

class _TicTacToeArcadeCardState extends State<_TicTacToeArcadeCard> {
  final List<String> _board = List.filled(9, '');
  bool _xTurn = true;
  String? _winner;

  void _tapCell(int i) {
    if (_board[i].isNotEmpty || _winner != null) return;
    setState(() {
      _board[i] = _xTurn ? 'X' : 'O';
      _xTurn = !_xTurn;
      _winner = _checkWinner();
    });
  }

  String? _checkWinner() {
    const lines = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6],
    ];
    for (final l in lines) {
      final a = _board[l[0]];
      if (a.isNotEmpty && a == _board[l[1]] && a == _board[l[2]]) return a;
    }
    if (_board.every((e) => e.isNotEmpty)) return 'تعادل';
    return null;
  }

  void _reset() {
    setState(() {
      _board.fillRange(0, 9, '');
      _xTurn = true;
      _winner = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _winner == null
                        ? 'ألعاب وميض • دور ${_xTurn ? 'X' : 'O'}'
                        : 'النتيجة: $_winner',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextButton(onPressed: _reset, child: const Text('إعادة')),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, i) => InkWell(
                      onTap: () => _tapCell(i),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: c.border),
                        ),
                        child: Center(
                          child: Text(
                            _board[i],
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: _board[i] == 'X' ? c.primary : c.secondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
