class Company {
  final String? id;
  final String name;
  final String address;
  final String telephone;

  Company({
    this.id,
    required this.name,
    required this.address,
    required this.telephone,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'],
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      telephone: json['telephone'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'address': address,
      'telephone': telephone,
    };
  }
}
