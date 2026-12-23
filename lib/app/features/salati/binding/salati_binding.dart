import 'package:get/get.dart';
import '../controller/salati_controller.dart';

class SalatiBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SalatiController>(() => SalatiController());
  }
}
