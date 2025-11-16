enum GroupStatus { active, deleted }

class GroupSummary {
  final String id;
  final String name;
  final String? avatarEmoji;
  final String currencyCode;
  final GroupStatus status;
  final double myBalance;

  const GroupSummary({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.status,
    required this.myBalance,
    this.avatarEmoji,
  });

  factory GroupSummary.fromJson(Map<String, dynamic> json) {
    return GroupSummary(
      id: json['id'].toString(),
      name: json['name'] as String,
      avatarEmoji: json['avatarEmoji'] as String?,
      currencyCode: json['currencyCode'] as String,
      status: (json['status'] as String) == 'ACTIVE'
          ? GroupStatus.active
          : GroupStatus.deleted,
      myBalance: (json['myBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class GroupDetails {
  final String id;
  final String name;
  final String? description;
  final String? avatarEmoji;
  final String currencyCode;
  final GroupStatus status;
  final double myBalance;
  final String ownerUserId;
  final List<GroupMember> members;

  const GroupDetails({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.status,
    required this.myBalance,
    required this.ownerUserId,
    required this.members,
    this.description,
    this.avatarEmoji,
  });

  factory GroupDetails.fromJson(Map<String, dynamic> json) {
    return GroupDetails(
      id: json['id'].toString(),
      name: json['name'] as String,
      description: json['description'] as String?,
      avatarEmoji: json['avatarEmoji'] as String?,
      currencyCode: json['currencyCode'] as String,
      status: (json['status'] as String) == 'ACTIVE'
          ? GroupStatus.active
          : GroupStatus.deleted,
      myBalance: (json['myBalance'] as num?)?.toDouble() ?? 0.0,
      ownerUserId: json['ownerUserId'].toString(),
      members: (json['members'] as List<dynamic>)
          .map((m) => GroupMember.fromJson(m as Map<String, dynamic>))
          .toList(),
    );
  }
}

class GroupMember {
  final String userId;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isOwner;

  const GroupMember({
    required this.userId,
    required this.name,
    required this.email,
    required this.isOwner,
    this.avatarUrl,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      userId: json['userId'].toString(),
      name: json['name'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      isOwner: json['isOwner'] as bool? ?? false,
    );
  }
}
