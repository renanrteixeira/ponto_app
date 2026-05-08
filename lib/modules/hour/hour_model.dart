import '../employees/employee_model.dart';
import '../typedate/typedate_model.dart';

class Hour {
  final String? id;
  final Employee? employee;
  final String employeeId;
  final DateTime date;
  final int isNegative;
  final TypeDate? typeDate;
  final String typeDateId;
  final String enterMorning;
  final String exitMorning;
  final String enterAfternoon;
  final String exitAfternoon;
  final String enterOvertime;
  final String exitOvertime;
  final String balance;

  Hour({
    this.id,
    this.employee,
    required this.employeeId,
    required this.date,
    this.isNegative = 0,
    this.typeDate,
    required this.typeDateId,
    required this.enterMorning,
    required this.exitMorning,
    required this.enterAfternoon,
    required this.exitAfternoon,
    required this.enterOvertime,
    required this.exitOvertime,
    this.balance = '',
  });

  factory Hour.fromJson(Map<String, dynamic> json) {
    final employeeJson = json['employee'];
    final typeDateJson = json['typeDate'];

    return Hour(
      id: json['id'],
      employee: employeeJson is Map<String, dynamic>
          ? Employee.fromJson(employeeJson)
          : null,
      employeeId:
          json['employeeId']?.toString() ??
          (employeeJson is Map<String, dynamic>
              ? employeeJson['id']?.toString()
              : '') ??
          '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      isNegative: int.tryParse(json['isNegative']?.toString() ?? '') ?? 0,
      typeDate: typeDateJson is Map<String, dynamic>
          ? TypeDate.fromJson(typeDateJson)
          : null,
      typeDateId:
          json['typeDateId']?.toString() ??
          (typeDateJson is Map<String, dynamic>
              ? typeDateJson['id']?.toString()
              : '') ??
          '',
      enterMorning: json['enterMorning']?.toString() ?? '00:00:00',
      exitMorning: json['exitMorning']?.toString() ?? '00:00:00',
      enterAfternoon: json['enterAfternoon']?.toString() ?? '00:00:00',
      exitAfternoon: json['exitAfternoon']?.toString() ?? '00:00:00',
      enterOvertime: json['enterOvertime']?.toString() ?? '00:00:00',
      exitOvertime: json['exitOvertime']?.toString() ?? '00:00:00',
      balance: json['balance']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'employeeId': employeeId,
      'date': _dateToIso8601WithOffset(date),
      'typeDateId': typeDateId,
      'enterMorning': enterMorning,
      'exitMorning': exitMorning,
      'enterAfternoon': enterAfternoon,
      'exitAfternoon': exitAfternoon,
      'enterOvertime': enterOvertime,
      'exitOvertime': exitOvertime,
    };
  }

  DateTime get start => _combineDateAndTime(date, enterMorning);

  DateTime get end {
    final lastExit = exitOvertime != '00:00:00' ? exitOvertime : exitAfternoon;
    return _combineDateAndTime(date, lastExit);
  }

  double get workedHours {
    return _intervalHours(enterMorning, exitMorning) +
        _intervalHours(enterAfternoon, exitAfternoon) +
        _intervalHours(enterOvertime, exitOvertime);
  }

  static DateTime _combineDateAndTime(DateTime date, String time) {
    final parts = time
        .split(':')
        .map((part) => int.tryParse(part) ?? 0)
        .toList();
    return DateTime(
      date.year,
      date.month,
      date.day,
      parts.isNotEmpty ? parts[0] : 0,
      parts.length > 1 ? parts[1] : 0,
      parts.length > 2 ? parts[2] : 0,
    );
  }

  static double _intervalHours(String start, String end) {
    final startDate = _combineDateAndTime(DateTime(2000), start);
    final endDate = _combineDateAndTime(DateTime(2000), end);
    if (!endDate.isAfter(startDate)) return 0;
    return endDate.difference(startDate).inMinutes / 60.0;
  }

  static String _dateToIso8601WithOffset(DateTime value) {
    final localDate = DateTime(value.year, value.month, value.day);
    final offset = localDate.timeZoneOffset;
    final sign = offset.isNegative ? '-' : '+';
    final absoluteOffset = offset.abs();
    final offsetHours = absoluteOffset.inHours.toString().padLeft(2, '0');
    final offsetMinutes = (absoluteOffset.inMinutes % 60).toString().padLeft(
      2,
      '0',
    );

    return '${localDate.year.toString().padLeft(4, '0')}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}T'
        '00:00:00.000$sign$offsetHours:$offsetMinutes';
  }
}
