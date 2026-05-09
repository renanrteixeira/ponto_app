import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiClient {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: dotenv.env['BACKEND_URL'] ?? "http://localhost:8182/ponto/api/",
    ),
  );

  void setAuth(String token, {String? companyId}) {
    dio.options.headers["Authorization"] = "Bearer $token";
    if (companyId != null && companyId.isNotEmpty) {
      dio.options.headers["X-Company-Id"] = companyId;
    }
  }

  String? get currentCompanyId => dio.options.headers["X-Company-Id"];
}