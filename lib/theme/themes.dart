import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData fitnessappTheme = ThemeData(
    primaryColor: mainOrange,
    primaryColorDark: darkgrey,
    primaryColorLight: lightGrey,
    hintColor: mainOrange,
    dividerColor: darkgrey,
    fontFamily: 'Gilroy',
    visualDensity: VisualDensity.adaptivePlatformDensity,
  );

  //Colors
  static const Color mainOrange = Color(0xFF2E86DE);         // Changed to blue
  static const Color darkgrey = Color(0xff1A1A1A);
  static const Color creditCardBackground = Color(0xff667EEA);
  static const Color lightGrey = Color(0xffE8E8E8);
  static const Color bookedTagColor = Color(0xff00D4AA);     // Changed to teal
  static const Color cancelledTagColor = Color(0xffE53E3E);
  static const Color pendingTagColor = Color(0xffED8936);
  static const Color red = Color(0xffE53E3E);

  static TextStyle simpleNotificationTS = const TextStyle(
    color: Colors.white,
  );

  static TextStyle customTS(Color color, FontWeight weight, double size) {
    return TextStyle(
      color: color,
      fontWeight: weight,
      fontSize: size,
      fontFamily: "Gilroy",
    );
  }

  static TextStyle miniContainerTS(Color color) {
    return TextStyle(
      color: color,
      fontSize: 9,
      fontFamily: 'Gilroy',
    );
  }

  static TextStyle errorTextField = const TextStyle(
    color: red,
    fontSize: 10,
    fontFamily: 'Gilroy',
  );
  static TextStyle miniContainerDescriptionTS = const TextStyle(
    color: Colors.black,
    fontSize: 10,
    fontFamily: 'Gilroy',
  );

  static TextStyle desciption = const TextStyle(
    color: Colors.grey,
    fontSize: 13,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
  );
  static TextStyle orangeTagTS = const TextStyle(
    color: Color(0xFF00D4AA),
    fontSize: 13,
    fontFamily: 'Gilroy',
  );
  static TextStyle orangeTagWhiteTS = const TextStyle(
    color: Colors.white,
    fontSize: 13,
    fontFamily: 'Gilroy',
  );
  static TextStyle videoMiniTopicGrayTS = const TextStyle(
    color: Color(0xFF777777),
    fontSize: 13,
    fontFamily: 'Gilroy',
  );

  static TextStyle black14NormalTS = const TextStyle(
    color: Colors.black,
    fontWeight: FontWeight.normal,
    fontSize: 14,
    fontFamily: "Gilroy",
  );
  static TextStyle black14BoldTS = const TextStyle(
    color: Colors.black,
    fontWeight: FontWeight.bold,
    fontSize: 14,
    fontFamily: "Gilroy",
  );

  static TextStyle subTitile = const TextStyle(
    color: Colors.black,
    fontSize: 15,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
  );
  static TextStyle subTitileWhite = const TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
  );
  static TextStyle subSubTitile = const TextStyle(
    color: Colors.white,
    fontSize: 15,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
  );
  static TextStyle appBarTitle = const TextStyle(
    color: mainOrange,
    fontSize: 15,
    fontWeight: FontWeight.bold,
    fontFamily: 'Gilroy',
  );
  static TextStyle textFieldLabel = const TextStyle(
    color: lightGrey,
    fontSize: 15,
    fontFamily: 'Gilroy',
  );
  static TextStyle spanButtonTS = const TextStyle(
    color: mainOrange,
    fontFamily: 'Gilroy',
    fontSize: 15,
    fontWeight: FontWeight.bold,
  );

  static TextStyle textFieldTS = const TextStyle(
    color: darkgrey,
    fontSize: 16,
    fontFamily: 'Gilroy',
  );
  static TextStyle textField = const TextStyle(
    color: Colors.grey,
    fontSize: 16,
    fontFamily: 'Gilroy',
  );
  static TextStyle dropDownNormalTS = const TextStyle(
    color: Colors.black,
    fontSize: 16,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
  );
  static TextStyle dropDownBoldTS = const TextStyle(
    color: Colors.black,
    fontSize: 16,
    fontWeight: FontWeight.bold,
    fontFamily: 'Gilroy',
  );

  static TextStyle videoTopicBlackTS = const TextStyle(
    color: Colors.black,
    fontSize: 17,
    fontFamily: 'Gilroy',
  );
  static TextStyle videoDescriptionTopicBlackTS = const TextStyle(
    color: Colors.black54,
    fontSize: 17,
    fontFamily: 'Gilroy',
  );
  static TextStyle greyTopicTS = const TextStyle(
    color: Color(0xFF707070),
    fontSize: 17,
    fontFamily: 'Gilroy',
  );
  static TextStyle greySubTopicTS = const TextStyle(
    color: Color(0xFF707070),
    fontSize: 17,
    fontWeight: FontWeight.w500,
    fontFamily: 'Gilroy',
  );
  static TextStyle orangeNumberTagTS = const TextStyle(
    color: Color(0xFF00D4AA),
    fontSize: 17,
    fontWeight: FontWeight.bold,
    letterSpacing: 3,
    fontFamily: 'Gilroy',
  );
  static TextStyle whiteLockTagTS = const TextStyle(
    color: Colors.white,
    fontSize: 17,
    fontFamily: 'Gilroy',
  );

  static TextStyle title = const TextStyle(
    color: mainOrange,
    fontSize: 18,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
    letterSpacing: 0.0,
  );
  static TextStyle linearProgressBarStartTS = const TextStyle(
    color: bookedTagColor,
    fontSize: 18,
    fontFamily: 'Gilroy',
  );
  static TextStyle linearProgressBarEndTS = const TextStyle(
    color: Color(0xFFDBDBDB),
    fontSize: 18,
    fontFamily: 'Gilroy',
  );
  static TextStyle mainButtonTS = const TextStyle(
    color: Colors.white,
    fontSize: 18,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
  );

  static TextStyle titleblack = const TextStyle(
    color: Colors.black,
    fontSize: 19,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
    letterSpacing: 0.0,
  );

  static TextStyle popUpMainTitle = const TextStyle(
    color: Colors.black,
    fontSize: 30,
    fontWeight: FontWeight.bold,
    fontFamily: 'Gilroy',
  );

  static TextStyle mainTitle = const TextStyle(
    color: Colors.white,
    fontSize: 35,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
    letterSpacing: 0.0,
  );
  static TextStyle mainBlackBoldTitleTS = const TextStyle(
    color: Colors.black,
    fontSize: 35,
    fontWeight: FontWeight.bold,
    fontFamily: 'Gilroy',
  );
  static TextStyle mainTitleBlack = const TextStyle(
    color: Colors.black,
    fontSize: 35,
    fontWeight: FontWeight.normal,
    fontFamily: 'Gilroy',
    letterSpacing: 0.0,
  );

  static TextStyle logoTitle = const TextStyle(
    color: Colors.white,
    fontSize: 46,
    fontWeight: FontWeight.bold,
    fontFamily: 'Gilroy',
  );

  static TextStyle subscriptionAmountTS = const TextStyle(
    color: Colors.black,
    fontSize: 55,
    fontWeight: FontWeight.bold,
    fontFamily: 'Gilroy',
    letterSpacing: 0.0,
  );

  static LinearGradient gradient = LinearGradient(
    colors: [
      const Color(0xFF2E86DE),
      const Color(0xFF00D4AA),
    ],
    begin: const FractionalOffset(0.0, 0.0),
    end: const FractionalOffset(1.0, 0.0),
    stops: [0.0, 1.0],
    tileMode: TileMode.clamp,
  );
}