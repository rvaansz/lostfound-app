import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound/widgets/dropdown_field.dart';

void main() {
  group('DropdownField', () {
    testWidgets('menampilkan pesan validasi sampai ada yang dipilih', (tester) async {
      final formKey = GlobalKey<FormState>();
      int? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: DropdownField<int>(
                label: 'Kategori',
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Dompet')),
                  DropdownMenuItem(value: 2, child: Text('Kunci')),
                ],
                onChanged: (v) => selected = v,
                validator: (v) => v == null ? 'Pilih kategori' : null,
              ),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Pilih kategori'), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dompet').last);
      await tester.pumpAndSettle();

      expect(selected, 1);
      expect(formKey.currentState!.validate(), isTrue);
      await tester.pump();
      expect(find.text('Pilih kategori'), findsNothing);
    });
  });
}
