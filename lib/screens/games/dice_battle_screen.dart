import 'dart:math';
import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/font_utils.dart';
import '../../widgets/glass_card.dart';

class DiceBattleScreen extends StatefulWidget {
  const DiceBattleScreen({super.key});

  @override
  _DiceBattleScreenState createState() => _DiceBattleScreenState();
}

class _DiceBattleScreenState extends State<DiceBattleScreen> {
  int _player1Dice = 1;
  int _player2Dice = 1;
  String _result = '';
  final Random _random = Random();

  void _rollDice() {
    setState(() {
      _player1Dice = _random.nextInt(6) + 1;
      _player2Dice = _random.nextInt(6) + 1;

      if (_player1Dice > _player2Dice) {
        _result = 'Player 1 Wins!';
      } else if (_player2Dice > _player1Dice) {
        _result = 'Player 2 Wins!';
      } else {
        _result = 'It\'s a Draw!';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgGradientStart,
              AppColors.bgGradientMid1,
              AppColors.bgGradientMid2,
              AppColors.bgGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                Text(
                  'Dice Battle',
                  style: FontUtils.titleL(),
                ),
                const SizedBox(height: 30),

                // Dice Area
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildDice('Player 1', _player1Dice),
                    _buildDice('Player 2', _player2Dice),
                  ],
                ),

                const SizedBox(height: 30),

                // Result
                if (_result.isNotEmpty)
                  Text(
                    _result,
                    style: FontUtils.titleM().copyWith(
                      color: AppColors.brandBlue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                const Spacer(),

                // Roll Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _rollDice,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Roll Dice',
                      style: FontUtils.button(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDice(String player, int value) {
    return Column(
      children: [
        Text(
          player,
          style: FontUtils.body().copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Text(
            '🎲',
            style: TextStyle(fontSize: 50),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value.toString(),
          style: FontUtils.titleXL().copyWith(
            color: AppColors.brandBlue,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
