import 'dart:async';

import 'package:debt_book/data/in_memory_debt_repository.dart';
import 'package:debt_book/di/providers.dart';
import 'package:debt_book/domain/entities.dart';
import 'package:debt_book/domain/use_cases.dart';
import 'package:debt_book/presentation/screens/person_detail_screen.dart';
import 'package:debt_book/presentation/view_models/person_detail_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class DelayedSettlementRepository extends InMemoryDebtRepository {
  final started = Completer<void>();
  final release = Completer<void>();
  int settlementAttempts = 0;
  bool failSettlement = false;

  @override
  Future<void> addTransaction(DebtTransaction transaction) async {
    if (transaction.note == 'تسوية') {
      settlementAttempts++;
      if (!started.isCompleted) started.complete();
      await release.future;
      if (failSettlement) throw StateError('Simulated write failure');
    }
    await super.addTransaction(transaction);
  }
}

Future<int> seedDebt(DelayedSettlementRepository repo) async {
  final id = await repo.addPerson('أحمد');
  await repo.addTransaction(DebtTransaction(
    personId: id,
    type: TransactionType.gave,
    amount: 1500,
    note: '',
    date: DateTime(2026),
  ));
  return id;
}

void main() {
  test('concurrent settle calls record exactly one settlement', () async {
    final repo = DelayedSettlementRepository();
    final id = await seedDebt(repo);
    final container = ProviderContainer(overrides: [
      debtRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    final provider = personDetailViewModelProvider(id);
    final subscription = container.listen(provider, (_, __) {});
    addTearDown(subscription.close);
    await container.read(provider.future);
    final vm = container.read(provider.notifier);

    final first = vm.settle();
    await repo.started.future;
    final duplicate = await vm.settle();
    expect(duplicate, isNotNull);
    expect(repo.settlementAttempts, 1);

    repo.release.complete();
    expect(await first, isNull);
    final txs = await repo.getTransactionsFor(id);
    expect(txs, hasLength(2));
    expect(calculateBalance(txs), 0);
    expect(container.read(provider).valueOrNull?.balance, 0);
  });

  test('settlement can be retried after a failed write', () async {
    final repo = DelayedSettlementRepository()..failSettlement = true;
    final id = await seedDebt(repo);
    final container = ProviderContainer(overrides: [
      debtRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(container.dispose);
    final provider = personDetailViewModelProvider(id);
    final subscription = container.listen(provider, (_, __) {});
    addTearDown(subscription.close);
    await container.read(provider.future);
    final vm = container.read(provider.notifier);

    repo.release.complete();
    expect(await vm.settle(), isNotNull);
    expect(calculateBalance(await repo.getTransactionsFor(id)), 1500);

    repo.failSettlement = false;
    expect(await vm.settle(), isNull);
    expect(calculateBalance(await repo.getTransactionsFor(id)), 0);
    expect(await repo.getTransactionsFor(id), hasLength(2));
  });

  testWidgets('settlement requires confirmation and disables repeat taps',
      (tester) async {
    final repo = DelayedSettlementRepository();
    final id = await seedDebt(repo);
    await tester.pumpWidget(ProviderScope(
      overrides: [debtRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(home: PersonDetailScreen(personId: id)),
    ));
    await tester.pumpAndSettle();

    final settleButton = find.widgetWithText(OutlinedButton, 'تسوية');
    await tester.tap(settleButton);
    await tester.pumpAndSettle();
    expect(find.text('تأكيد التسوية'), findsOneWidget);
    expect(repo.settlementAttempts, 0);
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(repo.settlementAttempts, 0);

    await tester.tap(settleButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('تأكيد التسوية'));
    await tester.pumpAndSettle();
    expect(repo.settlementAttempts, 1);
    expect(tester.widget<OutlinedButton>(settleButton).onPressed, isNull);

    repo.release.complete();
    await tester.pumpAndSettle();
    expect(settleButton, findsNothing);
    expect(repo.settlementAttempts, 1);
    expect(await repo.getTransactionsFor(id), hasLength(2));
    expect(calculateBalance(await repo.getTransactionsFor(id)), 0);
  });
}
