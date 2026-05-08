import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'company_model.dart';
import '../auth/auth_controller.dart';

final companyProvider =
    StateNotifierProvider<CompanyNotifier, AsyncValue<List<Company>>>((ref) {
      return CompanyNotifier(ref);
    });

class CompanyNotifier extends StateNotifier<AsyncValue<List<Company>>> {
  final Ref ref;

  CompanyNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiProvider);
      final res = await api.dio.get("/company");
      final data = (res.data as List).map((e) => Company.fromJson(e)).toList();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(Company company) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.post("/company", data: company.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(Company company) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.put("/company", data: company.toJson());
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.delete("/company/$id");
      await fetch();
    } catch (e) {
      rethrow;
    }
  }
}
