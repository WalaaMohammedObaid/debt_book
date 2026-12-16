import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../view_models/person_detail_view_model.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/common_widgets.dart';

class PersonDetailScreen extends ConsumerWidget {
  final int personId;
  const PersonDetailScreen({super.key, required this.personId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(personDetailViewModelProvider(personId));
    final vm = ref.read(personDetailViewModelProvider(personId).notifier);

    return Scaffold(
      appBar: AppBar(title: Text(state.valueOrNull?.person.name ?? '')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTransaction(context, vm),
        child: const Icon(Icons.add),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('حدث خطأ: $e')),
        data: (details) => Column(children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                const Text('الرصيد:', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                BalanceLabel(balance: details.balance, large: true),
                const Spacer(),
                if (details.balance != 0)
                  OutlinedButton.icon(
                    onPressed: () => _run(context, vm.settle()),
                    icon: const Icon(Icons.done_all),
                    label: const Text('تسوية'),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: details.transactions.isEmpty
                ? const Center(child: Text('لا توجد عمليات'))
                : ListView.separated(
                    itemCount: details.transactions.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) =>
                        TransactionTile(transaction: details.transactions[i]),
                  ),
          ),
        ]),
      ),
    );
  }

  Future<void> _addTransaction(
      BuildContext context, PersonDetailViewModel vm) async {
    final input = await showModalBottomSheet<TransactionInput>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AddTransactionSheet(),
    );
    if (input == null || !context.mounted) return;
    await _run(
      context,
      vm.addTransaction(
        type: input.type,
        amountText: input.amountText,
        note: input.note,
      ),
    );
  }

  Future<void> _run(BuildContext context, Future<String?> action) async {
    final error = await action;
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }
}
