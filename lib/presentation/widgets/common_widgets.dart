import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../domain/entities.dart';

/// مكوّنات عديمة الحالة: تستقبل البيانات من الأب فقط (State Hoisting)
class BalanceLabel extends StatelessWidget {
  final int balance;
  final bool large;
  const BalanceLabel({super.key, required this.balance, this.large = false});

  @override
  Widget build(BuildContext context) {
    final (text, color) = switch (balance) {
      > 0 => ('لك ${Money.format(balance)}', Colors.green),
      < 0 => ('عليك ${Money.format(balance)}', Colors.red),
      _ => ('مُسدَّد', Colors.grey),
    };
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontWeight: FontWeight.bold,
        fontSize: large ? 20 : 14,
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  final DebtTotals totals;
  const SummaryCard({super.key, required this.totals});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Expanded(child: _item('لي عند الناس', totals.owedToMe, Colors.green)),
          Expanded(child: _item('عليّ للناس', totals.iOwe, Colors.red)),
        ]),
      ),
    );
  }

  Widget _item(String label, int amount, Color color) => Column(children: [
        Text(label),
        const SizedBox(height: 4),
        Text(
          Money.format(amount),
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: color),
        ),
      ]);
}

class TransactionTile extends StatelessWidget {
  final DebtTransaction transaction;
  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final gave = transaction.type == TransactionType.gave;
    final d = transaction.date;
    final date = '${d.year}/${d.month}/${d.day}';
    return ListTile(
      leading: Icon(
        gave ? Icons.arrow_upward : Icons.arrow_downward,
        color: gave ? Colors.green : Colors.red,
      ),
      title: Text(
        '${gave ? 'أعطيتُه' : 'أخذتُ منه'} ${Money.format(transaction.amount)}',
      ),
      subtitle: Text(
        [date, if (transaction.note.isNotEmpty) transaction.note].join(' • '),
      ),
    );
  }
}

class TextInputDialog extends StatefulWidget {
  final String title;
  final String hint;
  const TextInputDialog({super.key, required this.title, required this.hint});

  @override
  State<TextInputDialog> createState() => _TextInputDialogState();
}

class _TextInputDialogState extends State<TextInputDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(hintText: widget.hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء')),
        FilledButton(
            onPressed: () => Navigator.pop(context, _controller.text),
            child: const Text('حفظ')),
      ],
    );
  }
}
