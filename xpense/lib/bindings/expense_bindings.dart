import 'dart:ffi';
import 'dart:io';
import 'package:ffi/ffi.dart';

// ============================================
// Load C++ Library
// ============================================

final DynamicLibrary _nativeLib = Platform.isAndroid
    ? DynamicLibrary.open('libxpense.so')
    : DynamicLibrary.process();

// ============================================
// C Function Declarations
// ============================================

// Basic calculations
final double Function(double total, int count) _calculateEqualShare = _nativeLib
    .lookup<NativeFunction<Double Function(Double, Int32)>>(
      'calculate_equal_share',
    )
    .asFunction();

final bool Function(double total, Pointer<Double> shares, int count)
_validateSplitTotal = _nativeLib
    .lookup<NativeFunction<Bool Function(Double, Pointer<Double>, Int32)>>(
      'validate_split_total',
    )
    .asFunction();

final double Function(
  Pointer<Double> expenses,
  int expCount,
  Pointer<Double> payments,
  int payCount,
)
_calculateNetBalance = _nativeLib
    .lookup<
      NativeFunction<
        Double Function(Pointer<Double>, Int32, Pointer<Double>, Int32)
      >
    >('calculate_net_balance')
    .asFunction();

// Balance Engine
final Pointer<Void> Function() _createBalanceEngine = _nativeLib
    .lookup<NativeFunction<Pointer<Void> Function()>>('create_balance_engine')
    .asFunction();

final void Function(Pointer<Void> engine) _destroyBalanceEngine = _nativeLib
    .lookup<NativeFunction<Void Function(Pointer<Void>)>>(
      'destroy_balance_engine',
    )
    .asFunction();

final void Function(
  Pointer<Void> engine,
  double amount,
  Pointer<Pointer<Utf8>> memberIds,
  int memberCount,
)
_addExpenseToEngine = _nativeLib
    .lookup<
      NativeFunction<
        Void Function(Pointer<Void>, Double, Pointer<Pointer<Utf8>>, Int32)
      >
    >('add_expense_to_engine')
    .asFunction();

final void Function(
  Pointer<Void> engine,
  double amount,
  Pointer<Utf8> fromUser,
  Pointer<Utf8> toUser,
)
_addPaymentToEngine = _nativeLib
    .lookup<
      NativeFunction<
        Void Function(Pointer<Void>, Double, Pointer<Utf8>, Pointer<Utf8>)
      >
    >('add_payment_to_engine')
    .asFunction();

final double Function(Pointer<Void> engine, Pointer<Utf8> userId)
_getBalanceFromEngine = _nativeLib
    .lookup<NativeFunction<Double Function(Pointer<Void>, Pointer<Utf8>)>>(
      'get_balance_from_engine',
    )
    .asFunction();

final Pointer<Utf8> Function(Pointer<Void> engine) _getAllBalancesJson =
    _nativeLib
        .lookup<NativeFunction<Pointer<Utf8> Function(Pointer<Void>)>>(
          'get_all_balances_json',
        )
        .asFunction();

final Pointer<Utf8> Function(Pointer<Void> engine) _getSimplifiedDebts =
    _nativeLib
        .lookup<NativeFunction<Pointer<Utf8> Function(Pointer<Void>)>>(
          'get_simplified_debts',
        )
        .asFunction();

final void Function(Pointer<Void> engine) _resetBalanceEngine = _nativeLib
    .lookup<NativeFunction<Void Function(Pointer<Void>)>>(
      'reset_balance_engine',
    )
    .asFunction();

final bool Function(Pointer<Void> engine) _validateBalanceEngine = _nativeLib
    .lookup<NativeFunction<Bool Function(Pointer<Void>)>>(
      'validate_balance_engine',
    )
    .asFunction();

final void Function(Pointer<Utf8> str) _freeString = _nativeLib
    .lookup<NativeFunction<Void Function(Pointer<Utf8>)>>('free_string')
    .asFunction();

// User Management (OOP Demo)
final Pointer<Void> Function(
  Pointer<Utf8> id,
  Pointer<Utf8> name,
  Pointer<Utf8> email,
)
_createUser = _nativeLib
    .lookup<
      NativeFunction<
        Pointer<Void> Function(Pointer<Utf8>, Pointer<Utf8>, Pointer<Utf8>)
      >
    >('create_user')
    .asFunction();

final void Function(Pointer<Void> user) _destroyUser = _nativeLib
    .lookup<NativeFunction<Void Function(Pointer<Void>)>>('destroy_user')
    .asFunction();

final Pointer<Utf8> Function(Pointer<Void> user) _getUserInitials = _nativeLib
    .lookup<NativeFunction<Pointer<Utf8> Function(Pointer<Void>)>>(
      'get_user_initials',
    )
    .asFunction();

final void Function(Pointer<Void> user, double amount) _addToUserBalance =
    _nativeLib
        .lookup<NativeFunction<Void Function(Pointer<Void>, Double)>>(
          'add_to_user_balance',
        )
        .asFunction();

final double Function(Pointer<Void> user) _getUserBalance = _nativeLib
    .lookup<NativeFunction<Double Function(Pointer<Void>)>>('get_user_balance')
    .asFunction();

// ============================================
// Dart Bindings Class (Complete)
// ============================================

class ExpenseBindings {
  // ==========================================
  // Basic Calculations (Static)
  // ==========================================

  /// Calculate equal share per person
  static double equalSplit(double totalAmount, int memberCount) {
    if (memberCount <= 0) return 0;
    return _calculateEqualShare(totalAmount, memberCount);
  }

  /// Validate that total of custom shares equals expense amount
  static bool validateUnequalSplit(double totalAmount, List<double> shares) {
    if (shares.isEmpty) return false;
    final alloc = calloc<Double>(shares.length);
    for (int i = 0; i < shares.length; i++) {
      alloc[i] = shares[i];
    }
    final result = _validateSplitTotal(totalAmount, alloc, shares.length);
    calloc.free(alloc);
    return result;
  }

  /// Calculate net balance (payments - expenses)
  static double calculateNetBalance(
    List<double> expenses,
    List<double> payments,
  ) {
    final expAlloc = calloc<Double>(expenses.length);
    final payAlloc = calloc<Double>(payments.length);

    for (int i = 0; i < expenses.length; i++) {
      expAlloc[i] = expenses[i];
    }
    for (int i = 0; i < payments.length; i++) {
      payAlloc[i] = payments[i];
    }

    final result = _calculateNetBalance(
      expAlloc,
      expenses.length,
      payAlloc,
      payments.length,
    );

    calloc.free(expAlloc);
    calloc.free(payAlloc);

    return result;
  }

  // ==========================================
  // Balance Engine (For Groups)
  // ==========================================

  /// Create a new balance engine instance
  static BalanceEngine createBalanceEngine() {
    return BalanceEngine._(_createBalanceEngine());
  }
}

// ==========================================
// Balance Engine Class (Manages group balances)
// ==========================================

class BalanceEngine {
  final Pointer<Void> _enginePtr;
  bool _disposed = false;

  BalanceEngine._(this._enginePtr);

  /// Add expense to the engine
  void addExpense(double amount, List<String> memberIds) {
    if (_disposed) throw StateError('Engine already disposed');

    final membersPtr = calloc<Pointer<Utf8>>(memberIds.length);
    for (int i = 0; i < memberIds.length; i++) {
      membersPtr[i] = memberIds[i].toNativeUtf8();
    }

    _addExpenseToEngine(_enginePtr, amount, membersPtr, memberIds.length);

    for (int i = 0; i < memberIds.length; i++) {
      calloc.free(membersPtr[i]);
    }
    calloc.free(membersPtr);
  }

  /// Add payment to the engine
  void addPayment(double amount, String fromUserId, String toUserId) {
    if (_disposed) throw StateError('Engine already disposed');

    final fromPtr = fromUserId.toNativeUtf8();
    final toPtr = toUserId.toNativeUtf8();

    _addPaymentToEngine(_enginePtr, amount, fromPtr, toPtr);

    calloc.free(fromPtr);
    calloc.free(toPtr);
  }

  /// Get balance for a user
  double getBalance(String userId) {
    if (_disposed) throw StateError('Engine already disposed');
    final userIdPtr = userId.toNativeUtf8();
    final result = _getBalanceFromEngine(_enginePtr, userIdPtr);
    calloc.free(userIdPtr);
    return result;
  }

  /// Get all balances as Map
  Map<String, double> getAllBalances() {
    if (_disposed) throw StateError('Engine already disposed');
    final jsonPtr = _getAllBalancesJson(_enginePtr);
    final json = jsonPtr.toDartString();
    _freeString(jsonPtr);

    // Parse JSON (simple parse, you can use dart:convert)
    Map<String, double> result = {};
    // Remove braces
    String content = json.substring(1, json.length - 1);
    if (content.isNotEmpty) {
      List<String> pairs = content.split(',');
      for (String pair in pairs) {
        List<String> keyValue = pair.split(':');
        String key = keyValue[0].trim().replaceAll('"', '');
        double value = double.parse(keyValue[1].trim());
        result[key] = value;
      }
    }
    return result;
  }

  /// Get simplified debts (minimum transactions)
  List<Map<String, dynamic>> getSimplifiedDebts() {
    if (_disposed) throw StateError('Engine already disposed');
    final jsonPtr = _getSimplifiedDebts(_enginePtr);
    final json = jsonPtr.toDartString();
    _freeString(jsonPtr);

    // Parse JSON array
    List<Map<String, dynamic>> result = [];
    if (json.length > 2) {
      String content = json.substring(1, json.length - 1);
      List<String> items = content.split('},{');
      for (String item in items) {
        Map<String, dynamic> debt = {};
        String cleanItem = item.replaceAll('{', '').replaceAll('}', '');
        List<String> pairs = cleanItem.split(',');
        for (String pair in pairs) {
          List<String> keyValue = pair.split(':');
          String key = keyValue[0].trim().replaceAll('"', '');
          String value = keyValue[1].trim().replaceAll('"', '');
          debt[key] = key == 'amount' ? double.parse(value) : value;
        }
        result.add(debt);
      }
    }
    return result;
  }

  /// Reset all balances
  void reset() {
    if (_disposed) throw StateError('Engine already disposed');
    _resetBalanceEngine(_enginePtr);
  }

  /// Validate total balance sums to zero
  bool validate() {
    if (_disposed) throw StateError('Engine already disposed');
    return _validateBalanceEngine(_enginePtr);
  }

  /// Dispose the engine (call when done)
  void dispose() {
    if (!_disposed) {
      _destroyBalanceEngine(_enginePtr);
      _disposed = true;
    }
  }
}

// ==========================================
// User Class (OOP Demo from C++)
// ==========================================

class CppUser {
  final Pointer<Void> _userPtr;
  bool _disposed = false;

  CppUser._(this._userPtr);

  /// Create a new user in C++
  static CppUser create(String id, String name, String email) {
    final idPtr = id.toNativeUtf8();
    final namePtr = name.toNativeUtf8();
    final emailPtr = email.toNativeUtf8();

    final userPtr = _createUser(idPtr, namePtr, emailPtr);

    calloc.free(idPtr);
    calloc.free(namePtr);
    calloc.free(emailPtr);

    return CppUser._(userPtr);
  }

  /// Get user initials
  String getInitials() {
    if (_disposed) throw StateError('User already disposed');
    final ptr = _getUserInitials(_userPtr);
    final result = ptr.toDartString();
    _freeString(ptr);
    return result;
  }

  /// Add to user balance
  void addToBalance(double amount) {
    if (_disposed) throw StateError('User already disposed');
    _addToUserBalance(_userPtr, amount);
  }

  /// Get user balance
  double getBalance() {
    if (_disposed) throw StateError('User already disposed');
    return _getUserBalance(_userPtr);
  }

  /// Dispose the user
  void dispose() {
    if (!_disposed) {
      _destroyUser(_userPtr);
      _disposed = true;
    }
  }
}
