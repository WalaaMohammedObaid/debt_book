import 'package:debt_book/domain/debt_repository.dart';
import 'package:debt_book/domain/entities.dart';
import 'package:debt_book/domain/use_cases.dart';
import 'package:flutter_test/flutter_test.dart';

/// مستودع وهمي في الذاكرة: نختبر منطق العمل دون قاعدة بيانات
class FakeDebtRepository implements DebtRepository {
  final people = <Person>[];
  final txs = <DebtTransaction>[];

  @override
  Future<List<Person>> getPeople() async => people;
  @override
  Future<Person?> getPerson(int id) async =>
      people.where((p) => p.id == id).firstOrNull;
  @override
  Future<int> addPerson(String name) async {
    final id = people.length + 1;
    people.add(Person(id: id, name: name));
    return id;
  }

  @override
  Future<void> deletePerson(int id) async {
    people.removeWhere((p) => p.id == id);
    txs.removeWhere((t) => t.personId == id);
  }

  @override
  Future<List<DebtTransaction>> getAllTransactions() async => txs;
  @override
  Future<List<DebtTransaction>> getTransactionsFor(int personId) async =>
      txs.where((t) => t.personId == personId).toList();
  @override
  Future<void> addTransaction(DebtTransaction t) async => txs.add(t);
}

DebtTransaction tx(int personId, TransactionType type, int amount) =>
    DebtTransaction(
        personId: personId,
        type: type,
        amount: amount,
        note: '',
        date: DateTime(2026));

void main() {
  late FakeDebtRepository repo;
  setUp(() => repo = FakeDebtRepository());

  test('الرصيد = ما أعطيته ناقص ما أخذته', () {
    final balance = calculateBalance([
      tx(1, TransactionType.gave, 5000),
      tx(1, TransactionType.took, 2000),
    ]);
    expect(balance, 3000);
  });

  test('التسوية تُرجع الرصيد إلى صفر', () async {
    final id = await repo.addPerson('أحمد');
    await repo.addTransaction(tx(id, TransactionType.gave, 1500));
    await SettleDebt(repo)(id);
    expect(calculateBalance(await repo.getTransactionsFor(id)), 0);
  });

  test('لا يُقبل اسم فارغ', () async {
    await expectLater(
        AddPerson(repo)('   '), throwsA(isA<ValidationException>()));
  });

  test('المجاميع تفصل ما لي عمّا عليّ', () {
    final totals = CalculateTotals()([
      const PersonBalance(person: Person(id: 1, name: 'a'), balance: 1000),
      const PersonBalance(person: Person(id: 2, name: 'b'), balance: -400),
    ]);
    expect(totals.owedToMe, 1000);
    expect(totals.iOwe, 400);
  });
}
