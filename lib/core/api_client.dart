import 'package:dio/dio.dart';

class ApiClient {
  final Dio dio;

  ApiClient({required String baseUrl})
      : dio = Dio(BaseOptions(baseUrl: baseUrl));

  void setAuth(String token, {String? companyId}) {
    dio.options.headers["Authorization"] = "Bearer $token";
    if (companyId != null && companyId.isNotEmpty) {
      dio.options.headers["X-Company-Id"] = companyId;
    }
  }

  String? get currentCompanyId => dio.options.headers["X-Company-Id"];
}