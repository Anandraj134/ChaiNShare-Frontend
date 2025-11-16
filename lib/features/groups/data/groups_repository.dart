import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../auth/application/auth_controller.dart';
import '../domain/group.dart';

class GroupsRepository {
  GroupsRepository({
    required this.apiClient,
  });

  final ApiClient apiClient;

  Future<List<GroupSummary>> fetchGroups() async {
    final resp = await apiClient.get<List<dynamic>>('/groups');
    final data = resp.data ?? <dynamic>[];
    return data
        .map((j) => GroupSummary.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<GroupDetails> fetchGroupDetails(String groupId) async {
    final resp = await apiClient.get<Map<String, dynamic>>('/groups/$groupId');
    return GroupDetails.fromJson(
      resp.data ?? <String, dynamic>{},
    );
  }

  Future<GroupDetails> createGroup({
    required String name,
    String? description,
    String? avatarEmoji,
    required String currencyCode,
  }) async {
    final resp = await apiClient.post<Map<String, dynamic>>(
      '/groups',
      data: {
        'name': name,
        'description': description,
        'avatarEmoji': avatarEmoji,
        'currencyCode': currencyCode,
      },
    );
    return GroupDetails.fromJson(
      resp.data ?? <String, dynamic>{},
    );
  }

  Future<GroupDetails> joinGroupByCode(String code) async {
    final resp = await apiClient.post<Map<String, dynamic>>(
      '/groups/join',
      data: {'code': code},
    );
    return GroupDetails.fromJson(
      resp.data ?? <String, dynamic>{},
    );
  }

  Future<GroupDetails> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? avatarEmoji,
    String? currencyCode,
  }) async {
    final resp = await apiClient.patch<Map<String, dynamic>>(
      '/groups/$groupId',
      data: {
        'name': name,
        'description': description,
        'avatarEmoji': avatarEmoji,
        'currencyCode': currencyCode,
      },
    );
    return GroupDetails.fromJson(
      resp.data ?? <String, dynamic>{},
    );
  }

  Future<void> leaveGroup(String groupId) async {
    await apiClient.post<void>('/groups/$groupId/leave');
  }
}

final groupsRepositoryProvider = Provider<GroupsRepository>((ref) {
  final authState = ref.watch(authControllerProvider);
  return GroupsRepository(
    apiClient: ApiClient(
      baseUrl: 'https://your-backend-url.com',
      jwtProvider: () => authState.user?.jwt,
    ),
  );
});
