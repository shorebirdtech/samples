import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:plume/data/models/models.dart';
import 'package:plume/data/repositories/repositories.dart';
import 'package:plume/features/product/cubit/product_cubit.dart';

import '../../helpers/fixtures.dart';

class _MockCatalogRepository extends Mock implements CatalogRepository;

void main() {
  test('load does not emit after the page closed mid-request', () async {
    final catalog = _MockCatalogRepository();
    final pending = Completer<Product?>();
    when(() => catalog.productById(any())).thenAnswer((_) => pending.future);
    final cubit = ProductCubit(catalog, 'p1');

    final load = cubit.load();
    await cubit.close();
    pending.complete(product(priceCents: 4000));

    // Before the fix, this threw "Cannot emit new states after calling close".
    await expectLater(load, completes);
  });
}
