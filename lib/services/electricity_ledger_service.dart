import '../models/electricity_invoice.dart';

class ElectricityPaymentRecord {
  final String month;
  final double amount;

  ElectricityPaymentRecord({required this.month, required this.amount});
}

class ElectricityAccountSummary {
  final double previousOutstandingBalance;
  final double previousAdvanceBalance;
  final double currentBillAmount;
  final double totalPayable;
  final List<ElectricityPaymentRecord> recentPayments;
  final double netBalance;

  ElectricityAccountSummary({
    required this.previousOutstandingBalance,
    required this.previousAdvanceBalance,
    required this.currentBillAmount,
    required this.totalPayable,
    required this.recentPayments,
    required this.netBalance,
  });
}

class ElectricityLedgerService {
  ElectricityAccountSummary computeAccountSummary({
    required List<ElectricityInvoice> invoices,
    required double currentBillAmount,
  }) {
    // Sort invoices ascending by createdDate
    final sortedInvoices = List<ElectricityInvoice>.from(invoices)
      ..sort((a, b) => a.createdDate.compareTo(b.createdDate));

    double runningBalance = 0.0;
    List<ElectricityPaymentRecord> payments = [];

    for (var invoice in sortedInvoices) {
      // Per invoice: newBalance = previousBalance + totalAmount - amountPaid
      runningBalance = runningBalance + invoice.totalAmount - invoice.amountPaid;

      if (invoice.amountPaid > 0) {
        payments.add(ElectricityPaymentRecord(
          month: invoice.billingMonth,
          amount: invoice.amountPaid,
        ));
      }
    }

    // Recent 3 payments
    final recentPayments = payments.reversed.take(3).toList();

    double previousOutstanding = runningBalance > 0 ? runningBalance : 0.0;
    double previousAdvance = runningBalance < 0 ? runningBalance.abs() : 0.0;
    double totalPayable = currentBillAmount + previousOutstanding - previousAdvance;

    return ElectricityAccountSummary(
      previousOutstandingBalance: previousOutstanding,
      previousAdvanceBalance: previousAdvance,
      currentBillAmount: currentBillAmount,
      totalPayable: totalPayable,
      recentPayments: recentPayments,
      netBalance: runningBalance,
    );
  }
}
