import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:favorite_places/providers/user_places.dart';
import 'package:favorite_places/screens/places.dart';

// Náhrada bez databázy – v testoch nie je dostupný SQLite plugin.
class _EmptyPlacesNotifier extends UserPlacesNotifier {
  @override
  Future<void> loadPlaces() async {}
}

void main() {
  testWidgets('shows empty places list', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userPlacesProvider.overrideWith(_EmptyPlacesNotifier.new),
        ],
        child: const MaterialApp(home: PlacesScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Places'), findsOneWidget);
    expect(find.text('No places added yet.'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
}
