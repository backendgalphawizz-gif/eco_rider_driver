import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pristine_andaman_driver/DrawerPages/ReferEarn/referralModel.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../utils/constant.dart';
import 'NoData.dart';

class ReferListScreen extends StatefulWidget {
  @override
  State<ReferListScreen> createState() => _ReferListScreenState();
}

class _ReferListScreenState extends State<ReferListScreen> {
  late Future<ReferralModel?> my;

  @override
  void initState() {
    super.initState();
    my = getReferrals();
  }

  Future<ReferralModel?> getReferrals() async {
    var headers = {
      'Cookie': 'ci_session=db99906c1e2edb22edb54375ea9c52fe9134ffbf'
    };

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${baseUrl}driver_referral_history'),
    );
    request.fields.addAll({
      "driver_id": curUserId.toString(),
    });

    request.headers.addAll(headers);

    http.StreamedResponse response = await request.send();
    var responseBody = await response.stream.bytesToString();
    var jsonData = jsonDecode(responseBody);

    debugPrint("API Response: $jsonData");

    if (response.statusCode == 200) {
      if (jsonData['data'] == null || (jsonData['data'] as List).isEmpty) {
        return null;
      }
      return ReferralModel.fromJson(jsonData);
    } else {
      debugPrint("Error: ${response.reasonPhrase}");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Refer n Earn List",
          style: TextStyle(color: MyColorName.whiteTemp),
        ),
        centerTitle: true,
        backgroundColor: MyColorName.primaryLite,
        actions: [
          // IconButton(
          //   icon: const Icon(Icons.search),
          //   onPressed: () {},
          // ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<ReferralModel?>(
          future: my,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data == null) {
              return NoDataFound(slug: 'Refer');
            }

            final referralModel = snapshot.data!;
            return ListView.builder(
              itemCount: referralModel.data?.length ?? 0,
              itemBuilder: (context, index) {
                final item = referralModel.data![index];
                return Container(
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        offset: Offset(1, 1),
                        blurRadius: 5,
                        color: Colors.grey.shade300,
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Refferal Name: ${item.referrerName ?? ''}",
                          style: TextStyle(
                              color: MyColorName.primaryLite,
                              fontWeight: FontWeight.w600)),
                      Text("Status: ${item.status ?? ''}",
                          style: TextStyle(
                              color: MyColorName.primaryLite,
                              fontWeight: FontWeight.w600)),
                      Text("Refferal Amount : ₹${item.referralBonus ?? ''}",
                          style: TextStyle(
                              color: MyColorName.primaryLite,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
