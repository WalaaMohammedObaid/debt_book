import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/providers.dart';
import '../../domain/entities.dart';
import '../../domain/use_cases.dart';

/// حالة الشاشة: كائن واحد غير قابل للتعديل
class PeopleState {
  final List<PersonBalance> people;
  final DebtTotals totals;
  const PeopleState({required this.people, required this.totals});
}

class PeopleViewModel extends AsyncNotifier<PeopleState> {
  @override
  Future<PeopleState> build() => _load();

  Future<PeopleState> _load() async {
    final people = await ref.read(getPeopleWithBalancesProvider)();
    return PeopleState(
      people: people,
      totals: ref.read(calculateTotalsProvider)(people),
    );
  }

  /// تُرجع رسالة خطأ أو null عند النجاح
  Future<String?> addPerson(String name) async {
    try {
      await ref.read(addPersonProvider)(name);
      state = await AsyncValue.guard(_load);
      return null;
    } on ValidationException catch (e) {
      return e.message;
    }
  }

  Future<void> deletePerson(int id) async {
    // تحديث متفائل: إزالة العنصر فوراً لأن Dismissible يتطلب ذلك
    final current = state.valueOrNull;
    if (current != null) {
      final remaining =
          current.people.where((p) => p.person.id != id).toList();
      state = AsyncData(PeopleState(
        people: remaining,
        totals: ref.read(calculateTotalsProvider)(remaining),
      ));
    }
    await ref.read(deletePersonProvider)(id);
    state = await AsyncValue.guard(_load);
  }
}

final peopleViewModelProvider =
    AsyncNotifierProvider<PeopleViewModel, PeopleState>(PeopleViewModel.new);
