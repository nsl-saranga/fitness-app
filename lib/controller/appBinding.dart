import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'UserController.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    debugPrint("AppBinding dependencies called");

    // Use lazyPut instead of put to avoid immediate initialization
    Get.lazyPut<UserController>(() => UserController(), fenix: true);

    debugPrint("UserController registered");
  }
}