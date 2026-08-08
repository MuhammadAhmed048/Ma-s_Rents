class ElectricityInvoice {
  final String id;
  final String invoiceNumber;
  final String tenantId;
  final String tenantName;
  final String propertyName;
  final String roomNumber;
  final String landlordName;
  final double previousReading;
  final double currentReading;
  final double unitsConsumed;
  final double ratePerUnit;
  final double totalAmount;
  final String billingMonth;
  final DateTime issueDate;
  final DateTime dueDate;
  final bool isPaid;
  final DateTime? paidDate;
  final DateTime createdDate;
  final double previousBalance;
  final double amountPaid;
  final double remainingBalance;

  ElectricityInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.tenantId,
    required this.tenantName,
    required this.propertyName,
    required this.roomNumber,
    required this.landlordName,
    required this.previousReading,
    required this.currentReading,
    required this.unitsConsumed,
    required this.ratePerUnit,
    required this.totalAmount,
    required this.billingMonth,
    required this.issueDate,
    required this.dueDate,
    required this.isPaid,
    this.paidDate,
    required this.createdDate,
    this.previousBalance = 0.0,
    this.amountPaid = 0.0,
    this.remainingBalance = 0.0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'invoiceNumber': invoiceNumber,
        'tenantId': tenantId,
        'tenantName': tenantName,
        'propertyName': propertyName,
        'roomNumber': roomNumber,
        'landlordName': landlordName,
        'previousReading': previousReading,
        'currentReading': currentReading,
        'unitsConsumed': unitsConsumed,
        'ratePerUnit': ratePerUnit,
        'totalAmount': totalAmount,
        'billingMonth': billingMonth,
        'issueDate': issueDate.toIso8601String(),
        'dueDate': dueDate.toIso8601String(),
        'isPaid': isPaid,
        'paidDate': paidDate?.toIso8601String(),
        'createdDate': createdDate.toIso8601String(),
        'previousBalance': previousBalance,
        'amountPaid': amountPaid,
        'remainingBalance': remainingBalance,
      };

  factory ElectricityInvoice.fromMap(Map<dynamic, dynamic> map) =>
      ElectricityInvoice(
        id: map['id'] ?? '',
        invoiceNumber: map['invoiceNumber'] ?? '',
        tenantId: map['tenantId'] ?? '',
        tenantName: map['tenantName'] ?? '',
        propertyName: map['propertyName'] ?? '',
        roomNumber: map['roomNumber'] ?? '',
        landlordName: map['landlordName'] ?? '',
        previousReading: (map['previousReading'] ?? 0).toDouble(),
        currentReading: (map['currentReading'] ?? 0).toDouble(),
        unitsConsumed: (map['unitsConsumed'] ?? 0).toDouble(),
        ratePerUnit: (map['ratePerUnit'] ?? 0).toDouble(),
        totalAmount: (map['totalAmount'] ?? 0).toDouble(),
        billingMonth: map['billingMonth'] ?? '',
        issueDate: DateTime.parse(map['issueDate']),
        dueDate: DateTime.parse(map['dueDate']),
        isPaid: map['isPaid'] ?? false,
        paidDate:
            map['paidDate'] != null ? DateTime.parse(map['paidDate']) : null,
        createdDate: DateTime.parse(map['createdDate']),
        previousBalance: (map['previousBalance'] ?? 0).toDouble(),
        amountPaid: (map['amountPaid'] ?? 0).toDouble(),
        remainingBalance: (map['remainingBalance'] ?? 0).toDouble(),
      );

  ElectricityInvoice copyWith({
    String? invoiceNumber,
    String? tenantId,
    String? tenantName,
    String? propertyName,
    String? roomNumber,
    String? landlordName,
    double? previousReading,
    double? currentReading,
    double? unitsConsumed,
    double? ratePerUnit,
    double? totalAmount,
    String? billingMonth,
    DateTime? issueDate,
    DateTime? dueDate,
    bool? isPaid,
    DateTime? paidDate,
    double? previousBalance,
    double? amountPaid,
    double? remainingBalance,
  }) =>
      ElectricityInvoice(
        id: id,
        invoiceNumber: invoiceNumber ?? this.invoiceNumber,
        tenantId: tenantId ?? this.tenantId,
        tenantName: tenantName ?? this.tenantName,
        propertyName: propertyName ?? this.propertyName,
        roomNumber: roomNumber ?? this.roomNumber,
        landlordName: landlordName ?? this.landlordName,
        previousReading: previousReading ?? this.previousReading,
        currentReading: currentReading ?? this.currentReading,
        unitsConsumed: unitsConsumed ?? this.unitsConsumed,
        ratePerUnit: ratePerUnit ?? this.ratePerUnit,
        totalAmount: totalAmount ?? this.totalAmount,
        billingMonth: billingMonth ?? this.billingMonth,
        issueDate: issueDate ?? this.issueDate,
        dueDate: dueDate ?? this.dueDate,
        isPaid: isPaid ?? this.isPaid,
        paidDate: paidDate ?? this.paidDate,
        createdDate: createdDate,
        previousBalance: previousBalance ?? this.previousBalance,
        amountPaid: amountPaid ?? this.amountPaid,
        remainingBalance: remainingBalance ?? this.remainingBalance,
      );
}
