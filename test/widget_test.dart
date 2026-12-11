import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rozmarre/main.dart';

void main() {
  testWidgets('An empty list can add, complete and reopen a task', (
    tester,
  ) async {
    await tester.pumpWidget(const RozmarreApp());
    await tester.pumpAndSettle();

    final empty = find.text('هنوز کاری ثبت نشده');
    expect(empty, findsOneWidget);
    expect(Directionality.of(tester.element(empty)), TextDirection.rtl);

    await tester.tap(find.text('افزودن کار'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت کار'));
    await tester.pumpAndSettle();
    expect(find.text('عنوان کار را وارد کنید.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '  کار آزمایشی  ');
    await tester.enterText(find.byType(TextFormField).last, 'جزئیات');
    await tester.tap(find.widgetWithText(ChoiceChip, 'زیاد'));
    final date = find.text('انتخاب تاریخ');
    await tester.ensureVisible(date);
    await tester.tap(date);
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    final l10n = MaterialLocalizations.of(
      tester.element(find.byType(DatePickerDialog)),
    );
    await tester.tap(find.text(l10n.okButtonLabel));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ثبت کار'));
    await tester.pumpAndSettle();
    expect(empty, findsNothing);
    expect(find.text('کار آزمایشی'), findsOneWidget);
    expect(find.text('جزئیات'), findsOneWidget);
    expect(find.text('اولویت زیاد'), findsOneWidget);
    expect(find.text(l10n.formatShortMonthDay(DateTime.now())), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('انجام شده'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.text('اولویت زیاد'), findsOneWidget);
  });

  testWidgets('Back closes the form at a compact mobile width', (tester) async {
    tester.view.physicalSize = const Size(320, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const RozmarreApp(showExamples: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('افزودن کار'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('بازگشت'));
    await tester.pumpAndSettle();
    expect(find.text('فهرست کارها'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
