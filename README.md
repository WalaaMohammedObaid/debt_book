# دفتر الديون (Debt Book)

نموذج أولي لتطبيق جوال بـ Flutter لتسجيل الديون (لي / عليّ) لكل شخص.

## الأنماط المعمارية المطبّقة
- MVVM مع تدفق بيانات أحادي الاتجاه (Riverpod)
- Clean Architecture: طبقات presentation / domain / data مع Use Cases
- Repository: تنفيذان (SQLite للهاتف، وذاكرة للويب)
- Dependency Injection عبر Riverpod
- واجهة تصريحية مع State Hoisting

## هيكل المشروع
    lib/
     ├─ core/          أدوات مساعدة (المبالغ)
     ├─ domain/        الكيانات + واجهة المستودع + Use Cases
     ├─ data/          SQLite + مستودع الذاكرة
     ├─ di/            حقن الاعتماديات
     ├─ presentation/  الشاشات + ViewModels + مكوّنات الواجهة
     └─ main.dart
    test/              اختبارات الوحدة لطبقة Domain

## التشغيل
    flutter create .
    flutter pub get
    flutter run
    flutter test

## استخدام الذكاء الاصطناعي
تم تطوير المشروع بمساعدة Claude (الإصدار المجاني) في مقارنة المعماريات وتوليد الكود الأساسي،
مع مراجعة الكود وتعديله يدوياً.
