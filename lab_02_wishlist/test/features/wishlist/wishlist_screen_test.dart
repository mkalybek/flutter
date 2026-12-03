import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';
import 'package:wishlist/features/wishlist/wishlist_screen.dart';

import '../../fakes/fakes.dart';

void main() {
  testWidgets('wishlist: offline view and Retry', (tester) async {
    // A small delay keeps the model in "loading" for one frame after Retry.
    const delay = Duration(milliseconds: 10);
    final model = WishlistModel(FakeWishRepository(fail: true, delay: delay));
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider.value(
          value: model,
          child: WishlistScreen(onBrowse: () {}),
        ),
      ),
    );
    unawaited(model.load());
    await tester.pump(delay);

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(delay);
  });
}
