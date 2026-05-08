import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'typedate_model.dart';
import '../auth/auth_controller.dart';

final typeDateProvider =
    StateNotifierProvider<TypeDateNotifier, AsyncValue<List<TypeDate>>>((ref) {
      return TypeDateNotifier(ref);
    });

class TypeDateNotifier extends StateNotifier<AsyncValue<List<TypeDate>>> {
  final Ref ref;

  TypeDateNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiProvider);
      final res = await api.dio.get("/typedate");
      final data = (res.data as List).map((e) => TypeDate.fromJson(e)).toList();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(TypeDate typeDate) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.post("/typedate", data: typeDate.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(TypeDate typeDate) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.put("/typedate", data: typeDate.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.delete("/typedate/$id");
      await fetch();
    } catch (e) {
      rethrow;
    }
  }
}
