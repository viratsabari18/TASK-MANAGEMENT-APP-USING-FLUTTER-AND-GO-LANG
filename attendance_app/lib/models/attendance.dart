class Attendance {
  final String id;
  final String userId;
  final DateTime checkIn;
  final DateTime? checkOut;
  final String? workingHours;
  final DateTime date;
  final DateTime createdAt;

  Attendance({
    required this.id,
    required this.userId,
    required this.checkIn,
    this.checkOut,
    this.workingHours,
    required this.date,
    required this.createdAt,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'] ?? '',
      userId: json['user_id'] ?? '',
      checkIn: DateTime.parse(json['check_in']),
      checkOut: json['check_out'] != null ? DateTime.parse(json['check_out']) : null,
      workingHours: json['working_hours'],
      date: DateTime.parse(json['date']),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toString()),
    );
  }

  bool get isCheckedIn => checkOut == null;
  
  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }
  
  String get formattedCheckIn {
    return '${checkIn.hour.toString().padLeft(2, '0')}:${checkIn.minute.toString().padLeft(2, '0')}';
  }
  
  String? get formattedCheckOut {
    if (checkOut == null) return null;
    return '${checkOut!.hour.toString().padLeft(2, '0')}:${checkOut!.minute.toString().padLeft(2, '0')}';
  }
}