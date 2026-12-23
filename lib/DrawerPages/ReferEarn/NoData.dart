import 'package:flutter/material.dart';

class NoDataFound extends StatelessWidget {
  final String slug;

  const NoDataFound({Key? key, required this.slug}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'assets/Call.png', // PNG ke liye Image.asset
            height: MediaQuery.of(context).size.height * .2,
          ),
          const SizedBox(height: 8),
          Text(
            "No $slug Found",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          )
        ],
      ),
    );
  }
}
