import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:orelle_bijoux/data/products_data.dart';
import 'package:orelle_bijoux/main.dart';
import 'package:orelle_bijoux/models/cart_item.dart';
import 'package:orelle_bijoux/screens/admin_product_form_screen.dart';
import 'package:orelle_bijoux/screens/checkout_screen.dart';
import 'package:orelle_bijoux/state/shop_state.dart';
import 'package:orelle_bijoux/theme/app_theme.dart';
import 'package:orelle_bijoux/widgets/instagram_icon.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 1x1 transparent PNG bytes for testing Image.memory rendering.
final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    ShopState.instance.resetForTest();
  });

  testWidgets('Home screen shows the boutique name, Instagram badge, and products',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OrelleApp());

    expect(find.text('ORELLE BIJOUX'), findsOneWidget);
    expect(find.text('Soleil Ring'), findsOneWidget);
    expect(find.text('@orelle.bijoux'), findsOneWidget);
    expect(find.byType(InstagramBadge), findsOneWidget);
  });

  testWidgets('Home screen scrolls down smoothly to reveal lower products',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OrelleApp());

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Rosée Earrings'),
      300,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('Rosée Earrings'), findsOneWidget);
  });

  testWidgets('Checkout screen renders delivery options without ListTile exception',
      (WidgetTester tester) async {
    final first = products.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CheckoutScreen(
          items: [CartItem(product: first, quantity: 1)],
          subtotal: first.price,
        ),
      ),
    );

    expect(find.text('CHECKOUT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin button opens Boutique Admin screen from Home',
      (WidgetTester tester) async {
    await tester.pumpWidget(const OrelleApp());

    await tester.tap(find.byTooltip('Boutique admin'));
    await tester.pumpAndSettle();

    expect(find.text('BOUTIQUE ADMIN'), findsOneWidget);
    expect(find.text('Add new product'), findsOneWidget);
  });

  testWidgets(
      'AdminProductFormScreen validates fields and saves product with Camera or Gallery photo',
      (WidgetTester tester) async {
    ImageSource? lastSource;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: AdminProductFormScreen(
          onPickImage: (source) async {
            lastSource = source;
            return XFile.fromData(_samplePngBytes, name: 'gold_ring.png');
          },
          onSaveImage: (file) async => (path: '', bytes: await file.readAsBytes()),
        ),
      ),
    );

    // Scroll down to submit empty form and verify photo + field validation.
    final formScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Add to boutique'),
      300,
      scrollable: formScrollable,
    );
    await tester.drag(formScrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add to boutique'));
    await tester.tap(find.text('Add to boutique'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Please take a photo or pick one from the gallery.'),
      -300,
      scrollable: formScrollable,
    );
    expect(
      find.text('Please take a photo or pick one from the gallery.'),
      findsOneWidget,
    );

    // Pick from camera, then gallery.
    await tester.drag(formScrollable, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Camera'));
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(lastSource, ImageSource.camera);

    await tester.ensureVisible(find.text('Gallery'));
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(lastSource, ImageSource.gallery);
    expect(find.text('Remove photo'), findsOneWidget);

    // Fill in product details and save.
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Product name'),
      200,
      scrollable: formScrollable,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Product name'),
      'Lune Gold Ring',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Price (TND)'),
      200,
      scrollable: formScrollable,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price (TND)'),
      '640',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Weight (g)'),
      '3.6',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Description'),
      200,
      scrollable: formScrollable,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Handcrafted 18k gold ring with satin finish.',
    );

    await tester.scrollUntilVisible(
      find.text('Add to boutique'),
      300,
      scrollable: formScrollable,
    );
    await tester.drag(formScrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add to boutique'));
    await tester.tap(find.text('Add to boutique'));
    await tester.pumpAndSettle();

    expect(ShopState.instance.customProducts.length, 1);
    final saved = ShopState.instance.customProducts.first;
    expect(saved.name, 'Lune Gold Ring');
    expect(saved.price, 640);
    expect(saved.weightGrams, 3.6);
    expect(saved.isCustom, isTrue);
    expect(saved.imageBytes, isNotNull);
  });
}
