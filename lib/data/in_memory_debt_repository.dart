import '../domain/debt_repository.dart';
import '../domain/entities.dart';

/// مستودع في الذاكرة: يُستخدم على الويب وللعرض التجريبي.
/// يثبت أن نمط Repository يسمح بتبديل مصدر البيانات دون تغيير بقية التطبيق.
class InMemoryDebtRepository implements DebtRepository {
  final _people = <Person>[];
  final _txs = <DebtTransaction>[];
  int _nextPersonId = 1;
  int _nextTxId = 1;

  InMemoryDebtRepository({bool withSampleData = false}) {
    if (withSampleData) _seed();
  }

  void _seed() {
    final now = DateTime.now();
    final ahmad = _insertPerson('أحمد');
    final sara = _insertPerson('سارة');
    final mohammad = _insertPerson('محمد');
    _insertTx(ahmad, TransactionType.gave, 50000, 'غداء',
        now.subtract(const Duration(days: 2)));
    _insertTx(ahmad, TransactionType.took, 20000, '',
        now.subtract(const Duration(days: 6)));
    _insertTx(sara, TransactionType.took, 12000, 'كتب', now);
    _insertTx(mohammad, TransactionType.gave, 15000, 'إيجار',
        now.subtract(const Duration(days: 1)));
  }

  int _insertPerson(String name) {
    final id = _nextPersonId++;
    _people.add(Person(id: id, name: name));
    return id;
  }

  void _insertTx(int personId, TransactionType type, int amount, String note,
      DateTime date) {
    _txs.add(DebtTransaction(
      id: _nextTxId++,
      personId: personId,
      type: type,
      amount: amount,
      note: note,
      date: date,
    ));
  }

  @override
  Future<List<Person>> getPeople() async =>
      [..._people]..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<Person?> getPerson(int id) async =>
      _people.where((p) => p.id == id).firstOrNull;

  @override
  Future<int> addPerson(String name) async => _insertPerson(name);

  @override
  Future<void> deletePerson(int id) async {
    _people.removeWhere((p) => p.id == id);
    _txs.removeWhere((t) => t.personId == id); // مثل ON DELETE CASCADE
  }

  @override
  Future<List<DebtTransaction>> getAllTransactions() async => [..._txs];

  @override
  Future<List<DebtTransaction>> getTransactionsFor(int personId) async =>
      _txs.where((t) => t.personId == personId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  @override
  Future<void> addTransaction(DebtTransaction t) async =>
      _insertTx(t.personId, t.type, t.amount, t.note, t.date);
}
