import 'package:flutter/material.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';

import '../utils/colors.dart';

class RowItem extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData icon;

  RowItem(this.title, this.subtitle, this.icon);

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge!
                .copyWith(color: theme.hintColor, fontSize: 14),
          ),
          SizedBox(height: 8),
          Row(
            children: [
              Icon(icon, color: MyColorName.blackTemp),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge!.copyWith(fontSize: 12),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
