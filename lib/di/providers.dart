import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/debt_repository.dart';
import '../domain/use_cases.dart';

/// يُحقن التنفيذ الفعلي في main حسب المنصة (SQLite أو الذاكرة)
final debtRepositoryProvider = Provider<DebtRepository>(
  (ref) => throw UnimplementedError('debtRepositoryProvider must be overridden'),
);

final getPeopleWithBalancesProvider =
    Provider((ref) => GetPeopleWithBalances(ref.watch(debtRepositoryProvider)));
final calculateTotalsProvider = Provider((ref) => CalculateTotals());
final getPersonDetailsProvider =
    Provider((ref) => GetPersonDetails(ref.watch(debtRepositoryProvider)));
final addPersonProvider =
    Provider((ref) => AddPerson(ref.watch(debtRepositoryProvider)));
final deletePersonProvider =
    Provider((ref) => DeletePerson(ref.watch(debtRepositoryProvider)));
final addTransactionProvider =
    Provider((ref) => AddTransaction(ref.watch(debtRepositoryProvider)));
final settleDebtProvider =
    Provider((ref) => SettleDebt(ref.watch(debtRepositoryProvider)));
