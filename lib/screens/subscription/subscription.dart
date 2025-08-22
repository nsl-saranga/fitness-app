import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controller/UserController.dart';
import '../../theme/themes.dart';
import '../../widget/mainButton.dart';
import '../../widget/backButtonAppBar.dart';
import '../../modals/pageViewBoxTextRow.dart';
import '../../widget/SubscriptionDetailBox.dart';
import '../mainPages/homePage.dart';

class SubscriptionPage extends StatefulWidget {
  SubscriptionPage({Key? key}) : super(key: key);

  @override
  _SubscriptionPageState createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  final userController = Get.find<UserController>();

  //variables
  int check = 1;

  List<PageViewBoxTextRow> subscription49 = [
    PageViewBoxTextRow(check: true, text: "Access to the app"),
    PageViewBoxTextRow(check: false, text: "Unlimited help & guidance"),
    PageViewBoxTextRow(check: true, text: "Customized Training Program"),
    PageViewBoxTextRow(check: false, text: "Weekly check-ins"),
    PageViewBoxTextRow(check: false, text: "Meal plan & recipes"),
    PageViewBoxTextRow(
        check: true, text: "12 Small Group Trainings \nper month"),
  ];
  List<PageViewBoxTextRow> subscription149 = [
    PageViewBoxTextRow(check: true, text: "Access to the app"),
    PageViewBoxTextRow(check: false, text: "Unlimited help & guidance"),
    PageViewBoxTextRow(check: false, text: "Customized Training Program"),
    PageViewBoxTextRow(check: false, text: "Weekly check-ins"),
    PageViewBoxTextRow(check: false, text: "Meal plan & recipes"),
    PageViewBoxTextRow(check: false, text: "12 Small Group Trainings per month"),
  ];
  List<PageViewBoxTextRow> subscription259 = [
    PageViewBoxTextRow(check: true, text: "Access to the app"),
    PageViewBoxTextRow(check: false, text: "Unlimited help & guidance"),
    PageViewBoxTextRow(check: true, text: "Customized Training Program"),
    PageViewBoxTextRow(check: false, text: "Weekly check-ins"),
    PageViewBoxTextRow(check: false, text: "Meal plan & recipes"),
    PageViewBoxTextRow(
        check: true, text: "12 Small Group Trainings \nper month"),
  ];

  bool loading = false;

  PageController pageController =
      PageController(initialPage: 1, viewportFraction: 0.8, keepPage: true);

  Future updateSubscription(int subscriptionIndex) async {
    setState(() {
      loading = true;
    });

    int subscriptionAmount; // Use a more descriptive name
    if (subscriptionIndex == 0) {
      subscriptionAmount = 49;
    } else if (subscriptionIndex == 1) {
      subscriptionAmount = 149;
    } else { // Simplified from else if
      subscriptionAmount = 259;
    }

    try {
      // REMOVED THE INTERNETADDRESS.LOOKUP
      await userController.updateSubscription(subscriptionAmount);

      // Ensure the widget is still mounted before navigating
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (BuildContext context) => HomePage(index: 0),
          ),
        );
      }
    } on FirebaseException catch (e) {
      debugPrint("Firebase error code :: " + e.code);
      String message = "An error occurred. Please try again.";
      if (e.code == 'network-request-failed') {
        message = "Please check your network connection.";
      }
      Get.snackbar("Subscription failed!", message,
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } catch (e) {
      debugPrint("Generic error code :: " + e.toString());
      Get.snackbar("Subscription failed!", "An unexpected error occurred. Try again later!",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    }

    // Check if mounted before calling setState to avoid errors
    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    double height = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: BackButtonAppBar(
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          height: height,
          width: width,
          child: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(
                  height: height * 0.01,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Text("Nice to meet you!",
                        style: AppTheme.mainTitleBlack),
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 50),
                    child: Text(
                        "Choose the plan that works best for you",
                        style: AppTheme.subTitile),
                  ),
                ),
                SizedBox(
                  height: 30,
                ),
                Container(
                  height: 450,
                  child: PageView(
                    controller: pageController,
                    reverse: false,
                    physics: AlwaysScrollableScrollPhysics(),
                    onPageChanged: (int index) {
                      setState(() {
                        check = index;
                      });
                    },
                    children: [
                      SubscriptionDetailBox(
                        color: Color(0xFF95B8D1),
                        amount: 49,
                        type: "Per month",
                        subscriptionTextList: subscription49,
                        bottomText: "Read more on the website",
                          isSelected: check == 0,
                      ),
                      SubscriptionDetailBox(
                        color: Color(0xFF2E86DE),
                        amount: 149,
                        type: "Per month",
                        subscriptionTextList: subscription149,
                        bottomText: "Read more on the website",
                          isSelected: check == 1,
                      ),
                      SubscriptionDetailBox(
                        color: Color(0xFFEDAFB8),
                        amount: 259,
                        type: "Per month",
                        subscriptionTextList: subscription259,
                        bottomText: "Read more on the website",
                          isSelected: check == 2,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: height * 0.05, // This applies padding to both top and bottom
                  ),
                  child: MainButton(
                    height: height,
                    width: width,
                    loading: loading,
                    text: "Choose subscription",
                    onPressed: () {
                      if (!loading) {
                        updateSubscription(check);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
