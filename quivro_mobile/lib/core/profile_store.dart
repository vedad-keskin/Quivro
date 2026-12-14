import 'package:shared_preferences/shared_preferences.dart';
import 'avatars.dart';
import 'local_writes.dart';

class PlayerProfile {
  const PlayerProfile({required this.nickname, required this.avatar});

  final String nickname;
  final int avatar;

  bool get isValid => nickname.trim().isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlayerProfile &&
          nickname == other.nickname &&
          avatar == other.avatar;

  @override
  int get hashCode => Object.hash(nickname, avatar);
}

class ActiveRoomSession {
  const ActiveRoomSession({required this.code, required this.playerId});

  final String code;
  final String playerId;
}

class ProfileStore {
  static const _nickKey = 'quivro.nickname';
  static const _avatarKey = 'quivro.avatar';
  static const _activeCodeKey = 'quivro.activeCode';
  static const _activePlayerIdKey = 'quivro.activePlayerId';
  static const _firstOpenKey = 'quivro.firstOpenConsumed';

  /// Claim this launch before Setup saves a new profile. Persist immediately so
  /// an interrupted first visit cannot replay coaching on the next launch.
  Future<bool> claimFirstOpenCoachMarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_firstOpenKey) ?? false) return false;
      final returning =
          prefs.containsKey(_nickKey) || prefs.containsKey('quivro.news.seen');
      final saved = await prefs.setBool(_firstOpenKey, true);
      return saved && !returning;
    } catch (_) {
      // Optional coaching must not block startup or replay after storage errors.
      return false;
    }
  }

  Future<PlayerProfile?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final nickname = prefs.getString(_nickKey);
    if (nickname == null || nickname.trim().isEmpty) return null;
    final avatar = prefs.getInt(_avatarKey) ?? 0;
    return PlayerProfile(
      nickname: nickname.trim(),
      avatar: avatar.clamp(0, avatarCount - 1),
    );
  }

  Future<void> save(
    PlayerProfile profile,
  ) => LocalWrites.run(_nickKey, () async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_nickKey, profile.nickname.trim())) return false;
    return prefs.setInt(_avatarKey, profile.avatar.clamp(0, avatarCount - 1));
  });

  Future<ActiveRoomSession?> loadActiveSession() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_activeCodeKey)?.trim().toUpperCase();
    final playerId = prefs.getString(_activePlayerIdKey)?.trim();
    if (code == null || code.isEmpty || playerId == null || playerId.isEmpty) {
      return null;
    }
    return ActiveRoomSession(code: code, playerId: playerId);
  }

  Future<void> saveActiveSession({
    required String code,
    required String playerId,
  }) => LocalWrites.run(_activeCodeKey, () async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setString(_activeCodeKey, code.trim().toUpperCase()))
      return false;
    return prefs.setString(_activePlayerIdKey, playerId.trim());
  });

  Future<void> clearActiveSession() =>
      LocalWrites.run(_activeCodeKey, () async {
        final prefs = await SharedPreferences.getInstance();
        if (!await prefs.remove(_activeCodeKey)) return false;
        return prefs.remove(_activePlayerIdKey);
      });
}
