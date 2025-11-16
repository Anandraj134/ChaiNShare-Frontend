import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/groups_repository.dart';
import '../domain/group.dart';

final groupsListControllerProvider =
    AutoDisposeAsyncNotifierProvider<GroupsListController, List<GroupSummary>>(
  GroupsListController.new,
);

class GroupsListController
    extends AutoDisposeAsyncNotifier<List<GroupSummary>> {
  @override
  Future<List<GroupSummary>> build() async {
    final repo = ref.read(groupsRepositoryProvider);
    return repo.fetchGroups();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(groupsRepositoryProvider);
      return repo.fetchGroups();
    });
  }
}
