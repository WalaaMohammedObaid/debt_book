import 'package:sqflite/sqflite.dart';

import '../domain/debt_repository.dart';
import '../domain/entities.dart';

class SqfliteDebtRepository implements DebtRepository {
  final Database _db;
  SqfliteDebtRepository(this._db);

  @override
  Future<List<Person>> getPeople() async {
    final rows = await _db.query('people', orderBy: 'name');
    return rows.map(_personFromRow).toList();
  }

  @override
  Future<Person?> getPerson(int id) async {
    final rows =
        await _db.query('people', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : _personFromRow(rows.first);
  }

  @override
  Future<int> addPerson(String name) => _db.insert('people', {'name': name});

  @override
  Future<void> deletePerson(int id) =>
      _db.delete('people', where: 'id = ?', whereArgs: [id]);

  @override
  Future<List<DebtTransaction>> getAllTransactions() async {
    final rows = await _db.query('transactions');
    return rows.map(_transactionFromRow).toList();
  }

  @override
  Future<List<DebtTransaction>> getTransactionsFor(int personId) async {
    final rows = await _db.query(
      'transactions',
      where: 'person_id = ?',
      whereArgs: [personId],
      orderBy: 'date DESC',
    );
    return rows.map(_transactionFromRow).toList();
  }

  @override
  Future<void> addTransaction(DebtTransaction t) =>
      _db.insert('transactions', _transactionToRow(t));
}

// ---- Mappers: تحويل بين صفوف قاعدة البيانات وكيانات Domain ----
Person _personFromRow(Map<String, Object?> r) =>
    Person(id: r['id'] as int, name: r['name'] as String);

DebtTransaction _transactionFromRow(Map<String, Object?> r) => DebtTransaction(
      id: r['id'] as int,
      personId: r['person_id'] as int,
      type: TransactionType.values.byName(r['type'] as String),
      amount: r['amount'] as int,
      note: r['note'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(r['date'] as int),
    );

Map<String, Object?> _transactionToRow(DebtTransaction t) => {
      'person_id': t.personId,
      'type': t.type.name,
      'amount': t.amount,
      'note': t.note,
      'date': t.date.millisecondsSinceEpoch,
    };
