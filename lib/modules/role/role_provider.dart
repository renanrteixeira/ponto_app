import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'role_model.dart';
import '../auth/auth_controller.dart';

final roleProvider =
    StateNotifierProvider<RoleNotifier, AsyncValue<List<Role>>>((ref) {
      return RoleNotifier(ref);
    });

class RoleNotifier extends StateNotifier<AsyncValue<List<Role>>> {
  final Ref ref;

  RoleNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiProvider);
      final res = await api.dio.get("/role");
      final data = (res.data as List).map((e) => Role.fromJson(e)).toList();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(Role role) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.post("/role", data: role.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(Role role) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.put("/role", data: role.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.delete("/role/$id");
      await fetch();
    } catch (e) {
      rethrow;
    }
  }
}
