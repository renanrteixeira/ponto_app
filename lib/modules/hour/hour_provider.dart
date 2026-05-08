import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'hour_model.dart';
import '../auth/auth_controller.dart';

final hourProvider =
    StateNotifierProvider<HourNotifier, AsyncValue<List<Hour>>>((ref) {
      return HourNotifier(ref);
    });

class HourNotifier extends StateNotifier<AsyncValue<List<Hour>>> {
  final Ref ref;

  HourNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiProvider);
      final res = await api.dio.get("/hour");
      final data = (res.data as List).map((e) => Hour.fromJson(e)).toList();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(Hour hour) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.post("/hour", data: hour.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(Hour hour) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.put("/hour", data: hour.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.delete("/hour/$id");
      await fetch();
    } catch (e) {
      rethrow;
    }
  }
}
