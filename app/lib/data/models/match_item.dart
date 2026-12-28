enum MatchStatus { upcoming, live, finished }

class MatchItem {
  const MatchItem({
    required this.id,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    this.homeScore,
    this.awayScore,
    required this.homeLogo,
    required this.awayLogo,
    required this.status,
    required this.kickoffTime,
    required this.date,
  });

  final String id;
  final String league;
  final String homeTeam;
  final String awayTeam;
  final int? homeScore;
  final int? awayScore;
  final String homeLogo;
  final String awayLogo;
  final MatchStatus status;
  final DateTime kickoffTime;
  final String date;

  bool get isLive => status == MatchStatus.live;
  bool get isFinished => status == MatchStatus.finished;
  bool get isUpcoming => status == MatchStatus.upcoming;

  bool get isToday {
    final now = DateTime.now();
    return kickoffTime.year == now.year &&
        kickoffTime.month == now.month &&
        kickoffTime.day == now.day;
  }

  String get formattedLocalKickoff {
    final local = kickoffTime.toLocal();
    final hour24 = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = hour24 >= 12 ? 'م' : 'ص';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }

  String get formattedLocalDate {
    final local = kickoffTime.toLocal();
    final now = DateTime.now();
    if (local.year == now.year &&
        local.month == now.month &&
        local.day == now.day) {
      return 'اليوم';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (local.year == tomorrow.year &&
        local.month == tomorrow.month &&
        local.day == tomorrow.day) {
      return 'غداً';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (local.year == yesterday.year &&
        local.month == yesterday.month &&
        local.day == yesterday.day) {
      return 'أمس';
    }
    return '${local.day}/${local.month}';
  }

  static MatchStatus parseStatus(String? raw) {
    switch (raw?.toLowerCase().trim()) {
      case 'live':
        return MatchStatus.live;
      case 'finished':
        return MatchStatus.finished;
      default:
        return MatchStatus.upcoming;
    }
  }

  factory MatchItem.fromJson(Map<String, dynamic> json) {
    final rawKickoff = json['kickoffTime']?.toString() ?? '';
    final parsedKickoff =
        DateTime.tryParse(rawKickoff)?.toLocal() ?? DateTime.now();

    return MatchItem(
      id: json['id']?.toString() ?? '',
      league: (json['league']?.toString() ?? 'مباريات').trim(),
      homeTeam: (json['homeTeam']?.toString() ?? '').trim(),
      awayTeam: (json['awayTeam']?.toString() ?? '').trim(),
      homeScore: _parseScore(json['homeScore']),
      awayScore: _parseScore(json['awayScore']),
      homeLogo: (json['homeLogo']?.toString() ?? '').trim(),
      awayLogo: (json['awayLogo']?.toString() ?? '').trim(),
      status: parseStatus(json['status']?.toString()),
      kickoffTime: parsedKickoff,
      date: (json['date']?.toString() ?? '').trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'league': league,
      'homeTeam': homeTeam,
      'awayTeam': awayTeam,
      'homeScore': homeScore,
      'awayScore': awayScore,
      'homeLogo': homeLogo,
      'awayLogo': awayLogo,
      'status': status.name,
      'kickoffTime': kickoffTime.toUtc().toIso8601String(),
      'date': date,
    };
  }

  static int? _parseScore(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }
}
