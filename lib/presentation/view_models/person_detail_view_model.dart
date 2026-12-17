import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../di/providers.dart';
import '../../domain/entities.dart';
import '../../domain/use_cases.dart';
import 'people_view_model.dart';

class PersonDetailViewModel
    extends AutoDisposeFamilyAsyncNotifier<PersonDetails, int> {
  bool _busy = false;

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

  Future<String?> settle() async {
    if (_busy) return 'تجري عملية التسوية بالفعل';
    _busy = true;
    final link = ref.keepAlive();
    try {
      return await _run(() => ref.read(settleDebtProvider)(arg));
    } catch (_) {
      return 'تعذّرت تسوية الدين. حاول مرة أخرى';
    } finally {
      _busy = false;
      link.close();
    }
  }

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
