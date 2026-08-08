class Property {
  final String id;
  final String landlordId;
  final String propertyName;
  final String propertyType;
  final double monthlyRent;
  final double advanceDeposit;
  final String fullAddress;
  final int totalRooms;
  final String? notes;
  final DateTime createdDate;

  Property({
    required this.id,
    required this.landlordId,
    required this.propertyName,
    required this.propertyType,
    required this.monthlyRent,
    required this.advanceDeposit,
    required this.fullAddress,
    required this.totalRooms,
    this.notes,
    required this.createdDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'landlordId': landlordId,
        'propertyName': propertyName,
        'propertyType': propertyType,
        'monthlyRent': monthlyRent,
        'advanceDeposit': advanceDeposit,
        'fullAddress': fullAddress,
        'totalRooms': totalRooms,
        'notes': notes,
        'createdDate': createdDate.toIso8601String(),
      };

  factory Property.fromMap(Map<dynamic, dynamic> map) => Property(
        id: map['id'] ?? '',
        landlordId: map['landlordId'] ?? '',
        propertyName: map['propertyName'] ?? '',
        propertyType: map['propertyType'] ?? '',
        monthlyRent: (map['monthlyRent'] ?? 0).toDouble(),
        advanceDeposit: (map['advanceDeposit'] ?? 0).toDouble(),
        fullAddress: map['fullAddress'] ?? '',
        totalRooms: map['totalRooms'] ?? 0,
        notes: map['notes'],
        createdDate: DateTime.parse(map['createdDate']),
      );

  Property copyWith({
    String? landlordId,
    String? propertyName,
    String? propertyType,
    double? monthlyRent,
    double? advanceDeposit,
    String? fullAddress,
    int? totalRooms,
    String? notes,
  }) =>
      Property(
        id: id,
        landlordId: landlordId ?? this.landlordId,
        propertyName: propertyName ?? this.propertyName,
        propertyType: propertyType ?? this.propertyType,
        monthlyRent: monthlyRent ?? this.monthlyRent,
        advanceDeposit: advanceDeposit ?? this.advanceDeposit,
        fullAddress: fullAddress ?? this.fullAddress,
        totalRooms: totalRooms ?? this.totalRooms,
        notes: notes ?? this.notes,
        createdDate: createdDate,
      );
}
