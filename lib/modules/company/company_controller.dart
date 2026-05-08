import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../auth/auth_controller.dart';
import 'company_model.dart';

final currentCompanyProvider =
    StateNotifierProvider<CurrentCompanyNotifier, Company?>((ref) {
  return CurrentCompanyNotifier(ref);
});

class CurrentCompanyNotifier extends StateNotifier<Company?> {
  final Ref ref;

  CurrentCompanyNotifier(this.ref) : super(null);

  void select(Company company) {
    final api = ref.read(apiProvider);
    final token = ref.read(authProvider);
    if (token != null) {
      api.setAuth(token, companyId: company.id);
    }
    state = company;
  }
}
