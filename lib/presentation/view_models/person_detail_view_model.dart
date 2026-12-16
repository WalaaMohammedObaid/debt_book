import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../di/providers.dart';
import '../../domain/entities.dart';
import '../../domain/use_cases.dart';
import 'people_view_model.dart';

class PersonDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<PersonDetails, int> {
  @override
  Future<PersonDetails> build(int personId) =>
      ref.read(getPersonDetailsProvider)(personId);

  Future<String?> addTransaction({
    required TransactionType type,
    required String amountText,
    required String note,
  }) async {
    final amount = Money.parse(amountText);
    if (amount == null) return 'أدخل مبلغاً صحيحاً أكبر من صفر';
    return _run(() => ref.read(addTransactionProvider)(DebtTransaction(
          personId: arg,
          type: type,
          amount: amount,
          note: note.trim(),
          date: DateTime.now(),
        )));
  }

  Future<String?> settle() => _run(() => ref.read(settleDebtProvider)(arg));

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      state = await AsyncValue.guard(
          () => ref.read(getPersonDetailsProvider)(arg));
      ref.invalidate(peopleViewModelProvider); // تحديث الشاشة الرئيسية
      return null;
    } on ValidationException catch (e) {
      return e.message;
    }
  }
}

final personDetailViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<PersonDetailViewModel, PersonDetails, int>(
        PersonDetailViewModel.new);
