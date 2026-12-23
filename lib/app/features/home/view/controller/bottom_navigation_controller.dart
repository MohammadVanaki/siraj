import 'package:get/get.dart';

class BottomNavigationController extends GetxController {
  final RxInt selectedIndex = 0.obs;
  final RxBool isCollapsed = false.obs;

  void onItemTapped(int index) {
    selectedIndex.value = index;
    if (isCollapsed.value) {
      isCollapsed.value = false;
    }
  }

  void setCollapsed(bool collapsed) {
    if (isCollapsed.value != collapsed) {
      isCollapsed.value = collapsed;
    }
  }
}
