import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'employee_model.dart';
import '../auth/auth_controller.dart';

final employeeProvider =
    StateNotifierProvider<EmployeeNotifier, AsyncValue<List<Employee>>>((ref) {
      return EmployeeNotifier(ref);
    });

class EmployeeNotifier extends StateNotifier<AsyncValue<List<Employee>>> {
  final Ref ref;

  EmployeeNotifier(this.ref) : super(const AsyncValue.loading()) {
    fetch();
  }

  Future<void> fetch() async {
    state = const AsyncValue.loading();
    try {
      final api = ref.read(apiProvider);
      final res = await api.dio.get("/employee");
      final data = (res.data as List).map((e) => Employee.fromJson(e)).toList();
      state = AsyncValue.data(data);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> add(Employee employee) async {
    try {
      final api = ref.read(apiProvider);
      final data = employee.toJson();
      if (api.currentCompanyId != null) {
        data['companyId'] = api.currentCompanyId;
      }
      await api.dio.post("/employee", data: data);
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> update(Employee employee) async {
    try {
      final api = ref.read(apiProvider);
      final data = employee.toJson();
      if (api.currentCompanyId != null) {
        data['companyId'] = api.currentCompanyId;
      }
      await api.dio.put("/employee", data: data);
      await fetch();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> delete(String id) async {
    try {
      final api = ref.read(apiProvider);
      await api.dio.delete("/employee/$id");
      await fetch();
    } catch (e) {
      rethrow;
    }
  }
}
