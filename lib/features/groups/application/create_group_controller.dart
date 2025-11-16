import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/groups_repository.dart';
import '../domain/group.dart';
import 'groups_list_controller.dart';

final createGroupControllerProvider =
    StateNotifierProvider<CreateGroupController, AsyncValue<GroupDetails?>>(
  CreateGroupController.new,
);

class CreateGroupController extends StateNotifier<AsyncValue<GroupDetails?>> {
  CreateGroupController(this.ref) : super(const AsyncData(null));

  final Ref ref;

  Future<void> createGroup({
    required String name,
    String? description,
    String? avatarEmoji,
    required String currencyCode,
  }) async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(groupsRepositoryProvider);
      final group = await repo.createGroup(
        name: name,
        description: description,
        avatarEmoji: avatarEmoji,
        currencyCode: currencyCode,
      );
      await ref.read(groupsListControllerProvider.notifier).refresh();
      state = AsyncData(group);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void reset() {
    state = const AsyncData(null);
  }
}
