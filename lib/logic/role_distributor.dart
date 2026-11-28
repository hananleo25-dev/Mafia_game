import 'dart:math';
import '../models/player.dart';

class RoleDistributor {
  static List<Player> assignRoles(List<String> playerNames) {
    if (playerNames.length < 5) {
      throw ArgumentError('يجب أن يكون عدد اللاعبين 5 أو أكثر');
    }

    // إذا زاد عدد اللاعبين عن 6 يكون عدد المافيا 2، وإلا 1
    final int mafiaCount = playerNames.length > 6 ? 2 : 1;

    final List<Role> roles = [
      ...List.filled(mafiaCount, Role.mafia),
      Role.governor,
      Role.detective,
      Role.doctor,
    ];

    // الباقي مواطنون (أكثر من واحد عند 6 لاعبين فأكثر، و1 عند 5 لاعبين)
    while (roles.length < playerNames.length) {
      roles.add(Role.citizen);
    }

    roles.shuffle(Random());

    return List.generate(
      playerNames.length,
      (index) => Player(
        id: 'p_$index',
        name: playerNames[index].trim(),
        role: roles[index],
      ),
    );
  }
}
