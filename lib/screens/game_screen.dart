import 'package:flutter/material.dart';
import '../models/player.dart';
import 'setup_screen.dart';

enum GamePhase { nightMafia, nightDoctor, nightDetective, dayDiscussion }

class GameScreen extends StatefulWidget {
  final List<Player> players;
  const GameScreen({super.key, required this.players});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  GamePhase _phase = GamePhase.nightMafia;
  int _round = 1;

  String? _mafiaTargetId;
  String? _doctorTargetId;
  String? _detectiveResultText;
  String _announcement = 'بدأ الليل في الجولة الأولى.';

  List<Player> get _alivePlayers => widget.players.where((p) => p.isAlive).toList();

  String? _checkWinner() {
    final aliveMafia = _alivePlayers.where((p) => p.role == Role.mafia).length;
    final aliveTown = _alivePlayers.where((p) => p.role != Role.mafia).length;

    if (aliveMafia == 0) {
      return 'فاز فريق المدينة! تم القضاء على جميع أفراد المافيا.';
    }
    if (aliveMafia >= aliveTown) {
      return 'فازت المافيا! سيطرت على المدينة.';
    }
    return null;
  }

  void _handlePlayerTap(Player target) {
    if (!target.isAlive) return;

    if (_phase == GamePhase.nightMafia) {
      setState(() {
        _mafiaTargetId = target.id;
        _phase = GamePhase.nightDoctor;
        _announcement = 'اختارت المافيا هدفاً.. الآن دور الدكتور للحماية.';
      });
    } else if (_phase == GamePhase.nightDoctor) {
      setState(() {
        _doctorTargetId = target.id;
        _phase = GamePhase.nightDetective;
        _announcement = 'اختار الدكتور حماية لاعب.. الآن دور المحقق للكشف.';
      });
    } else if (_phase == GamePhase.nightDetective) {
      final bool isMafia = target.role == Role.mafia;
      setState(() {
        _detectiveResultText = 'نتيجة كشف (${target.name}): ${isMafia ? "مافيا" : "ليس مافيا"}';
        _phase = GamePhase.dayDiscussion;
        _resolveNight();
      });
    }
  }

  void _resolveNight() {
    String nightSummary = 'أشرق الصباح في الجولة $_round. ';

    if (_mafiaTargetId != null) {
      if (_mafiaTargetId == _doctorTargetId) {
        final saved = widget.players.firstWhere((p) => p.id == _mafiaTargetId);
        nightSummary += 'حاولت المافيا استهداف ${saved.name} لكن الدكتور أنقذه!';
      } else {
        final victim = widget.players.firstWhere((p) => p.id == _mafiaTargetId);
        victim.isAlive = false;
        nightSummary += 'تم اغتيال ${victim.name} أثناء الليل.';
      }
    } else {
      nightSummary += 'مرّ الليل بهدوء دون خسائر.';
    }

    _mafiaTargetId = null;
    _doctorTargetId = null;
    _announcement = nightSummary;
    _showWinnerDialogIfAny();
  }

  void _eliminateByVote(Player player) {
    setState(() {
      player.isAlive = false;
      _announcement = 'تم استبعاد ${player.name} بتصويت النهار.';
    });

    if (_showWinnerDialogIfAny()) return;

    setState(() {
      _round++;
      _detectiveResultText = null;
      _phase = GamePhase.nightMafia;
      _announcement = 'حلّ الليل في الجولة $_round. دور المافيا لاختيار هدف.';
    });
  }

  bool _showWinnerDialogIfAny() {
    final winner = _checkWinner();
    if (winner == null) return false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF232946),
        title: const Text('نهاية اللعبة'),
        content: Text(winner, style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const SetupScreen()),
                (_) => false,
              );
            },
            child: const Text('جولة جديدة', style: TextStyle(color: Color(0xFFEEC170))),
          ),
        ],
      ),
    );
    return true;
  }

  String get _phaseTitle {
    switch (_phase) {
      case GamePhase.nightMafia:
        return 'الليل — دور المافيا';
      case GamePhase.nightDoctor:
        return 'الليل — دور الدكتور';
      case GamePhase.nightDetective:
        return 'الليل — دور المحقق';
      case GamePhase.dayDiscussion:
        return 'النهار — النقاش والتصويت';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDay = _phase == GamePhase.dayDiscussion;

    return Scaffold(
      appBar: AppBar(
        title: Text('الجولة $_round • $_phaseTitle'),
        backgroundColor: isDay ? const Color(0xFF2B355B) : const Color(0xFF121629),
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF232946),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(_announcement, style: const TextStyle(fontSize: 15, height: 1.4)),
            ),
            if (_detectiveResultText != null && !isDay) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEC170).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFEEC170)),
                ),
                child: Text(
                  _detectiveResultText!,
                  style: const TextStyle(color: Color(0xFFEEC170), fontWeight: FontWeight.bold),
                ),
              ),
            ],
            const SizedBox(height: 14),
            Text(
              isDay
                  ? 'اختر لاعباً لاستبعاده بالتصويت (يُظهر صوت الحاكم بوضوح أثناء النقاش):'
                  : 'اضغط على اسم اللاعب المناسب لدورك الحالي:',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: widget.players.length,
                itemBuilder: (context, index) {
                  final p = widget.players[index];
                  return Card(
                    color: p.isAlive ? const Color(0xFF232946) : const Color(0xFF191D33),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        p.name,
                        style: TextStyle(
                          decoration: p.isAlive ? null : TextDecoration.lineThrough,
                          color: p.isAlive ? Colors.white : Colors.white38,
                        ),
                      ),
                      subtitle: Text(
                        p.isAlive ? 'على قيد الحياة' : 'مستبعد • الدور: ${p.role.arabicName}',
                        style: TextStyle(
                          color: p.isAlive ? Colors.white60 : const Color(0xFFEEC170),
                        ),
                      ),
                      trailing: p.isAlive
                          ? ElevatedButton(
                              onPressed: isDay
                                  ? () => _eliminateByVote(p)
                                  : () => _handlePlayerTap(p),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEEC170),
                                foregroundColor: const Color(0xFF121629),
                              ),
                              child: Text(isDay ? 'استبعاد' : 'اختيار'),
                            )
                          : null,
                    ),
                  );
                },
              ),
            ),
            if (isDay)
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _round++;
                    _detectiveResultText = null;
                    _phase = GamePhase.nightMafia;
                    _announcement = 'لم يتم استبعاد أحد. بدأ الليل في الجولة $_round.';
                  });
                },
                child: const Text('تخطي التصويت والانتقال لليل'),
              ),
          ],
        ),
      ),
    );
  }
}
