import 'package:intl/intl.dart';

// This class stores one transaction (deposit, withdraw, transfer)
class Transaction {
  String type; // "Deposit", "Withdraw", "Transfer In", "Transfer Out"
  double amount;
  DateTime createdAt;

  // Constructor
  Transaction(this.type, this.amount, this.createdAt);

  // Format the date nicely using intl package
  String get displayDate {
    return DateFormat('MMM dd, yyyy – hh:mm a').format(createdAt);
  }

  // Show amount with + or - sign
  String get signedAmount {
    bool isCredit = (type == 'Deposit' || type == 'Transfer In');
    if (isCredit) {
      return '+\$${amount.toStringAsFixed(2)}';
    } else {
      return '-\$${amount.toStringAsFixed(2)}';
    }
  }
}
