import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_management/core/services/form_validators.dart';

void main() {
  testWidgets('shows Arabic validation message for an empty device name', (
    tester,
  ) async {
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: Form(
              key: formKey,
              child: TextFormField(
                validator: (value) =>
                    FormValidators.requiredText(value, fieldName: 'اسم الجهاز'),
              ),
            ),
          ),
        ),
      ),
    );

    formKey.currentState!.validate();
    await tester.pump();

    expect(find.text('يرجى إدخال اسم الجهاز.'), findsOneWidget);
  });
}
