import 'package:animation_wrappers/animation_wrappers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:pristine_andaman_driver/Components/custom_button.dart';
import 'package:pristine_andaman_driver/Components/entry_field.dart';
import 'package:pristine_andaman_driver/Model/intercity_model.dart';
import 'package:pristine_andaman_driver/Model/my_ride_model.dart';
import 'package:pristine_andaman_driver/Theme/style.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';

import '../DrawerPages/Home/offline_page.dart';

class CompleteRideDialog extends StatefulWidget {
  MyRideModel model;

  CompleteRideDialog(this.model);
  @override
  _CompleteRideDialogState createState() => _CompleteRideDialogState();
}

class _CompleteRideDialogState extends State<CompleteRideDialog> {
  double rating = 0.0;

  TextEditingController desCon = new TextEditingController();

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    final primary = MyColorName.primaryLite;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context);
          return Future.value();
        },
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header banner ──────────────────────────────────────────
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded,
                        color: Colors.white, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      'Ride Completed',
                      style: theme.textTheme.titleMedium!.copyWith(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Rider info ──────────────────────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Avatar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Image.network(
                            widget.model.userImage.toString(),
                            height: 64,
                            width: 64,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              height: 64,
                              width: 64,
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.person,
                                  size: 34, color: Colors.grey[500]),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Name + vehicle
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${widget.model.username}',
                                style: theme.textTheme.titleMedium!.copyWith(
                                    fontWeight: FontWeight.bold, fontSize: 16),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              if ((widget.model.tripType ?? '').isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '${widget.model.tripType}',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: primary,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              if ((widget.model.vehicleModel ?? '').isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    '${widget.model.vehicleModel}',
                                    style: theme.textTheme.bodySmall!
                                        .copyWith(color: Colors.grey[600]),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Divider(height: 1),
                    const SizedBox(height: 16),

                    // ── Fare + Payment row ──────────────────────────────
                    Row(
                      children: [
                        // Fare card
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.currency_rupee_rounded,
                            iconColor: primary,
                            label: getTranslated(context, 'RIDE_FARE') ?? 'Ride Fare',
                            value: '\u{20B9} ${widget.model.amount}',
                            valueColor: primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Payment card
                        Expanded(
                          child: _InfoCard(
                            icon: Icons.account_balance_wallet_rounded,
                            iconColor: Colors.green[700]!,
                            label: getTranslated(context, 'PAYMENT_VIA') ?? 'Payment Via',
                            value: '${widget.model.paymentMedia}',
                            valueColor: Colors.green[700]!,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 14),

                    // ── Route section ───────────────────────────────────
                    _RouteRow(
                      pickupAddress: '${widget.model.pickupAddress}',
                      dropAddress: '${widget.model.dropAddress}',
                      primaryColor: primary,
                    ),

                    const SizedBox(height: 24),

                    // ── Submit button ───────────────────────────────────
                    SizedBox(
                      width: double.infinity,
                      child: !status
                          ? ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                elevation: 2,
                              ),
                              onPressed: () {
                                setState(() => status = true);
                                Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => OfflinePage('')),
                                    (route) => false);
                              },
                              child: Text(
                                getTranslated(context, 'SUBMIT') ?? 'Submit',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold),
                              ),
                            )
                          : Center(
                              child: CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    MyColorName.primaryLite),
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool status = false;

  rateOrder(driverId, bookingId) async {
    await App.init();
    Map param = {
      "driver_id": driverId,
      "comments": desCon.text == "" ? "No Comments" : desCon.text,
      "booking_id": bookingId,
      "rating": rating.toString(),
      "user_id": curUserId,
    };
    Map response = await apiBase.postAPICall(
        Uri.parse(baseUrl1 + "payment/AddReviews"), param);
    setState(() {
      status = false;
    });
    UI.setSnackBar(response['message'], context,
        color: MyColorName.primaryLite);
  }
}

// ── Helper widgets ──────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;

  const _InfoCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: valueColor),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RouteRow extends StatelessWidget {
  final String pickupAddress;
  final String dropAddress;
  final Color primaryColor;

  const _RouteRow({
    required this.pickupAddress,
    required this.dropAddress,
    required this.primaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline dots
        Column(
          children: [
            const SizedBox(height: 3),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green[600],
              ),
            ),
            Container(
              width: 2,
              height: 30,
              color: Colors.grey[300],
            ),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor,
              ),
            ),
          ],
        ),
        const SizedBox(width: 12),
        // Address texts
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pickupAddress,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 16),
              Text(
                dropAddress,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RateRideDialog1 extends StatefulWidget {
  IntercityRideModel model;

  RateRideDialog1(this.model);
  @override
  _RateRideDialog1State createState() => _RateRideDialog1State();
}

class _RateRideDialog1State extends State<RateRideDialog1> {
  double rating = 0.0;
  TextEditingController desCon = new TextEditingController();
  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Dialog(
      child: FadedSlideAnimation(
        child: SingleChildScrollView(
          child: Container(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back),
                      color: Theme.of(context).primaryColor,
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 60,
                              width: 60,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  imagePath +
                                      widget.model.driverImage.toString(),
                                  height: 72,
                                  width: 72,
                                ),
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              '${widget.model.driverName}',
                              style: theme.textTheme.titleLarge!
                                  .copyWith(fontSize: 18, letterSpacing: 1.2),
                            ),
                            SizedBox(height: 10),
                            Text(
                              '${widget.model.taxiType}',
                              style: theme.textTheme.bodySmall!
                                  .copyWith(fontSize: 12),
                            ),
                            Text(
                              '${widget.model.car_no}',
                              style: theme.textTheme.bodyLarge!
                                  .copyWith(fontSize: 13.5),
                            ),
                          ],
                        ),
                      ),
                      Spacer(),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              getTranslated(context, 'RIDE_FARE')!,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(
                                      color: Theme.of(context).hintColor,
                                      fontSize: 18),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '\u{20B9} ${widget.model.amount}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium!
                                  .copyWith(
                                      color: Theme.of(context).primaryColor),
                            ),
                            SizedBox(height: 24),
                            Text(
                              getTranslated(context, 'PAYMENT_VIA')!,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge!
                                  .copyWith(
                                      color: Theme.of(context).hintColor,
                                      fontSize: 18),
                            ),
                            SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet,
                                  color: theme.primaryColor,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text('${widget.model.transaction}')
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                ListTile(
                  title: Text(
                    getTranslated(context, 'RIDE_INFO')!,
                    style: theme.textTheme.titleLarge!
                        .copyWith(color: theme.hintColor, fontSize: 16.5),
                  ),
                  trailing: Text('${widget.model.km} km',
                      style: theme.textTheme.titleLarge),
                ),
                ListTile(
                  horizontalTitleGap: 0,
                  leading: Icon(
                    Icons.location_on,
                    color: theme.primaryColor,
                  ),
                  title: Text(
                    '${widget.model.pickupAddress}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
                ListTile(
                  horizontalTitleGap: 0,
                  leading: Icon(
                    Icons.navigation,
                    color: theme.primaryColor,
                  ),
                  title: Text(
                    '${widget.model.dropAddress}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Divider(),
                SizedBox(
                  height: 20,
                ),
                Center(
                  child: Text(getTranslated(context, 'RATE_YOUR_RIDE')!,
                      style: theme.textTheme.titleLarge!
                          .copyWith(color: theme.hintColor)),
                ),
                SizedBox(
                  height: 20,
                ),
                Center(
                  child: RatingBar(
                    initialRating: rating,
                    direction: Axis.horizontal,
                    allowHalfRating: true,
                    itemCount: 5,
                    itemSize: 36,
                    ratingWidget: RatingWidget(
                      full: Icon(
                        Icons.star,
                        color: AppTheme.primaryColor,
                      ),
                      half: Icon(
                        Icons.star_half_rounded,
                        color: AppTheme.primaryColor,
                      ),
                      empty: Icon(
                        Icons.star_border_rounded,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                    itemPadding: EdgeInsets.zero,
                    onRatingUpdate: (rating1) {
                      print(rating1);
                      setState(() {
                        rating = rating1;
                      });
                    },
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                EntryField(
                  controller: desCon,
                  hint: getTranslated(context, 'ADD_COMMENT'),
                ),
                SizedBox(
                  height: 20,
                ),
                !status
                    ? CustomButton(
                        onTap: () {
                          setState(() {
                            status = true;
                          });
                          rateOrder(
                              widget.model.driverId, widget.model.bookingId);
                        },
                        text: getTranslated(context, 'SUBMIT'),
                      )
                    : Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.primaryColor),
                        ),
                      ),
              ],
            ),
          ),
        ),
        beginOffset: Offset(0, 0.3),
        endOffset: Offset(0, 0),
        slideCurve: Curves.linearToEaseOut,
      ),
    );
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool status = false;
  rateOrder(driverId, bookingId) async {
    await App.init();
    Map param = {
      "driver_id": driverId,
      "comments": desCon.text == "" ? "No Comments" : desCon.text,
      "booking_id": bookingId,
      "rating": rating.toString(),
      "user_id": curUserId,
    };
    Map response = await apiBase.postAPICall(
        Uri.parse(baseUrl1 + "payment/AddReviews"), param);
    setState(() {
      status = false;
    });
    UI.setSnackBar(response['message'], context,
        color: AppTheme.primaryColor);
    if (response['status']) {
      // Navigator.pushAndRemoveUntil(
      //     context,
      //     MaterialPageRoute(builder: (context) => SearchLocationPage()),
      //         (route) => false);
    }
  }
}
