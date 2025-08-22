// <-- 1. IMPORT ADDED to fix the 'Colors' error
import 'package:flutter/material.dart';
import '../theme/themes.dart';
import './pageViewTextRow.dart';
import '../modals/pageViewBoxTextRow.dart';

class SubscriptionDetailBox extends StatelessWidget {
  const SubscriptionDetailBox({
    Key? key,
    required this.color,
    required this.amount,
    required this.type,
    required this.subscriptionTextList,
    required this.bottomText,
    required this.isSelected,
  }) : super(key: key);

  final Color color;
  final int amount;
  final String type;
  final List<PageViewBoxTextRow> subscriptionTextList;
  final String bottomText;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      margin: EdgeInsets.symmetric(vertical: isSelected ? 10 : 25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.0),
        border: isSelected
            ? Border.all(color: AppTheme.fitnessappTheme.primaryColor, width: 3)
            : null,
        boxShadow: isSelected
            ? [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 2,
            offset: Offset(0, 4),
          )
        ]
            : [],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 17.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    child: Container(
                      height: 15,
                      width: 300,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20.0),
                            topRight: Radius.circular(20.0)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 11),
                    child: Container(
                      width: 300,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(20.0),
                            bottomRight: Radius.circular(20.0)),
                        color: Colors.grey.withOpacity(0.2),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(25.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("$amount",
                                      style: AppTheme.subscriptionAmountTS),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text("KR", style: AppTheme.subTitile),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(type, style: AppTheme.subTitile),
                            ),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: List.generate(
                                    subscriptionTextList.length,
                                        (index) {
                                      return PageViewTextRow(
                                        // <-- 2. HANDLED NULL VALUES
                                        check: subscriptionTextList[index].check ?? false,
                                        text: subscriptionTextList[index].text ?? '',
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 30,
            ),
            Text(bottomText,
                textAlign: TextAlign.center, style: AppTheme.black14NormalTS),
          ],
        ),
      ),
    );
  }
}