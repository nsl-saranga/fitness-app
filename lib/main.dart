import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart'; // Firebase core
import 'package:new_test_gym/screens/authentication/loadingPage.dart';
import 'package:new_test_gym/theme/themes.dart';

import 'controller/appBinding.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Clear GetX state completely on restart
  Get.reset();

  runApp(
    GetMaterialApp(
      theme: AppTheme.fitnessappTheme,
      initialBinding: AppBinding(),
      home: LoadingScreen(),
      debugShowCheckedModeBanner: false,
      title: 'Kasper Sliding',
    ),
  );
}