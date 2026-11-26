import 'transaction.dart';

// This class stores one bank account
class Account {
  String accountNumber;
  int userId;
  double _balance; // private — use getter to read
  List<Transaction> history = []; // list of all transactions

  // Constructor — balance starts at 0 by default
  Account(this.accountNumber, this.userId, [this._balance = 0.0]);

  // Getter — lets outside code READ balance but not change it directly
  double get balance => _balance;

  // ── Deposit ─────────────────────────────────────────────────────────────────
  void deposit(double amount) {
    if (amount <= 0) {
      print('  Error: Deposit amount must be greater than 0.');
      return;
    }
    _balance = _balance + amount;
    history.add(Transaction('Deposit', amount, DateTime.now()));
  }

  // ── Withdraw ─────────────────────────────────────────────────────────────────
  void withdraw(double amount) {
    if (amount <= 0) {
      print('  Error: Withdraw amount must be greater than 0.');
      return;
    }
    if (amount > _balance) {
      print(
          '  Error: Not enough balance. You have \$${_balance.toStringAsFixed(2)}');
      return;
    }
    _balance = _balance - amount;
    history.add(Transaction('Withdraw', amount, DateTime.now()));
  }

  // ── Transfer ─────────────────────────────────────────────────────────────────
  void transferTo(Account receiver, double amount) {
    // Check: cannot send to yourself
    if (receiver.accountNumber == accountNumber) {
      print('  Error: Cannot transfer to the same account.');
      return;
    }
    if (amount <= 0) {
      print('  Error: Transfer amount must be greater than 0.');
      return;
    }
    if (amount > _balance) {
      print(
          '  Error: Not enough balance. You have \$${_balance.toStringAsFixed(2)}');
      return;
    }

    // Subtract from sender
    _balance = _balance - amount;
    history.add(Transaction('Transfer Out', amount, DateTime.now()));

    // Add to receiver
    receiver._balance = receiver._balance + amount;
    receiver.history.add(Transaction('Transfer In', amount, DateTime.now()));
  }

  // ── Show Balance ──────────────────────────────────────────────────────────────
  void showBalance() {
    print('\n  Account : $accountNumber');
    print('  Balance : \$${_balance.toStringAsFixed(2)}');
  }

  // ── Show History ──────────────────────────────────────────────────────────────
  void showHistory() {
    if (history.isEmpty) {
      print('\n  No transactions yet.');
      return;
    }

    print('\n  Transaction History for $accountNumber');
    print('  ${'─' * 60}');
    print(
        '  ${'#'.padRight(4)}${'Type'.padRight(14)}${'Amount'.padLeft(12)}  Date');
    print('  ${'─' * 60}');

    for (int i = 0; i < history.length; i++) {
      Transaction t = history[i];
      String num = '${i + 1}'.padRight(4);
      String type = t.type.padRight(14);
      String amount = t.signedAmount.padLeft(12);
      String date = t.displayDate;
      print('  $num$type$amount  $date');
    }

    print('  ${'─' * 60}');
  }
}
