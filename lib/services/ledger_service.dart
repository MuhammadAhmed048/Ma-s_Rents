import '../models/rent_invoice.dart';

class PaymentRecord {
  final String month;
  final double amount;

  PaymentRecord({required this.month, required this.amount});
}

class AccountSummary {
  final double previousOutstandingBalance;
  final double previousAdvanceBalance;
  final double currentMonthRent;
  final double totalPayable;
  final List<PaymentRecord> recentPayments;
  final double netBalance;

  AccountSummary({
    required this.previousOutstandingBalance,
    required this.previousAdvanceBalance,
    required this.currentMonthRent,
    required this.totalPayable,
    required this.recentPayments,
    required this.netBalance,
  });
}

class LedgerService {
  AccountSummary computeAccountSummary({
    required List<RentInvoice> invoices,
    required double currentMonthRent,
  }) {
    // Sort invoices ascending by createdDate
    final sortedInvoices = List<RentInvoice>.from(invoices)
      ..sort((a, b) => a.createdDate.compareTo(b.createdDate));

    double runningBalance = 0.0;
    List<PaymentRecord> payments = [];

    for (var invoice in sortedInvoices) {
      // Per invoice: newBalance = previousBalance + monthlyRentAmount - amountPaid
      runningBalance = runningBalance + invoice.monthlyRentAmount - invoice.amountPaid;
      
      if (invoice.amountPaid > 0) {
        payments.add(PaymentRecord(
          month: invoice.billingMonth,
          amount: invoice.amountPaid,
        ));
      }
    }

    // Recent 3 payments
    final recentPayments = payments.reversed.take(3).toList();

    double previousOutstanding = runningBalance > 0 ? runningBalance : 0.0;
    double previousAdvance = runningBalance < 0 ? runningBalance.abs() : 0.0;
    double totalPayable = currentMonthRent + previousOutstanding - previousAdvance;

    return AccountSummary(
      previousOutstandingBalance: previousOutstanding,
      previousAdvanceBalance: previousAdvance,
      currentMonthRent: currentMonthRent,
      totalPayable: totalPayable,
      recentPayments: recentPayments,
      netBalance: runningBalance,
    );
  }
}
