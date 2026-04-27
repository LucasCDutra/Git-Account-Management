import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:git_management/app/git_management_app.dart';
import 'package:git_management/injection/injection_container.dart';

void main() {
  testWidgets('exibe a tela inicial de gerenciamento', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await configureDependencies();

    await tester.pumpWidget(const GitManagementApp());
    await tester.pumpAndSettle();

    expect(find.text('Git Management'), findsOneWidget);
    expect(find.text('Conta ativa'), findsWidgets);
    expect(find.text('Aplicacao rapida'), findsOneWidget);
    expect(find.text('Suas identidades GitHub'), findsOneWidget);
    expect(find.text('Vinculos por contexto'), findsOneWidget);
  });
}
