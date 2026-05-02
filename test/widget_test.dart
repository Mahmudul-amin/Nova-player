import 'package:flutter_test/flutter_test.dart';
import 'package:nova_player/main.dart';
import 'package:provider/provider.dart';
import 'package:nova_player/viewmodels/home_viewmodel.dart';
import 'package:media_kit/media_kit.dart';

void main() {
  setUpAll(() {
    MediaKit.ensureInitialized();
  });

  testWidgets('NovaPlayer smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ],
        child: const NovaPlayerApp(),
      ),
    );

    // Verify that the app title is present
    expect(find.text('NovaPlayer'), findsOneWidget);
    
    // Verify tabs are present
    expect(find.text('VIDEOS'), findsOneWidget);
    expect(find.text('AUDIO'), findsOneWidget);
  });
}
