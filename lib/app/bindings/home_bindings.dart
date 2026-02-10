import 'package:get/get.dart';
import '../controllers/html_controller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(HtmlController(), permanent: true);
  }
}
