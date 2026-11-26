import 'dart:io';

import 'package:bank_simulation/models/user.dart';
import 'package:bank_simulation/models/account.dart';
import 'package:bank_simulation/services/auth_service.dart';
import 'package:bank_simulation/services/account_service.dart';

// ── Seed Data (fake users and accounts) ──────────────────────────────────────

List<User> seedUsers = [
  User(1, 'Rocki', 'Rocki', '123'),
  User(2, 'Jane Smith', 'janesmith', 'password456'),
  User(3, 'Bob Johnson', 'bobjohnson', 'password789'),
];

List<Account> seedAccounts = [
  Account('123-456-789', 1, 1500.00),
  Account('123-999-000', 1, 300.00),
  Account('987-654-321', 2, 2500.00),
  Account('555-555-555', 3, 800.00),
];

// ── Create Services ───────────────────────────────────────────────────────────

AuthService authService = AuthService(seedUsers);
AccountService accountService = AccountService(seedAccounts);

// ── Entry Point ───────────────────────────────────────────────────────────────

void main() {
  print('╔══════════════════════════════════╗');
  print('║     DART BANK SIMULATION         ║');
  print('╚══════════════════════════════════╝');

  // Keep showing login screen until success or locked
  while (true) {
    bool loggedIn = showLoginScreen();

    if (authService.isLocked) {
      print('\n  Account is locked. Goodbye!');
      exit(1);
    }

    if (loggedIn) {
      showMainMenu();
      // After logout, loop back to login screen
    }
  }
}

// ── Login Screen ──────────────────────────────────────────────────────────────

bool showLoginScreen() {
  print('\n╔══════════════════╗');
  print('║    USER LOGIN    ║');
  print('╚══════════════════╝');

  String username = input('Username');
  String password = input('Password');

  User? user = authService.login(username, password);

  if (user != null) {
    accountService.startSession(user);
    print('\n  Welcome, ${user.name}!');
    return true;
  }

  return false;
}

// ── Main Menu ─────────────────────────────────────────────────────────────────

void showMainMenu() {
  while (true) {
    String name = accountService.currentUser!.name;

    print('\n╔══════════════════════════════════╗');
    print('║  MENU  ─  ${name.padRight(23)}║');
    print('╠══════════════════════════════════╣');
    print('║  1. View My Accounts             ║');
    print('║  2. Select Account               ║');
    print('║  3. Deposit                      ║');
    print('║  4. Withdraw                     ║');
    print('║  5. Transfer                     ║');
    print('║  6. Check Balance                ║');
    print('║  7. Transaction History          ║');
    print('║  8. Search Account               ║');
    print('║  9. Logout                       ║');
    print('║  0. Exit App                     ║');
    print('╚══════════════════════════════════╝');

    String choice = input('Choice');

    if (choice == '1') {
      showMyAccounts();
    } else if (choice == '2') {
      pickAccount();
    } else if (choice == '3') {
      doDeposit();
    } else if (choice == '4') {
      doWithdraw();
    } else if (choice == '5') {
      doTransfer();
    } else if (choice == '6') {
      doCheckBalance();
    } else if (choice == '7') {
      doHistory();
    } else if (choice == '8') {
      doSearch();
    } else if (choice == '9') {
      accountService.endSession();
      print('\n  Logged out.');
      return; // go back to login
    } else if (choice == '0') {
      print('\n  Goodbye!');
      exit(0);
    } else {
      print('\n  Invalid choice. Try again.');
    }
  }
}

// ── Menu Actions ──────────────────────────────────────────────────────────────

void showMyAccounts() {
  List<Account> accounts = accountService.getMyAccounts();

  print('\n  Your Accounts:');
  for (int i = 0; i < accounts.length; i++) {
    Account a = accounts[i];

    // Show a marker next to the currently selected account
    String marker = '';
    if (accountService.selectedAccount != null &&
        accountService.selectedAccount!.accountNumber == a.accountNumber) {
      marker = '  ◀ selected';
    }

    print(
        '  ${i + 1}. [${a.accountNumber}]  \$${a.balance.toStringAsFixed(2)}$marker');
  }
}

void pickAccount() {
  showMyAccounts();

  String raw = input('Enter number (1, 2, ...)');
  int? index = int.tryParse(raw);

  if (index == null) {
    print('\n  Please enter a number.');
    return;
  }

  bool ok = accountService.selectAccount(index);
  if (ok) {
    print('\n  Selected: ${accountService.selectedAccount!.accountNumber}');
  }
}

void doDeposit() {
  if (!requireAccount()) return;

  double? amount = inputAmount('Deposit amount');
  if (amount == null) return;

  accountService.deposit(amount);
  accountService.checkBalance();
}

void doWithdraw() {
  if (!requireAccount()) return;

  double? amount = inputAmount('Withdraw amount');
  if (amount == null) return;

  accountService.withdraw(amount);
  accountService.checkBalance();
}

void doTransfer() {
  if (!requireAccount()) return;

  String receiver = input('Receiver account number');
  double? amount = inputAmount('Transfer amount');
  if (amount == null) return;

  accountService.transfer(receiver, amount);
  accountService.checkBalance();
}

void doCheckBalance() {
  if (!requireAccount()) return;
  accountService.checkBalance();
}

void doHistory() {
  if (!requireAccount()) return;
  accountService.showTransactions();
}

void doSearch() {
  String number = input('Account number to search');
  Account? account = accountService.findAccount(number);

  if (account == null) {
    print('\n  Account "$number" not found.');
  } else {
    print(
        '\n  Found: [${account.accountNumber}]  Owner ID: ${account.userId}  Balance: \$${account.balance.toStringAsFixed(2)}');
  }
}

// ── Helper Functions ──────────────────────────────────────────────────────────

// Read a line from keyboard
String input(String label) {
  stdout.write('  $label: ');
  return (stdin.readLineSync() ?? '').trim();
}

// Read a number from keyboard — returns null if invalid
double? inputAmount(String label) {
  String raw = input(label);
  double? amount = double.tryParse(raw);

  if (amount == null) {
    print('\n  Please enter a valid number.');
    return null;
  }

  return amount;
}

// Make sure an account is selected before doing transactions
bool requireAccount() {
  if (accountService.selectedAccount == null) {
    print('\n  Please select an account first (option 2).');
    return false;
  }
  return true;
}
