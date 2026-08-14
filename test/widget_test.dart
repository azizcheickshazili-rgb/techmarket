import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:techmarket/main.dart';

void main() {
  testWidgets('TechMarket démarre et affiche le catalogue', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: TechMarketApp()));

    // L'état de chargement doit apparaître immédiatement.
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Le titre de la boutique doit être visible dès le premier frame.
    expect(find.text('TechMarket'), findsOneWidget);

    // On laisse le temps au FutureProvider (fetch simulé ~900ms) de résoudre.
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // La barre de navigation doit afficher les 4 sections principales.
    expect(find.text('Catalogue'), findsOneWidget);
    expect(find.text('Favoris'), findsOneWidget);
    expect(find.text('Panier'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
