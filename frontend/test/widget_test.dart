import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:project_atlas/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Atlas starts and shows its six main destinations',
      (WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({'atlas_access_token': 'test-token'});
    SharedPreferences.setMockInitialValues({
      'pin_enabled': false,
      'theme': 'Light',
    });

    await tester.pumpWidget(const ProjectAtlasApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Money'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Ask'), findsOneWidget);
    expect(find.text('Shared'), findsOneWidget);
    expect(find.text('Me'), findsOneWidget);
  });
}
