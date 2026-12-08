import '../../core/api/api_exception.dart';

class Trip {
  const Trip({
    required this.id,
    required this.countryName,
    required this.countryCode,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.notes,
    required this.rating,
    required this.status,
  });

  final String id;
  final String countryName;
  final String countryCode;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final String notes;
  final int rating;
  final String status;

  // Вычисляемое свойство в модели (R16)
  int get durationDays {
    final diff = endDate.difference(startDate).inDays;
    return diff < 1 ? 1 : diff + 1;
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    final id = json['id']?.toString();
    if (id == null || id.isEmpty) {
      throw const BadResponseException('Trip.id: expected non-empty id');
    }
    final countryName = json['countryName'];
    if (countryName is! String) {
      throw const BadResponseException('Trip.countryName: expected String');
    }
    final countryCode = json['countryCode'];
    if (countryCode is! String) {
      throw const BadResponseException('Trip.countryCode: expected String');
    }
    final startStr = json['startDate'];
    if (startStr is! String) {
      throw const BadResponseException('Trip.startDate: expected ISO String');
    }
    final endStr = json['endDate'];
    if (endStr is! String) {
      throw const BadResponseException('Trip.endDate: expected ISO String');
    }
    final budgetRaw = json['budget'];
    if (budgetRaw is! num) {
      throw const BadResponseException('Trip.budget: expected num');
    }
    final notes = json['notes'];
    if (notes != null && notes is! String) {
      throw const BadResponseException('Trip.notes: expected String?');
    }
    final ratingRaw = json['rating'];
    if (ratingRaw is! num) {
      throw const BadResponseException('Trip.rating: expected num');
    }
    final status = json['status'];
    if (status is! String) {
      throw const BadResponseException('Trip.status: expected String');
    }

    final DateTime parsedStart;
    final DateTime parsedEnd;
    try {
      parsedStart = DateTime.parse(startStr);
      parsedEnd = DateTime.parse(endStr);
    } on FormatException {
      throw const BadResponseException('Trip.date: invalid ISO date format');
    }

    return Trip(
      id: id,
      countryName: countryName,
      countryCode: countryCode,
      startDate: parsedStart,
      endDate: parsedEnd,
      budget: budgetRaw.toDouble(),
      notes: notes is String ? notes : '',
      rating: ratingRaw.toInt(),
      status: status,
    );
  }

  Map<String, dynamic> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'countryName': countryName,
        'countryCode': countryCode,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'budget': budget,
        'notes': notes,
        'rating': rating,
        'status': status,
      };

  Trip copyWith({
    String? id,
    String? countryName,
    String? countryCode,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    String? notes,
    int? rating,
    String? status,
  }) =>
      Trip(
        id: id ?? this.id,
        countryName: countryName ?? this.countryName,
        countryCode: countryCode ?? this.countryCode,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        budget: budget ?? this.budget,
        notes: notes ?? this.notes,
        rating: rating ?? this.rating,
        status: status ?? this.status,
      );
}