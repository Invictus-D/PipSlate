import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/trade_repository.dart';
import '../domain/trade_models.dart';
import 'trades_controller.dart';

/// Reactive stream of custom color-coded tags.
final tagsStreamProvider = StreamProvider<List<TagModel>>((ref) async* {
  await ref.watch(bootstrapProvider.future);
  final repo = ref.watch(tradeRepositoryProvider);
  yield* repo.watchTags();
});

/// Actions for creating, renaming, recoloring, and deleting custom tags.
class TagsActions {
  TagsActions(this._repo);

  final TradeRepository _repo;
  final _uuid = const Uuid();

  Future<TagModel> create({
    required String name,
    required String colorHex,
  }) async {
    final tag = TagModel(id: _uuid.v4(), name: name.trim(), colorHex: colorHex);
    await _repo.saveTag(tag);
    return tag;
  }

  Future<void> update(TagModel tag) {
    return _repo.saveTag(tag.copyWith(name: tag.name.trim()));
  }

  Future<void> delete(String tagId) => _repo.deleteTag(tagId);
}

final tagsActionsProvider = Provider<TagsActions>((ref) {
  return TagsActions(ref.watch(tradeRepositoryProvider));
});
