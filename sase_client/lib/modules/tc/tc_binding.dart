import 'package:get/get.dart';
import 'tc_controller.dart';

class TcBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TcController>(() => TcController());
  }
}
