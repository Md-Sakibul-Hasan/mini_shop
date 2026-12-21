import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mini_shop/core/network/connectivity_service.dart';
import 'package:mini_shop/core/network/dio_client.dart';
import 'package:mini_shop/core/theme/theme_controller.dart';
import 'package:mini_shop/data/models/product_category_model.dart';
import 'package:mini_shop/data/models/product_model.dart';
import 'package:mini_shop/data/models/product_response.dart';
import 'package:mini_shop/data/providers/local_storage_provider.dart';
import 'package:mini_shop/data/providers/product_api_provider.dart';
import 'package:mini_shop/data/repositories/product_repository.dart';
import 'package:mini_shop/modules/cart/controllers/cart_controller.dart';
import 'package:mini_shop/modules/cart/services/cart_storage_service.dart';
import 'package:mini_shop/modules/home/controllers/home_controller.dart';
import 'package:mini_shop/modules/home/views/home_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeProductRepository extends ProductRepository {
  _FakeProductRepository(this.products)
      : super(ProductApiProvider(DioClient()));

  final List<ProductModel> products;

  @override
  Future<ProductResponse> getProducts({int limit = 10, int skip = 0}) async {
    final page = skip >= products.length
        ? const <ProductModel>[]
        : products.skip(skip).take(limit).toList(growable: false);
    return ProductResponse(
      products: page,
      total: products.length,
      skip: skip,
      limit: limit,
    );
  }

  @override
  Future<List<ProductCategoryModel>> getCategories() async {
    return const [
      ProductCategoryModel(slug: 'beauty', name: 'Beauty'),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(Get.reset);

  testWidgets('home screen renders products from the repository', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final storage = await LocalStorageProvider().init();

    Get.put<LocalStorageProvider>(storage);
    Get.put<ThemeController>(ThemeController(storage));
    final cartStorage = Get.put<CartStorageService>(
      CartStorageService(storage),
    );
    Get.put<CartController>(CartController(cartStorage));
    Get.put<HomeController>(
      HomeController(
        _FakeProductRepository(const [
          ProductModel(
            id: 1,
            title: 'Test Product',
            description: 'A product used for widget tests.',
            category: 'beauty',
            price: 25,
            discountPercentage: 0,
            rating: 4.5,
            stock: 5,
          ),
        ]),
        ConnectivityService(),
      ),
    );

    await tester.pumpWidget(
      const GetMaterialApp(home: HomeView()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mini Shop'), findsOneWidget);
    expect(find.text('Popular Products'), findsOneWidget);
    expect(find.text('Test Product'), findsOneWidget);
    expect(find.text('\$25.00'), findsOneWidget);
    expect(find.text('Beauty'), findsOneWidget);
  });
}
