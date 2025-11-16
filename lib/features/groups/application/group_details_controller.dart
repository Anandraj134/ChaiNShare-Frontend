import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/groups_repository.dart';
import '../domain/group.dart';

final groupDetailsControllerProvider =
    AutoDisposeAsyncNotifierProviderFamily<GroupDetailsController,
        GroupDetails, String>(GroupDetailsController.new);

class GroupDetailsController
    extends AutoDisposeFamilyAsyncNotifier<GroupDetails, String> {
  @override
  Future<GroupDetails> build(String groupId) async {
    final repo = ref.read(groupsRepositoryProvider);
    return repo.fetchGroupDetails(groupId);
  }

  Future<void> updateGroup({
    required String groupId,
    String? name,
    String? description,
    String? avatarEmoji,
    String? currencyCode,
  }) async {
    final repo = ref.read(groupsRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      return repo.updateGroup(
        groupId: groupId,
        name: name,
        description: description,
        avatarEmoji: avatarEmoji,
        currencyCode: currencyCode,
      );
    });
  }
}
