import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'user_model.dart';
import '../auth/auth_controller.dart';

final userListProvider =
    StateNotifierProvider<UserNotifier, AsyncValue<List<User>>>((ref) {
      return UserNotifier(ref);
    });

class UserNotifier extends StateNotifier<AsyncValue<List<User>>> {
  final Ref ref;

  UserNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiProvider);
      final res = await api.dio.get("/user");
      final data = (res.data as List).map((e) => User.fromJson(e)).toList();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(User user) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.post("/user", data: user.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(User user) async {
    try {
      final api = ref.read(apiProvider);
      if (user.password == null || user.password!.isEmpty) {
        await api.dio.patch("/user/${user.id}", data: user.toJson());
      } else {
        await api.dio.put("/user", data: user.toJson());
      }
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.delete("/user/$id");
      await fetch();
    } catch (e) {
      rethrow;
    }
  }
}
