import '../company/company_model.dart';
import '../role/role_model.dart';

class Employee {
  final String? id;
  final String name;
  final DateTime admission;
  final String gender;
  final String status;
  final Role? role;
  final Company? company;
  final String? roleId;
  final String? companyId;

  Employee({
    this.id,
    required this.name,
    required this.admission,
    required this.gender,
    required this.status,
    this.role,
    this.company,
    this.roleId,
    this.companyId,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    final roleJson = json['role'];
    final companyJson = json['company'];

    return Employee(
      id: json['id'],
      name: json['name'] ?? '',
      admission:
          DateTime.tryParse(json['admission']?.toString() ?? '') ??
          DateTime.now(),
      gender: json['gender']?.toString() ?? 'M',
      status: json['status']?.toString() ?? 'A',
      role: roleJson is Map<String, dynamic> ? Role.fromJson(roleJson) : null,
      company: companyJson is Map<String, dynamic>
          ? Company.fromJson(companyJson)
          : null,
      roleId:
          json['roleId']?.toString() ??
          (roleJson is Map<String, dynamic>
              ? roleJson['id']?.toString()
              : null),
      companyId:
          json['companyId']?.toString() ??
          (companyJson is Map<String, dynamic>
              ? companyJson['id']?.toString()
              : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'admission': admission.toIso8601String(),
      'gender': gender,
      'status': status,
      'roleId': roleId ?? role?.id,
      if ((companyId ?? company?.id) != null)
        'companyId': companyId ?? company?.id,
    };
  }
}
