enum Role { mafia, doctor, detective, governor, citizen }

extension RoleDetails on Role {
  String get arabicName {
    switch (this) {
      case Role.mafia:
        return 'مافيا';
      case Role.doctor:
        return 'دكتور';
      case Role.detective:
        return 'محقق';
      case Role.governor:
        return 'حاكم';
      case Role.citizen:
        return 'مواطن';
    }
  }

  String get description {
    switch (this) {
      case Role.mafia:
        return 'تستيقظ ليلاً لاختيار لاعب لاغتياله مع فريق المافيا.';
      case Role.doctor:
        return 'تستيقظ ليلاً لاختيار لاعب واحد لحمايته من القتل هذه الليلة.';
      case Role.detective:
        return 'تستيقظ ليلاً لكشف هوية لاعب واحد (هل هو مافيا أم لا).';
      case Role.governor:
        return 'تشارك في النقاش والتصويت نهاراً وصوتك مؤثر في حسم القرار.';
      case Role.citizen:
        return 'ابحث عن الأدلة وناقش اللاعبين نهاراً للتصويت ضد المافيا.';
    }
  }
}

class Player {
  final String id;
  final String name;
  final Role role;
  bool isAlive;

  Player({
    required this.id,
    required this.name,
    required this.role,
    this.isAlive = true,
  });
}
