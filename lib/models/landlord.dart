class Landlord {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String address;
  final String? profilePhotoPath;
  final DateTime createdDate;

  Landlord({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.address,
    this.profilePhotoPath,
    required this.createdDate,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'address': address,
        'profilePhotoPath': profilePhotoPath,
        'createdDate': createdDate.toIso8601String(),
      };

  factory Landlord.fromMap(Map<dynamic, dynamic> map) => Landlord(
        id: map['id'] ?? '',
        fullName: map['fullName'] ?? '',
        phoneNumber: map['phoneNumber'] ?? '',
        address: map['address'] ?? '',
        profilePhotoPath: map['profilePhotoPath'],
        createdDate: DateTime.parse(map['createdDate']),
      );

  Landlord copyWith({
    String? fullName,
    String? phoneNumber,
    String? address,
    String? profilePhotoPath,
  }) =>
      Landlord(
        id: id,
        fullName: fullName ?? this.fullName,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        address: address ?? this.address,
        profilePhotoPath: profilePhotoPath ?? this.profilePhotoPath,
        createdDate: createdDate,
      );
}
