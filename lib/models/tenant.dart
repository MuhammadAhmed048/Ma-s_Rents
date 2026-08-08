class Tenant {
  final String id;
  final String propertyId;
  final String tenantName;
  final String phoneNumber;
  final String propertyAddress;
  final String propertyName;
  final String roomNumber;
  final double monthlyRent;
  final double securityDeposit;
  final DateTime joiningDate;
  final String? notes;
  final DateTime createdDate;

  Tenant({
    required this.id,
    required this.propertyId,
    required this.tenantName,
    required this.phoneNumber,
    required this.propertyAddress,
    required this.propertyName,
    required this.roomNumber,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.joiningDate,
    this.notes,
    required this.createdDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'propertyId': propertyId,
        'tenantName': tenantName,
        'phoneNumber': phoneNumber,
        'propertyAddress': propertyAddress,
        'propertyName': propertyName,
        'roomNumber': roomNumber,
        'monthlyRent': monthlyRent,
        'securityDeposit': securityDeposit,
        'joiningDate': joiningDate.toIso8601String(),
        'notes': notes,
        'createdDate': createdDate.toIso8601String(),
      };

  factory Tenant.fromMap(Map<dynamic, dynamic> map) => Tenant(
        id: map['id'] ?? '',
        propertyId: map['propertyId'] ?? '',
        tenantName: map['tenantName'] ?? '',
        phoneNumber: map['phoneNumber'] ?? '',
        propertyAddress: map['propertyAddress'] ?? '',
        propertyName: map['propertyName'] ?? '',
        roomNumber: map['roomNumber'] ?? '',
        monthlyRent: (map['monthlyRent'] ?? 0).toDouble(),
        securityDeposit: (map['securityDeposit'] ?? 0).toDouble(),
        joiningDate: DateTime.parse(map['joiningDate']),
        notes: map['notes'],
        createdDate: DateTime.parse(map['createdDate']),
      );

  Tenant copyWith({
    String? propertyId,
    String? tenantName,
    String? phoneNumber,
    String? propertyAddress,
    String? propertyName,
    String? roomNumber,
    double? monthlyRent,
    double? securityDeposit,
    DateTime? joiningDate,
    String? notes,
  }) =>
      Tenant(
        id: id,
        propertyId: propertyId ?? this.propertyId,
        tenantName: tenantName ?? this.tenantName,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        propertyAddress: propertyAddress ?? this.propertyAddress,
        propertyName: propertyName ?? this.propertyName,
        roomNumber: roomNumber ?? this.roomNumber,
        monthlyRent: monthlyRent ?? this.monthlyRent,
        securityDeposit: securityDeposit ?? this.securityDeposit,
        joiningDate: joiningDate ?? this.joiningDate,
        notes: notes ?? this.notes,
        createdDate: createdDate,
      );
}
