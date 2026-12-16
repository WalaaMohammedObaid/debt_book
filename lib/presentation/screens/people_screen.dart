import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../view_models/people_view_model.dart';
import '../widgets/common_widgets.dart';
import 'person_detail_screen.dart';

class PeopleScreen extends ConsumerWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(peopleViewModelProvider); // الحالة تنزل للواجهة

    return Scaffold(
      appBar: AppBar(title: const Text('دفتر الديون')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPerson(context, ref), // الحدث يصعد للـ ViewModel
        icon: const Icon(Icons.person_add),
        label: const Text('إضافة شخص'),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('حدث خطأ: $e')),
        data: (data) => Column(children: [
          SummaryCard(totals: data.totals),
          Expanded(
            child: data.people.isEmpty
                ? const Center(child: Text('لا يوجد أشخاص بعد'))
                : ListView.builder(
                    itemCount: data.people.length,
                    itemBuilder: (context, i) {
                      final item = data.people[i];
                      return Dismissible(
                        key: ValueKey(item.person.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: AlignmentDirectional.centerEnd,
                          padding: const EdgeInsetsDirectional.only(end: 16),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (_) =>
                            _confirmDelete(context, item.person.name),
                        onDismissed: (_) => ref
                            .read(peopleViewModelProvider.notifier)
                            .deletePerson(item.person.id),
                        child: ListTile(
                          leading: CircleAvatar(
                              child: Text(item.person.name.characters.first)),
                          title: Text(item.person.name),
                          trailing: BalanceLabel(balance: item.balance),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  PersonDetailScreen(personId: item.person.id),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }

  Future<void> _addPerson(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const TextInputDialog(title: 'إضافة شخص', hint: 'الاسم'),
    );
    if (name == null) return;
    final error =
        await ref.read(peopleViewModelProvider.notifier).addPerson(name);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<bool> _confirmDelete(BuildContext context, String name) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الشخص'),
        content: Text('سيتم حذف $name وكل عملياته. هل أنت متأكد؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('إلغاء')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('حذف')),
        ],
      ),
    );
    return result ?? false;
  }
}
