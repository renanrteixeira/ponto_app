import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../user/user_model.dart';

final apiProvider = Provider((ref) {
  final baseUrl =
      dotenv.env['BACKEND_URL'] ?? "http://localhost:8181/ponto/api/";
  return ApiClient(baseUrl: baseUrl);
});

final authProvider = StateNotifierProvider<AuthController, String?>(
  (ref) => AuthController(ref),
);

final currentUserProvider = StateProvider<User?>((ref) => null);

class AuthController extends StateNotifier<String?> {
  final Ref ref;

  AuthController(this.ref) : super(null);

  Future<String> login(String username, String pass) async {
    final api = ref.read(apiProvider);

    final res = await api.dio.post(
      "/token",
      data: {"username": username, "password": pass},
    );

    final token = res.data['token'];

    // Configura o token temporariamente para buscar os dados do usuário
    api.setAuth(token);

    // Busca os dados do usuário pelo username
    User loggedUser;
    try {
      final userRes = await api.dio.get("/user/username=$username");
      loggedUser = User.fromJson(userRes.data);
    } catch (_) {
      api.dio.options.headers.remove("Authorization");
      state = null;
      throw Exception("Erro ao validar usuário. Tente novamente.");
    }

    if (loggedUser.status == 'I') {
      api.dio.options.headers.remove("Authorization");
      state = null;
      throw Exception("Usuário inativo. Contate o administrador.");
    }

    ref.read(currentUserProvider.notifier).state = loggedUser;
    state = token;
    return token;
  }

  void logout() {
    ref.read(currentUserProvider.notifier).state = null;
    state = null;
  }
}
