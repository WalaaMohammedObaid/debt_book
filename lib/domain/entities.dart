class Person {
  final int id;
  final String name;
  const Person({required this.id, required this.name});
}

/// gave: أعطيتُه (يصبح مديناً لي)، took: أخذتُ منه
enum TransactionType { gave, took }

class DebtTransaction {
  final int? id;
  final int personId;
  final TransactionType type;
  final int amount; // بالقروش، موجب دائماً
  final String note;
  final DateTime date;

  const DebtTransaction({
    this.id,
    required this.personId,
    required this.type,
    required this.amount,
    required this.note,
    required this.date,
  });

  /// أثر العملية على الرصيد: موجب = الشخص مدين لي
  int get signedAmount => type == TransactionType.gave ? amount : -amount;
}

class PersonBalance {
  final Person person;
  final int balance;
  const PersonBalance({required this.person, required this.balance});
}

class PersonDetails {
  final Person person;
  final List<DebtTransaction> transactions;
  final int balance;
  const PersonDetails({
    required this.person,
    required this.transactions,
    required this.balance,
  });
}

class DebtTotals {
  final int owedToMe;
  final int iOwe;
  const DebtTotals({required this.owedToMe, required this.iOwe});
}
