import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopease_luxe/models/product.dart';
import 'package:shopease_luxe/screens/product_detail_screen.dart';
import 'package:shopease_luxe/widgets/product_image.dart';

void main() {
  test('makeup catalog includes several distinct products', () {
    final makeupProducts = ProductList.all
        .where((product) => product.category == 'Makeup')
        .toList();

    expect(makeupProducts.length, greaterThanOrEqualTo(5));
    expect(makeupProducts.map((product) => product.id).toSet().length,
        makeupProducts.length);
  });

  testWidgets('mascara uses the bundled local product photo', (tester) async {
    final mascara = ProductList.all.firstWhere(
      (product) => product.id == 'makeup-002',
    );
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: ProductImage(product: mascara))),
    );
    await tester.pumpAndSettle();

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, isA<AssetImage>());
    expect((image.image as AssetImage).assetName, 'assets/images/mascara.jpg');
  });

  testWidgets('tapping a color visibly updates the selected product color',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(product: ProductList.all.first),
      ),
    );

    expect(find.text('Selected color: Black'), findsOneWidget);
    await tester.ensureVisible(find.text('Blue').first);
    await tester.tap(find.text('Blue').first);
    await tester.pumpAndSettle();

    expect(find.text('Selected color: Blue'), findsOneWidget);
  });

  testWidgets('tapping a lipstick shade updates the selected shade',
      (tester) async {
    final lipstick = ProductList.all.firstWhere(
      (product) => product.id == 'makeup-001',
    );
    await tester.pumpWidget(
      MaterialApp(home: ProductDetailScreen(product: lipstick)),
    );

    expect(find.text('Selected shade: Classic Red'), findsOneWidget);
    await tester.ensureVisible(find.text('Berry').first);
    await tester.tap(find.text('Berry').first);
    await tester.pumpAndSettle();

    expect(find.text('Selected shade: Berry'), findsOneWidget);
  });
}
