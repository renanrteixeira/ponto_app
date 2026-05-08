import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';

final apiProvider = Provider((ref) => ApiClient());

final authProvider = StateNotifierProvider<AuthController, String?>(
  (ref) => AuthController(ref),
);

class AuthController extends StateNotifier<String?> {
  final Ref ref;

  AuthController(this.ref) : super(null);

  Future<String> login(String user, String pass) async {
    final api = ref.read(apiProvider);

    final res = await api.dio.post(
      "/token",
      data: {"username": user, "password": pass},
    );

    final token = res.data['token'];

    // Configura o token na API, mas a empresa será setada na UI
    api.setAuth(token);

    state = token;
    return token;
  }

  void logout() {
    state = null;
  }
}
