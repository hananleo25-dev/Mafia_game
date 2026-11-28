import 'package:flutter/material.dart';
import '../models/player.dart';
import 'game_screen.dart';

class RevealScreen extends StatefulWidget {
  final List<Player> players;
  const RevealScreen({super.key, required this.players});

  @override
  State<RevealScreen> createState() => _RevealScreenState();
}

class _RevealScreenState extends State<RevealScreen> {
  int _currentIndex = 0;
  bool _isRevealed = false;

  void _nextStep() {
    if (!_isRevealed) {
      setState(() => _isRevealed = true);
      return;
    }

    if (_currentIndex + 1 < widget.players.length) {
      setState(() {
        _currentIndex++;
        _isRevealed = false;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => GameScreen(players: widget.players)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.players[_currentIndex];
    final fellowMafia = widget.players
        .where((p) => p.role == Role.mafia && p.id != player.id)
        .map((p) => p.name)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'اللاعب ${_currentIndex + 1} من ${widget.players.length}',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: const Color(0xFF232946),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFEEC170).withOpacity(0.35)),
                ),
                child: !_isRevealed
                    ? Column(
                        children: [
                          const Icon(Icons.lock_outline, size: 54, color: Color(0xFFEEC170)),
                          const SizedBox(height: 16),
                          const Text('مرّر الهاتف إلى:', style: TextStyle(fontSize: 18)),
                          const SizedBox(height: 8),
                          Text(
                            player.name,
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEEC170),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        children: [
                          Text(player.name, style: const TextStyle(fontSize: 18, color: Colors.white70)),
                          const SizedBox(height: 10),
                          Text(
                            player.role.arabicName,
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEEC170),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            player.role.description,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, height: 1.5),
                          ),
                          if (player.role == Role.mafia && fellowMafia.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text(
                              'زميلك في المافيا: ${fellowMafia.join("، ")}',
                              style: const TextStyle(color: Colors.amberAccent),
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEEC170),
                    foregroundColor: const Color(0xFF121629),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    !_isRevealed
                        ? 'كشف دوري'
                        : (_currentIndex + 1 < widget.players.length
                            ? 'إخفاء وتمرير الهاتف'
                            : 'بدء الجولة'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
