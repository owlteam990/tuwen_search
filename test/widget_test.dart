import 'package:flutter_test/flutter_test.dart';
import 'package:tuwen_search/main.dart';

void main() {
  testWidgets('home shows brand', (tester) async {
    await tester.pumpWidget(const TuwenApp());
    expect(find.text('图文搜'), findsOneWidget);
    expect(find.textContaining('0 上传'), findsOneWidget);
  });
}
