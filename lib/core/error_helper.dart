import 'package:dio/dio.dart';

String apiErrorMessage(Object e) {
  if (e is DioException) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      return data['message'].toString();
    }
    return e.message ?? "Erro desconhecido";
  }
  return e.toString();
}
