class TypeDate {
  final String? id;
  final String name;
  final String time;
  final String weekend;

  TypeDate({
    this.id,
    required this.name,
    required this.time,
    required this.weekend,
  });

  factory TypeDate.fromJson(Map<String, dynamic> json) {
    return TypeDate(
      id: json['id'],
      name: json['name'] ?? '',
      time: json['time'] ?? '',
      weekend: json['weekend'] ?? 'N',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'time': time,
      'weekend': weekend,
    };
  }
}
