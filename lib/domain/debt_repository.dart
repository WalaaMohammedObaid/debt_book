import 'entities.dart';

/// عقد المستودع: طبقة Domain تعرف الواجهة فقط، لا التنفيذ.
abstract interface class DebtRepository {
  Future<List<Person>> getPeople();
  Future<Person?> getPerson(int id);
  Future<int> addPerson(String name);
  Future<void> deletePerson(int id);
  Future<List<DebtTransaction>> getAllTransactions();
  Future<List<DebtTransaction>> getTransactionsFor(int personId);
  Future<void> addTransaction(DebtTransaction transaction);
}
