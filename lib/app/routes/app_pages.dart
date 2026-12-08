import 'package:get/get.dart';
import 'package:pocketly/app/routes/app_routes.dart';
import 'package:pocketly/controllers/transaction_controller.dart';
import 'package:pocketly/views/detail/transaction_detail_view.dart';
import 'package:pocketly/views/form/transaction_form_view.dart';
import 'package:pocketly/views/home/home_view.dart';

/// Binding untuk menginisialisasi [TransactionController] saat aplikasi dimulai.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<TransactionController>(TransactionController(), permanent: true);
  }
}

/// Daftar halaman (route -> View) untuk GetMaterialApp.
class AppPages {
  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.form,
      page: () => const TransactionFormView(),
    ),
    GetPage(
      name: AppRoutes.detail,
      page: () => const TransactionDetailView(),
    ),
  ];
}
