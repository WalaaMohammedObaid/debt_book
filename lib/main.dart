import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/app_database.dart';
import 'data/in_memory_debt_repository.dart';
import 'data/sqflite_debt_repository.dart';
import 'di/providers.dart';
import 'domain/debt_repository.dart';
import 'presentation/screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // حقن الاعتمادية: نختار تنفيذ المستودع حسب المنصة
  final DebtRepository repository = kIsWeb
      ? InMemoryDebtRepository(withSampleData: true)
      : SqfliteDebtRepository(await AppDatabase.open());

  runApp(ProviderScope(
    overrides: [debtRepositoryProvider.overrideWithValue(repository)],
    child: const DebtBookApp(),
  ));
}

class DebtBookApp extends StatelessWidget {
  const DebtBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دفتر الديون',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const PeopleScreen(),
    );
  }
}
