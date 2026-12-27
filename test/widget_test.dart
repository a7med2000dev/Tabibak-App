import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabibak/core/validators.dart';
import 'package:tabibak/l10n/app_localizations.dart';
import 'package:tabibak/shared/widgets/app_button.dart';
import 'package:tabibak/shared/widgets/app_text_field.dart';

Widget wrap(Widget child) {
  return MaterialApp(
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

// A small form like the login form: email + password + button.
class _TestForm extends StatelessWidget {
  final formKey = GlobalKey<FormState>();

  _TestForm();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          AppTextField(label: 'email', ltr: true, validator: (v) => validateEmail(context, v)),
          AppTextField(label: 'password', password: true, validator: (v) => validatePassword(context, v)),
          AppButton(text: 'go', onPressed: () => formKey.currentState!.validate()),
        ],
      ),
    );
  }
}

void main() {
  testWidgets('form shows Arabic errors for empty and wrong input', (tester) async {
    await tester.pumpWidget(wrap(_TestForm()));
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('هذا الحقل مطلوب'), findsOneWidget);
    expect(find.text('8 أحرف على الأقل، وتتضمن رقمًا.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'abcdefg1');
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
    expect(find.text('8 أحرف على الأقل، وتتضمن رقمًا.'), findsNothing);
  });

  testWidgets('button shows a spinner while loading', (tester) async {
    await tester.pumpWidget(wrap(const AppButton(text: 'زر', loading: true)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
