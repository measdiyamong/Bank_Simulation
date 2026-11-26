import '../models/account.dart';
import '../models/user.dart';

// This service manages accounts for the currently logged-in user
class AccountService {
  List<Account> allAccounts; // all accounts in the system
  User? currentUser; // who is logged in right now
  Account? selectedAccount; // which account the user is working with

  AccountService(this.allAccounts);

  // Call this after login — sets the current user
  void startSession(User user) {
    currentUser = user;
    selectedAccount = null;
  }

  // Call this on logout — clears everything
  void endSession() {
    currentUser = null;
    selectedAccount = null;
  }

  // Returns all accounts that belong to the current user
  List<Account> getMyAccounts() {
    List<Account> result = [];
    for (Account a in allAccounts) {
      if (a.userId == currentUser!.id) {
        result.add(a);
      }
    }
    return result;
  }

  // Select account by number shown in the menu (1, 2, 3 ...)
  bool selectAccount(int index) {
    List<Account> myAccounts = getMyAccounts();

    if (index < 1 || index > myAccounts.length) {
      print('  Error: Invalid choice. Pick 1 to ${myAccounts.length}.');
      return false;
    }

    selectedAccount = myAccounts[index - 1]; // convert 1-based to 0-based
    return true;
  }

  // Find any account by its account number (used for transfer)
  Account? findAccount(String accountNumber) {
    for (Account a in allAccounts) {
      if (a.accountNumber == accountNumber) {
        return a;
      }
    }
    return null; // not found
  }

  // ── Actions (delegate to Account) ────────────────────────────────────────────

  void deposit(double amount) {
    selectedAccount!.deposit(amount);
  }
 
  void withdraw(double amount) {
    selectedAccount!.withdraw(amount);
  }

  void transfer(String receiverNumber, double amount) {
    Account? receiver = findAccount(receiverNumber);
    if (receiver == null) {
      print('  Error: Account "$receiverNumber" not found.');
      return;
    }
    selectedAccount!.transferTo(receiver, amount);
  }

  void checkBalance() {
    selectedAccount!.showBalance();
  }

  void showTransactions() {
    selectedAccount!.showHistory();
  }
}
