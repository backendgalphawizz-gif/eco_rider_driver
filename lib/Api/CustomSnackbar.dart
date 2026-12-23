import 'package:flutter/material.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';

void customSnackbar(BuildContext context, String msg) {
  if (!context.mounted) return;
  try {
    final width = MediaQuery.of(context).size.width;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        decoration: BoxDecoration(
          color: MyColorName.primaryLite,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Row(
          children: [
            Icon(Icons.info, color: MyColorName.whiteTemp),
            SizedBox(width: 8.0),
            SizedBox(
              width: width / 1.5,
              child: Text(
                msg,
                maxLines: 4,
                style: TextStyle(color: MyColorName.whiteTemp),
              ),
            ),
          ],
        ),
      ),
    ));
  } catch (_) {}
}
