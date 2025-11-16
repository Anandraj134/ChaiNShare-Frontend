import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/groups_repository.dart';
import '../domain/group.dart';
import 'groups_list_controller.dart';

final joinGroupControllerProvider =
    StateNotifierProvider<JoinGroupController, AsyncValue<GroupDetails?>>((ref) {
  return JoinGroupController(ref);
});

class JoinGroupController extends StateNotifier<AsyncValue<GroupDetails?>> {
  JoinGroupController(this.ref) : super(const AsyncData(null));

  final Ref ref;

  Future<void> joinByCode(String code) async {
    state = const AsyncLoading();
    try {
      final repo = ref.read(groupsRepositoryProvider);
      final group = await repo.joinGroupByCode(code);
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
