import 'debt_repository.dart';
import 'entities.dart';

class ValidationException implements Exception {
  final String message;
  const ValidationException(this.message);
  @override
  String toString() => message;
}

int calculateBalance(Iterable<DebtTransaction> txs) =>
    txs.fold(0, (sum, t) => sum + t.signedAmount);

class GetPeopleWithBalances {
  final DebtRepository _repo;
  GetPeopleWithBalances(this._repo);

  Future<List<PersonBalance>> call() async {
    final people = await _repo.getPeople();
    final txs = await _repo.getAllTransactions();
    final balances = <int, int>{};
    for (final t in txs) {
      balances[t.personId] = (balances[t.personId] ?? 0) + t.signedAmount;
    }
    return people
        .map((p) => PersonBalance(person: p, balance: balances[p.id] ?? 0))
        .toList()
      ..sort((a, b) => b.balance.abs().compareTo(a.balance.abs()));
  }
}

class CalculateTotals {
  DebtTotals call(List<PersonBalance> balances) {
    var owedToMe = 0;
    var iOwe = 0;
    for (final b in balances) {
      if (b.balance > 0) {
        owedToMe += b.balance;
      } else if (b.balance < 0) {
        iOwe += -b.balance;
      }
    }
    return DebtTotals(owedToMe: owedToMe, iOwe: iOwe);
  }
}

class GetPersonDetails {
  final DebtRepository _repo;
  GetPersonDetails(this._repo);

  Future<PersonDetails> call(int personId) async {
    final person = await _repo.getPerson(personId);
    if (person == null) throw const ValidationException('الشخص غير موجود');
    final txs = await _repo.getTransactionsFor(personId);
    return PersonDetails(
      person: person,
      transactions: txs,
      balance: calculateBalance(txs),
    );
  }
}

class AddPerson {
  final DebtRepository _repo;
  AddPerson(this._repo);

  Future<int> call(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const ValidationException('الاسم لا يمكن أن يكون فارغاً');
    }
    return _repo.addPerson(trimmed);
  }
}

class DeletePerson {
  final DebtRepository _repo;
  DeletePerson(this._repo);
  Future<void> call(int id) => _repo.deletePerson(id);
}

class AddTransaction {
  final DebtRepository _repo;
  AddTransaction(this._repo);

  Future<void> call(DebtTransaction t) async {
    if (t.amount <= 0) {
      throw const ValidationException('المبلغ يجب أن يكون أكبر من صفر');
    }
    await _repo.addTransaction(t);
  }
}

/// التسوية = إضافة عملية معاكسة تُرجع الرصيد إلى صفر (مع بقاء السجل كاملاً).
class SettleDebt {
  final DebtRepository _repo;
  SettleDebt(this._repo);

  Future<void> call(int personId) async {
    final balance = calculateBalance(await _repo.getTransactionsFor(personId));
    if (balance == 0) throw const ValidationException('لا يوجد دين لتسويته');
    await _repo.addTransaction(DebtTransaction(
      personId: personId,
      type: balance > 0 ? TransactionType.took : TransactionType.gave,
      amount: balance.abs(),
      note: 'تسوية',
      date: DateTime.now(),
    ));
  }
}
