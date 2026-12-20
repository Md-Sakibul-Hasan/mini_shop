import 'package:get/get.dart';

import '../../../core/constants/app_constants.dart';

class HomeController extends GetxController {
  final RxString title = AppConstants.appName.obs;
}
