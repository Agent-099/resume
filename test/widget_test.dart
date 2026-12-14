import 'package:flutter_test/flutter_test.dart';
import 'package:kimsan_resume/main.dart';

void main() {
  testWidgets('resume page shows the name', (tester) async {
    await tester.pumpWidget(const ResumeApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Kimsan Veth'), findsOneWidget);
  });
}
