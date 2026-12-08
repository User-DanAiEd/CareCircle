import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

class LocalGroup {
  final String id;
  final String name;
  final String code;
  final String ownerId;
  final String createdAt;
  final List<String> memberIds;

  LocalGroup({
    required this.id,
    required this.name,
    required this.code,
    required this.ownerId,
    required this.createdAt,
    required this.memberIds,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'ownerId': ownerId,
        'createdAt': createdAt,
        'memberIds': memberIds,
      };

  factory LocalGroup.fromJson(Map<String, dynamic> json) => LocalGroup(
        id: json['id'] as String,
        name: json['name'] as String,
        code: json['code'] as String,
        ownerId: json['ownerId'] as String,
        createdAt: json['createdAt'] as String,
        memberIds: List<String>.from(json['memberIds'] ?? []),
      );
}

class LocalMessage {
  final String id;
  final String groupId;
  final String authorId;
  final String authorName;
  final String text;
  final String? imageDataUri;
  final String createdAt;

  LocalMessage({
    required this.id,
    required this.groupId,
    required this.authorId,
    required this.authorName,
    required this.text,
    this.imageDataUri,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'groupId': groupId,
        'authorId': authorId,
        'authorName': authorName,
        'text': text,
        'imageDataUri': imageDataUri,
        'createdAt': createdAt,
      };

  factory LocalMessage.fromJson(Map<String, dynamic> json) => LocalMessage(
        id: json['id'] as String,
        groupId: json['groupId'] as String,
        authorId: json['authorId'] as String,
        authorName: json['authorName'] as String,
        text: (json['text'] as String?) ?? '',
        imageDataUri: json['imageDataUri'] as String?,
        createdAt: json['createdAt'] as String,
      );
}

/// Local fallback store for Community & Group Chat when testing without Appwrite.
class LocalCommunityStore {
  LocalCommunityStore._();
  static final instance = LocalCommunityStore._();

  static const _groupsKey = 'demo_community_groups_v1';
  static const _msgsKey = 'demo_community_msgs_v1';

  Future<List<LocalGroup>> _loadAllGroups(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_groupsKey);
    if (raw != null) {
      try {
        final list = jsonDecode(raw) as List<dynamic>;
        return list
            .map((e) => LocalGroup.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      } catch (_) {}
    }

    final now = DateTime.now().toUtc();
    final seeded = [
      LocalGroup(
        id: 'demo-group-1',
        name: 'Family Caregivers Circle',
        code: 'CARE24',
        ownerId: userId,
        createdAt: now.subtract(const Duration(days: 2)).toIso8601String(),
        memberIds: [],
      ),
      LocalGroup(
        id: 'demo-group-2',
        name: 'Penang Senior Support',
        code: 'PENANG',
        ownerId: 'community-host',
        createdAt: now.subtract(const Duration(days: 1)).toIso8601String(),
        memberIds: [userId],
      ),
    ];
    await _saveAllGroups(seeded);
    await _seedInitialMessages();
    return seeded;
  }

  Future<void> _saveAllGroups(List<LocalGroup> groups) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _groupsKey,
      jsonEncode(groups.map((g) => g.toJson()).toList()),
    );
  }

  Future<void> _seedInitialMessages() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_msgsKey)) return;
    final now = DateTime.now().toUtc();
    final seeded = [
      LocalMessage(
        id: 'demo-msg-1',
        groupId: 'demo-group-1',
        authorId: 'community-host',
        authorName: 'CareCircle Bot',
        text: 'Welcome to Family Caregivers Circle! Share updates or photos here.',
        createdAt: now.subtract(const Duration(hours: 2)).toIso8601String(),
      ),
      LocalMessage(
        id: 'demo-msg-2',
        groupId: 'demo-group-2',
        authorId: 'community-host',
        authorName: 'Coordinator',
        text: 'Next Penang elderly home visit is scheduled for Saturday morning.',
        createdAt: now.subtract(const Duration(hours: 1)).toIso8601String(),
      ),
    ];
    await prefs.setString(
      _msgsKey,
      jsonEncode(seeded.map((m) => m.toJson()).toList()),
    );
  }

  Future<List<LocalGroup>> getMyGroups(String userId) async {
    final all = await _loadAllGroups(userId);
    return all
        .where((g) => g.ownerId == userId || g.memberIds.contains(userId))
        .toList();
  }

  Future<List<LocalGroup>> getOwnedGroups(String userId) async {
    final all = await _loadAllGroups(userId);
    return all.where((g) => g.ownerId == userId).toList();
  }

  Future<int> getJoinedCount(String userId) async {
    final all = await _loadAllGroups(userId);
    return all.where((g) => g.memberIds.contains(userId)).length;
  }

  Future<LocalGroup> createGroup(String name, String userId) async {
    final all = await _loadAllGroups(userId);
    final group = LocalGroup(
      id: 'demo-group-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      code: _randCode(),
      ownerId: userId,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      memberIds: [],
    );
    all.add(group);
    await _saveAllGroups(all);
    return group;
  }

  Future<LocalGroup> joinByCode(String code, String userId) async {
    final all = await _loadAllGroups(userId);
    final idx = all.indexWhere((g) => g.code.toUpperCase() == code.toUpperCase());
    if (idx == -1) {
      throw 'Invalid code (try CARE24 or PENANG)';
    }
    final existing = all[idx];
    if (existing.ownerId != userId && !existing.memberIds.contains(userId)) {
      existing.memberIds.add(userId);
      await _saveAllGroups(all);
    }
    return existing;
  }

  Future<void> deleteGroup(String groupId, String userId) async {
    final all = await _loadAllGroups(userId);
    all.removeWhere((g) => g.id == groupId);
    await _saveAllGroups(all);
  }

  Future<List<LocalMessage>> getMessages(String groupId) async {
    final prefs = await SharedPreferences.getInstance();
    await _seedInitialMessages();
    final raw = prefs.getString(_msgsKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      final msgs = list
          .map((e) => LocalMessage.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((m) => m.groupId == groupId)
          .toList();
      msgs.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return msgs;
    } catch (_) {
      return [];
    }
  }

  Future<LocalMessage> addMessage({
    required String groupId,
    required String authorId,
    required String authorName,
    String? text,
    String? imageDataUri,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await _seedInitialMessages();
    final raw = prefs.getString(_msgsKey);
    final List<LocalMessage> all = raw == null
        ? []
        : (jsonDecode(raw) as List<dynamic>)
            .map((e) => LocalMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

    final msg = LocalMessage(
      id: 'demo-msg-${DateTime.now().millisecondsSinceEpoch}',
      groupId: groupId,
      authorId: authorId,
      authorName: authorName,
      text: text ?? '',
      imageDataUri: imageDataUri,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    all.add(msg);
    await prefs.setString(
      _msgsKey,
      jsonEncode(all.map((m) => m.toJson()).toList()),
    );
    return msg;
  }

  String _randCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }
}
