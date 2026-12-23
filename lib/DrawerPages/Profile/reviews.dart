// import 'dart:async';
//
// import 'package:animation_wrappers/animation_wrappers.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_rating_bar/flutter_rating_bar.dart';
// import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
// import 'package:pristine_andaman_driver/Locale/strings_enum.dart';
// import 'package:pristine_andaman_driver/Model/my_ride_model.dart';
// import 'package:pristine_andaman_driver/Model/review_model.dart';
// import 'package:pristine_andaman_driver/Routes/page_routes.dart';
// import 'package:pristine_andaman_driver/Locale/locale.dart';
// import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
// import 'package:pristine_andaman_driver/utils/Session.dart';
// import 'package:pristine_andaman_driver/utils/colors.dart';
// import 'package:pristine_andaman_driver/utils/constant.dart';
// import 'package:pristine_andaman_driver/utils/widget.dart';
// import 'package:sizer/sizer.dart';
// import '../../Assets/assets.dart';
// import '../../Theme/style.dart';
// import '../app_drawer.dart';
//
// class ReviewsPage extends StatefulWidget {
//   @override
//   _ReviewsPageState createState() => _ReviewsPageState();
// }
//
// class _ReviewsPageState extends State<ReviewsPage> {
//   ApiBaseHelper apiBase = new ApiBaseHelper();
//   bool isNetwork = false;
//   bool loading = true;
//   List<ReviewModel> reviewList = [];
//   String path = "";
//   getReview(type) async {
//     try {
//       setState(() {
//         loading = true;
//       });
//       Map params = {
//         "driver_id": curUserId,
//         "type": type,
//       };
//       Map response = await apiBase.postAPICall(
//           Uri.parse(baseUrl1 + "payment/get_review"), params);
//       setState(() {
//         loading = false;
//         reviewList.clear();
//       });
//       if (response['status']) {
//         print(response['data']);
//         for (var v in response['data']) {
//           setState(() {
//             path = response['image_path'];
//             rating =
//                 double.parse(response['rating'].toString()).toStringAsFixed(2);
//             reviewList.add(ReviewModel.fromJson(v));
//           });
//         }
//       } else {
//         setSnackbar(response['message'], context);
//       }
//     } on TimeoutException catch (_) {
//       setSnackbar("Something Went Wrong", context);
//     }
//   }
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     getReview("1");
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       //drawer: AppDrawer(false),
//       appBar: AppBar(
//         leading: InkWell(
//           onTap: () => Navigator.pop(context),
//           child: Icon(
//             Icons.arrow_back_ios,
//             size: 20,
//             color: Colors.black,
//           ),
//         ),
//         backgroundColor: Colors.white,
//         centerTitle: true,
//         title: Text('Rating',
//             style: Theme.of(context)
//                 .textTheme
//                 .bodyMedium!
//                 .copyWith(fontSize: 20, color: Colors.black)),
//       ),
//       body: FadedSlideAnimation(
//         child: ListView(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(15.0),
//               child: Container(
//                 decoration: BoxDecoration(
//                     color: Color(0xff41C9B5).withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(10)),
//                 padding: EdgeInsets.all(20),
//                 child: Column(
//                   children: [
//                     Text(
//                       "Overall Rating",
//                       style: Theme.of(context)
//                           .textTheme
//                           .bodyMedium!
//                           .copyWith(fontSize: 16),
//                     ),
//                     Text(
//                       rating,
//                       style: Theme.of(context)
//                           .textTheme
//                           .bodyMedium!
//                           .copyWith(fontSize: 32),
//                     ),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         for (int i = 1; i <= 5; i++)
//                           Icon(
//                             Icons.star_rounded,
//                             color: Color(0xffFFC549),
//                             size: 25,
//                           )
//                       ],
//                     ),
//                     Text(
//                       'Based on ${reviewList.length} review',
//                       style: Theme.of(context).textTheme.titleSmall,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             // Padding(
//             //   padding:
//             //       const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
//             //   child: Text(
//             //     getTranslated(context,Strings.CURRENT_RATINGS)!.toUpperCase(),
//             //     style: Theme.of(context)
//             //         .textTheme
//             //         .bodyText1!
//             //         .copyWith(fontSize: 18),
//             //   ),
//             // ),
//             // Padding(
//             //   padding:
//             //       const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0.0),
//             //   child: Row(
//             //     children: [
//             //       Container(
//             //         padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//             //         decoration: BoxDecoration(
//             //           borderRadius: BorderRadius.circular(30),
//             //           color: AppTheme.ratingsColor,
//             //         ),
//             //         child: Row(
//             //           mainAxisSize: MainAxisSize.min,
//             //           children: [
//             //             Text(
//             //               rating,
//             //               style: Theme.of(context)
//             //                   .textTheme
//             //                   .bodyText2!
//             //                   .copyWith(fontSize: 24),
//             //             ),
//             //             SizedBox(width: 8),
//             //             Icon(
//             //               Icons.star,
//             //               color: AppTheme.starColor,
//             //               size: 20,
//             //             )
//             //           ],
//             //         ),
//             //       ),
//             //       SizedBox(
//             //         width: 12,
//             //       ),
//             //       Text(
//             //         '${reviewList.length} ' + getTranslated(context,Strings.PEOPLE_RATED)!,
//             //         style: Theme.of(context)
//             //             .textTheme
//             //             .bodyText1!
//             //             .copyWith(color: Theme.of(context).hintColor),
//             //       )
//             //     ],
//             //   ),
//             // ),
//
//             Padding(
//               padding:
//                   const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
//               child: Text(
//                 "Review",
//                 style: Theme.of(context)
//                     .textTheme
//                     .headlineSmall!
//                     .copyWith(fontWeight: FontWeight.bold),
//               ),
//             ),
//
//             // Container(
//             //   decoration: boxDecoration(radius: 10,showShadow: true),
//             //   child: Column(
//             //     crossAxisAlignment: CrossAxisAlignment.start,
//             //     children: [
//             //       Container(
//             //         height: 80,
//             //         padding:
//             //         EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//             //
//             //         child: Row(
//             //           children: [
//             //             ClipRRect(
//             //               borderRadius: BorderRadius.circular(10),
//             //               child: Container(
//             //                   width: getWidth(80),height: getWidth(80),
//             //                 child: Image.asset('assets/xuv.png',fit: BoxFit.cover,),
//             //                 //  child: Image.network(path+reviewList[index].userImage.toString(),width: getWidth(80),height: getWidth(80),)
//             //                  ),
//             //             ),
//             //             SizedBox(width: 16),
//             //             Column(
//             //               mainAxisAlignment: MainAxisAlignment.center,
//             //               crossAxisAlignment: CrossAxisAlignment.start,
//             //               children: [
//             //                 Text(
//             //                   // reviewList[index].username.toString(),
//             //                   "UserName",style: Theme.of(context).textTheme.bodyMedium,
//             //                 ),
//             //                 SizedBox(
//             //                   height: 8,
//             //                 ),
//             //                 Text(
//                               //getDate1(reviewList[index].time),
//             //                   "date",
//             //                   style: Theme.of(context).textTheme.bodySmall,
//             //                 ),
//             //               ],
//             //             ),
//             //             Spacer(),
//             //             Column(
//             //               mainAxisAlignment: MainAxisAlignment.center,
//             //               crossAxisAlignment: CrossAxisAlignment.end,
//             //               children: [
//             //                 Container(
//             //                   padding: EdgeInsets.symmetric(
//             //                       horizontal: 6, vertical: 2),
//             //                   decoration: BoxDecoration(
//             //                     borderRadius: BorderRadius.circular(30),
//             //                     color: AppTheme.ratingsColor,
//             //                   ),
//             //                   child: Row(
//             //                     mainAxisSize: MainAxisSize.min,
//             //                     children: [
//             //                       Text(
//             //                        // reviewList[index].rating.toString(),
//             //                         "rati ng",
//             //                         style: Theme.of(context)
//             //                             .textTheme
//             //                             .bodyMedium!
//             //                             .copyWith(fontSize: 14),
//             //                       ),
//             //                       SizedBox(width: 4),
//             //                       Icon(
//             //                         Icons.star,
//             //                         color: AppTheme.starColor,
//             //                         size: 14,
//             //                       )
//             //                     ],
//             //                   ),
//             //                 ),
//             //               ],
//             //             ),
//             //           ],
//             //         ),
//             //       ),
//             Container(
//               padding: EdgeInsets.only(left: 20, right: 16, bottom: 12),
//               color: MyColorName.lightGrey,
//               child: Text(
//                 // reviewList[index].comment.toString(),
//                 'comment', style: Theme.of(context).textTheme.bodyLarge,
//               ),
//             ),
//             SizedBox(height: 12),
//
//             !loading
//                 ? reviewList.length > 0
//                     ? ListView.builder(
//                         physics: NeverScrollableScrollPhysics(),
//                         itemCount: reviewList.length,
//                         shrinkWrap: true,
//                         itemBuilder: (context, index) => GestureDetector(
//                           onTap: () => Navigator.pushNamed(
//                               context, PageRoutes.rideInfoPage),
//                           child: Container(
//                             decoration:
//                                 boxDecoration(radius: 10, showShadow: true),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Container(
//                                   height: 80,
//                                   padding: EdgeInsets.symmetric(
//                                       vertical: 12, horizontal: 16),
//                                   child: Row(
//                                     children: [
//                                       ClipRRect(
//                                         borderRadius: BorderRadius.circular(10),
//                                         child: Container(
//                                             width: getWidth(80),
//                                             height: getWidth(80),
//                                             child: Image.network(
//                                               path +
//                                                   reviewList[index]
//                                                       .userImage
//                                                       .toString(),
//                                               width: getWidth(80),
//                                               height: getWidth(80),
//                                             )),
//                                       ),
//                                       SizedBox(width: 16),
//                                       Column(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           Text(
//                                             reviewList[index]
//                                                 .username
//                                                 .toString(),
//                                             style: Theme.of(context)
//                                                 .textTheme
//                                                 .bodyMedium,
//                                           ),
//                                           SizedBox(
//                                             height: 8,
//                                           ),
//                                           Text(
//                                             getDate1(reviewList[index].time),
//                                             style: Theme.of(context)
//                                                 .textTheme
//                                                 .bodySmall,
//                                           ),
//                                         ],
//                                       ),
//                                       Spacer(),
//                                       Column(
//                                         mainAxisAlignment:
//                                             MainAxisAlignment.center,
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.end,
//                                         children: [
//                                           Container(
//                                             padding: EdgeInsets.symmetric(
//                                                 horizontal: 6, vertical: 2),
//                                             decoration: BoxDecoration(
//                                               borderRadius:
//                                                   BorderRadius.circular(30),
//                                               color: AppTheme.ratingsColor,
//                                             ),
//                                             child: Row(
//                                               mainAxisSize: MainAxisSize.min,
//                                               children: [
//                                                 Text(
//                                                   reviewList[index]
//                                                       .rating
//                                                       .toString(),
//                                                   style: Theme.of(context)
//                                                       .textTheme
//                                                       .bodyMedium!
//                                                       .copyWith(fontSize: 14),
//                                                 ),
//                                                 SizedBox(width: 4),
//                                                 Icon(
//                                                   Icons.star,
//                                                   color: AppTheme.starColor,
//                                                   size: 14,
//                                                 )
//                                               ],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Container(
//                                   padding: EdgeInsets.only(
//                                       left: 20, right: 16, bottom: 12),
//                                   color: MyColorName.lightGrey,
//                                   child: Text(
//                                     reviewList[index].comment.toString(),
//                                     style:
//                                         Theme.of(context).textTheme.bodyLarge,
//                                   ),
//                                 ),
//                                 SizedBox(height: 12),
//                               ],
//                             ),
//                           ),
//                         ),
//                       )
//                     : Center(
//                         child: text(getTranslated(context, "Noreview")!,
//                             fontFamily: fontMedium,
//                             fontSize: 12.sp,
//                             textColor: Colors.black),
//                       )
//                 : Center(child: CircularProgressIndicator()),
//           ],
//         ),
//         beginOffset: Offset(0, 0.3),
//         endOffset: Offset(0, 0),
//         slideCurve: Curves.linearToEaseOut,
//       ),
//     );
//   }
// }
import 'dart:async';

import 'package:animation_wrappers/animation_wrappers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:pristine_andaman_driver/Locale/strings_enum.dart';
import 'package:pristine_andaman_driver/Model/my_ride_model.dart';
import 'package:pristine_andaman_driver/Model/review_model.dart';
import 'package:pristine_andaman_driver/Routes/page_routes.dart';
import 'package:pristine_andaman_driver/Locale/locale.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/widget.dart';
import 'package:sizer/sizer.dart';
import '../../Assets/assets.dart';
import '../../Theme/style.dart';
import '../app_drawer.dart';

class ReviewsPage extends StatefulWidget {
  @override
  _ReviewsPageState createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool loading = true;
  List<ReviewModel> reviewList = [];
  String path = "";

  getReview(type) async {
    try {
      setState(() {
        loading = true;
      });
      Map params = {
        "driver_id": curUserId,
        "type": type,
      };
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "payment/get_review"), params);
      setState(() {
        loading = false;
        reviewList.clear();
      });
      if (response['status']) {
        print(response['data']);
        for (var v in response['data']) {
          setState(() {
            path = response['image_path'];
            rating =
                double.parse(response['rating'].toString()).toStringAsFixed(2);
            reviewList.add(ReviewModel.fromJson(v));
          });
        }
      } else {
        setSnackbar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
    }
  }

  @override
  void initState() {
    super.initState();
    getReview("1");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        leading: InkWell(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: MyColorName.primaryLite,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.arrow_back_ios_new,
              size: 18,
              color: Colors.white,
            ),
          ),
        ),
        backgroundColor: MyColorName.primaryLite,
        centerTitle: true,
        title: Text(
          'Ratings & Reviews',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: loading
          ? Center(
              child: CircularProgressIndicator(
                valueColor:
                    AlwaysStoppedAnimation<Color>(MyColorName.primaryLite),
              ),
            )
          : FadedSlideAnimation(
              child: ListView(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  // Overall Rating Card
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          MyColorName.primaryLite,
                          MyColorName.primaryLite
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      // boxShadow: [
                      //   BoxShadow(
                      //     color: Color(0xff41C9B5).withOpacity(0.3),
                      //     blurRadius: 20,
                      //     offset: Offset(0, 10),
                      //   ),
                      // ],
                    ),
                    padding: EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text(
                          "Overall Rating",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              rating,
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(bottom: 8, left: 4),
                              child: Text(
                                "/5",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white.withOpacity(0.8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (int i = 1; i <= 5; i++)
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 2),
                                child: Icon(
                                  Icons.star_rounded,
                                  color: Color(0xffFFC549),
                                  size: 28,
                                ),
                              )
                          ],
                        ),
                        SizedBox(height: 12),
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Based on ${reviewList.length} ${reviewList.length == 1 ? "review" : "reviews"}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 24),

                  // Reviews Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Customer Reviews",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Color(0xFFF25019).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${reviewList.length} total',
                          style: TextStyle(
                            color: MyColorName.blackTemp,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  // Reviews List
                  reviewList.length > 0
                      ? ListView.builder(
                          physics: NeverScrollableScrollPhysics(),
                          itemCount: reviewList.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) => Container(
                            margin: EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 10,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      // User Avatar
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          boxShadow: [
                                            BoxShadow(
                                              color:
                                                  Colors.black.withOpacity(0.1),
                                              blurRadius: 8,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.network(
                                            path +
                                                reviewList[index]
                                                    .userImage
                                                    .toString(),
                                            width: 56,
                                            height: 56,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Container(
                                                width: 56,
                                                height: 56,
                                                color: Color(0xFFF25019)
                                                    .withOpacity(0.1),
                                                child: Icon(
                                                  Icons.person,
                                                  color: Color(0xFFF25019),
                                                  size: 28,
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 12),

                                      // User Info
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              reviewList[index]
                                                  .username
                                                  .toString(),
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              getDate1(reviewList[index].time),
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              reviewList[index]
                                                  .comment
                                                  .toString(),
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      // Rating Badge
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Color(0xffFFC549),
                                              Color(0xffFFB429)
                                            ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Color(0xffFFC549)
                                                  .withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              reviewList[index]
                                                  .rating
                                                  .toString(),
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                            Icon(
                                              Icons.star,
                                              color: Colors.white,
                                              size: 16,
                                            )
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // Review Comment
                                // Container(
                                //   width: double.infinity,
                                //   padding: EdgeInsets.all(16),
                                //   decoration: BoxDecoration(
                                //     color: Color(0xffF8F9FA),
                                //     borderRadius: BorderRadius.only(
                                //       bottomLeft: Radius.circular(16),
                                //       bottomRight: Radius.circular(16),
                                //     ),
                                //   ),
                                //   child: Text(
                                //     reviewList[index].comment.toString(),
                                //     style: TextStyle(
                                //       fontSize: 14,
                                //       color: Colors.black87,
                                //       height: 1.5,
                                //     ),
                                //   ),
                                // ),
                              ],
                            ),
                          ),
                        )
                      : Center(
                          child: Container(
                            padding: EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.rate_review_outlined,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                SizedBox(height: 16),
                                Text(
                                  getTranslated(context, "Noreview")!,
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
              beginOffset: Offset(0, 0.3),
              endOffset: Offset(0, 0),
              slideCurve: Curves.linearToEaseOut,
            ),
    );
  }
}
