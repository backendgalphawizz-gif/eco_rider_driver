import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import '../../Model/dailyrideModel.dart';
import '../../Model/earninghistoryModel.dart';
import '../../Model/earningsummaryModel.dart';

class EarningsSummaryScreen extends StatefulWidget {
  final String driverId;

  const EarningsSummaryScreen({Key? key, required this.driverId})
      : super(key: key);

  @override
  State<EarningsSummaryScreen> createState() => _EarningsSummaryScreenState();
}

class _EarningsSummaryScreenState extends State<EarningsSummaryScreen> {
  String selectedPeriod = 'today';
  bool isLoading = false;
  earningSummaryModel? earningsData;
  earninghistoryModel? paymentHistoryData; // Changed from dailyrideModel
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    print('Driver ID: ${widget.driverId}');
    fetchEarningsSummary();
  }

  Future<void> fetchEarningsSummary() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      var headers = {
        'Cookie': 'ci_session=6f9e813c6d1f8e1cd8c4a16998cc62de357cadf7'
      };

      var request = http.MultipartRequest(
          'POST',
          Uri.parse(
              'https://developmentalphawizz.com/eco_rider/api/Authentication/earnings_summary'));

      request.fields.addAll({
        'driver_id': widget.driverId,
        'period': selectedPeriod,
        'date': DateFormat('yyyy-MM-dd').format(DateTime.now())
      });
      print('earnigd:_____${request.fields}______');

      request.headers.addAll(headers);

      print('Fetching earnings summary for period: $selectedPeriod');

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print('Earnings Response: $responseBody');

        var jsonData = json.decode(responseBody);

        if (jsonData['status'] == true) {
          setState(() {
            earningsData = earningSummaryModel.fromJson(jsonData);
          });
          await fetchRideHistory(); // Changed from fetchDailyRideDetails
        } else {
          setState(() {
            errorMessage = jsonData['message'] ?? 'Failed to load data';
          });
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error fetching earnings: $e');
      setState(() {
        errorMessage = 'Failed to load earnings data';
      });
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  // New method - fetches ride history instead of daily ride details
  Future<void> fetchRideHistory() async {
    try {
      var headers = {
        'Cookie': 'ci_session=74c2b9010da65c1574dde7d3023a221b420c01ba'
      };

      var request = http.MultipartRequest(
          'POST',
          Uri.parse(
              'https://developmentalphawizz.com/eco_rider/api/Authentication/ride_history'));

      request.fields.addAll({
        'driver_id': widget.driverId,
      });
      print('Ride history request:_____${request.fields}______');

      request.headers.addAll(headers);

      print('Fetching ride history...');

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print('Ride History Response: $responseBody');

        var jsonData = json.decode(responseBody);

        if (jsonData['status'] == true) {
          setState(() {
            paymentHistoryData = earninghistoryModel.fromJson(jsonData);
          });
          print(
              'Ride history loaded: ${paymentHistoryData?.data?.length ?? 0} rides');
        }
      }
    } catch (e) {
      print('Error fetching ride history: $e');
    }
  }

  Future<void> downloadReport() async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: CircularProgressIndicator(color: Color(0xFFF25019)),
        ),
      );

      var headers = {
        'Cookie': 'ci_session=74c2b9010da65c1574dde7d3023a221b420c01ba'
      };

      var request = http.MultipartRequest(
          'POST',
          Uri.parse(
              'https://developmentalphawizz.com/eco_rider/api/Authentication/download_report'));

      request.fields.addAll({
        'driver_id': widget.driverId,
        'start_date': '2024-01-01',
        'end_date': DateFormat('yyyy-MM-dd').format(DateTime.now())
      });
      print('datewise:_____${request.fields}______');

      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      Navigator.pop(context); // Close loading dialog

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print('Download Report Response: $responseBody');

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Report downloaded successfully'),
          backgroundColor: Colors.green,
        ));
      } else {
        throw Exception('Failed to download report');
      }
    } catch (e) {
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
      print('Error downloading report: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Failed to download report'),
        backgroundColor: Colors.red,
      ));
    }
  }

  void navigateToPaymentHistory() {
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) =>
                PaymentHistoryScreen(driverId: widget.driverId)));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          backgroundColor: MyColorName.primaryLite,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Earnings Summary',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ),
        body: isLoading
            ? Center(child: CircularProgressIndicator(color: Color(0xFFF25019)))
            : errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 60, color: Colors.red),
                        SizedBox(height: 16),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 32),
                          child: Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: fetchEarningsSummary,
                          child: Text('Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFFF25019),
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                horizontal: 32, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    color: Color(0xFFF25019),
                    onRefresh: fetchEarningsSummary,
                    child: SingleChildScrollView(
                      physics: AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(),
                          SizedBox(height: 16),
                          _buildPeriodSelector(),
                          SizedBox(height: 24),
                          _buildSummaryCard(),
                          SizedBox(height: 24),
                          _buildDailyRideDetails(),
                          SizedBox(height: 16),
                          _buildActionButtons(),
                          SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(20),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Track your daily income,',
            style: TextStyle(fontSize: 20, color: Colors.grey[700]),
          ),
          Text(
            'commission & GST deduction transparently.',
            style: TextStyle(fontSize: 20, color: Colors.grey[700]),
          ),
          SizedBox(height: 20),
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.grey[300],
                child: Icon(Icons.person, size: 35, color: Colors.grey[600]),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    earningsData?.data?.driverInfo?.driverName ?? 'Driver',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Manual',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _periodButton('Today', 'today'),
          SizedBox(width: 12),
          _periodButton('This Week', 'week'),
          SizedBox(width: 12),
          _periodButton('This Month', 'month'),
        ],
      ),
    );
  }

  Widget _periodButton(String label, String value) {
    bool isSelected = selectedPeriod == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => selectedPeriod = value);
          fetchEarningsSummary();
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? Color(0xFFF25019) : Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    final summary = earningsData?.data?.summary;

    if (summary == null) {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 20),
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            'No earnings data available',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    final adminCommission = summary.adminCommission?.amount ?? 0;
    final gstAmount = summary.gst?.amount ?? 0;
    final adminRate = summary.adminCommission?.defaultRate ?? 0;
    final gstRate = summary.gst?.defaultRate ?? 0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _summaryRow('Total Rides', '${summary.totalRides ?? 0}', false),
          Divider(height: 24),
          _summaryRow('Total Fare Collected',
              '₹${summary.totalFareCollected ?? 0}', false),
          Divider(height: 24),
          _summaryRow(
              'Admin Commission ($adminRate%)', '₹$adminCommission', false),
          Divider(height: 24),
          _summaryRow(
              'GST ($gstRate% on Commission)',
              '₹${gstAmount is double ? gstAmount.toStringAsFixed(2) : gstAmount}',
              false),
          Divider(height: 24),
          _summaryRow('Net Earnings', '₹${summary.netEarnings ?? 0}', true),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, bool isHighlighted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isHighlighted ? 18 : 16,
              fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              color: Colors.black87,
            ),
          ),
        ),
        SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlighted ? 20 : 16,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            color: isHighlighted ? Color(0xFFF25019) : Colors.black87,
          ),
        ),
      ],
    );
  }

  // Updated _buildDailyRideDetails - now uses paymentHistoryData
  Widget _buildDailyRideDetails() {
    final rides = paymentHistoryData?.data ?? [];

    print('Total rides from API: ${rides.length}');

    // Filter rides based on selected period
    List<EarninghistoryData> filteredRides = _filterRidesByPeriod(rides);

    // If no filtered rides, show all rides (for testing)
    if (filteredRides.isEmpty && rides.isNotEmpty) {
      print('No filtered rides, showing all rides');
      filteredRides = rides;
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Ride Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              if (filteredRides.isNotEmpty)
                Text(
                  '${filteredRides.length} rides',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
          SizedBox(height: 16),
          if (filteredRides.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(Icons.directions_car,
                        size: 50, color: Colors.grey[400]),
                    SizedBox(height: 8),
                    Text(
                      'No rides available',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            )
          else
            ...filteredRides.take(5).map((ride) => _rideDetailRow(ride)),
        ],
      ),
    );
  }

  // Helper method to filter rides by period
  List<EarninghistoryData> _filterRidesByPeriod(
      List<EarninghistoryData> rides) {
    if (rides.isEmpty) {
      print('No rides to filter');
      return [];
    }

    DateTime now = DateTime.now();
    List<EarninghistoryData> filteredList = [];

    for (var ride in rides) {
      if (ride.bookingDate == null || ride.bookingDate!.isEmpty) {
        continue;
      }

      try {
        // Try multiple date formats
        DateTime rideDate;

        if (ride.bookingDate!.contains('-')) {
          // yyyy-MM-dd format
          rideDate = DateFormat('yyyy-MM-dd').parse(ride.bookingDate!);
        } else if (ride.bookingDate!.contains('/')) {
          // dd/MM/yyyy format
          rideDate = DateFormat('dd/MM/yyyy').parse(ride.bookingDate!);
        } else {
          continue;
        }

        print('Parsed ride date: $rideDate for period: $selectedPeriod');

        bool shouldInclude = false;

        if (selectedPeriod == 'today') {
          shouldInclude = rideDate.year == now.year &&
              rideDate.month == now.month &&
              rideDate.day == now.day;
        } else if (selectedPeriod == 'week') {
          DateTime startOfWeek = now.subtract(Duration(days: now.weekday - 1));
          DateTime startDate =
              DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
          DateTime endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);
          shouldInclude =
              rideDate.isAfter(startDate.subtract(Duration(seconds: 1))) &&
                  rideDate.isBefore(endDate.add(Duration(seconds: 1)));
        } else if (selectedPeriod == 'month') {
          shouldInclude =
              rideDate.year == now.year && rideDate.month == now.month;
        }

        if (shouldInclude) {
          filteredList.add(ride);
          print('Added ride: ${ride.bookingDate} - ₹${ride.totalAmount}');
        }
      } catch (e) {
        print('Error parsing date ${ride.bookingDate}: $e');
      }
    }

    print('Total filtered rides: ${filteredList.length}');
    return filteredList;
  }

  // Updated _rideDetailRow - shows only bookingDate and total_amount
  Widget _rideDetailRow(EarninghistoryData ride) {
    String formattedDate = 'N/A';

    if (ride.bookingDate != null && ride.bookingDate!.isNotEmpty) {
      try {
        DateTime parsedDate = DateFormat('yyyy-MM-dd').parse(ride.bookingDate!);
        formattedDate = DateFormat('dd MMM yyyy').format(parsedDate);
      } catch (e) {
        formattedDate = ride.bookingDate!;
        print('Date parsing error: $e');
      }
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            formattedDate,
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          Text(
            '₹${ride.totalAmount ?? '0'}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFFF25019),
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildActionButtons() {
  //   return Padding(
  //     padding: EdgeInsets.symmetric(horizontal: 20),
  //     child: Row(
  //       children: [
  //         Expanded(
  //           child: OutlinedButton.icon(
  //             onPressed: navigateToPaymentHistory,
  //             icon: Icon(Icons.calendar_today,
  //                 size: 18, color: MyColorName.primaryLite),
  //             label: Text(
  //               'Payment History',
  //               style: TextStyle(color: Colors.black, fontSize: 13),
  //             ),
  //             style: OutlinedButton.styleFrom(
  //               padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
  //               side: BorderSide(color: MyColorName.primaryLite),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //             ),
  //           ),
  //         ),
  //         SizedBox(width: 12),
  //         Expanded(
  //           child: OutlinedButton.icon(
  //             onPressed: downloadReport,
  //             icon: Icon(Icons.download,
  //                 size: 18, color: MyColorName.primaryLite),
  //             label: Text(
  //               'Download Report',
  //               style: TextStyle(color: Colors.black, fontSize: 13),
  //             ),
  //             style: OutlinedButton.styleFrom(
  //               padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
  //               side: BorderSide(color: MyColorName.primaryLite),
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
  Widget _buildActionButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48, // ✅ fixed same height
              child: OutlinedButton.icon(
                onPressed: navigateToPaymentHistory,
                icon: Icon(Icons.calendar_today,
                    size: 18, color: MyColorName.primaryLite),
                label: Text(
                  'Payment History',
                  style: TextStyle(color: Colors.black, fontSize: 13),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  side: BorderSide(color: MyColorName.primaryLite),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 48, // ✅ same height
              child: OutlinedButton.icon(
                onPressed: downloadReport,
                icon: Icon(Icons.download,
                    size: 18, color: MyColorName.primaryLite),
                label: Text(
                  'Download Report',
                  style: TextStyle(color: Colors.black, fontSize: 13),
                ),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  side: BorderSide(color: MyColorName.primaryLite),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Payment History Screen
class PaymentHistoryScreen extends StatefulWidget {
  final String driverId;

  const PaymentHistoryScreen({Key? key, required this.driverId})
      : super(key: key);

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  earninghistoryModel? paymentHistoryData;
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    print('Payment History - Driver ID: ${widget.driverId}');
    fetchPaymentHistory();
  }

  Future<void> fetchPaymentHistory() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      var headers = {
        'Cookie': 'ci_session=74c2b9010da65c1574dde7d3023a221b420c01ba'
      };

      var request = http.MultipartRequest(
          'POST',
          Uri.parse(
              'https://developmentalphawizz.com/eco_rider/api/Authentication/ride_history'));

      request.fields.addAll({
        'driver_id': widget.driverId,
      });
      print('paymenthistory:_____${request.fields}______');

      request.headers.addAll(headers);

      print('Fetching payment history...');

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print('Payment History Response: $responseBody');

        var jsonData = json.decode(responseBody);

        if (jsonData['status'] == true) {
          setState(() {
            paymentHistoryData = earninghistoryModel.fromJson(jsonData);
          });
          print(
              'Payment history loaded: ${paymentHistoryData?.data?.length ?? 0} records');
        } else {
          setState(() {
            errorMessage = jsonData['message'] ?? 'No data available';
          });
        }
      } else {
        setState(() {
          errorMessage = 'Server error: ${response.statusCode}';
        });
      }
    } catch (e) {
      print('Error fetching payment history: $e');
      setState(() {
        errorMessage = 'Failed to load payment history';
      });
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final historyList = paymentHistoryData?.data ?? [];

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: MyColorName.primaryLite,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Payment History',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          if (historyList.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${historyList.length} trips',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xFFF25019)))
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: Colors.orange),
                      SizedBox(height: 16),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: fetchPaymentHistory,
                        child: Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFFF25019),
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                )
              : historyList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long,
                              size: 80, color: Colors.grey[400]),
                          SizedBox(height: 16),
                          Text(
                            'No payment history available',
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: Color(0xFFF25019),
                      onRefresh: fetchPaymentHistory,
                      child: ListView.builder(
                        padding: EdgeInsets.all(16),
                        itemCount: historyList.length,
                        itemBuilder: (context, index) {
                          var payment = historyList[index];
                          return _buildPaymentCard(payment);
                        },
                      ),
                    ),
    );
  }

  Widget _buildPaymentCard(EarninghistoryData payment) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          _showPaymentDetails(payment);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trip ID: ${payment.tripId ?? 'N/A'}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${payment.bookingDate ?? 'N/A'} • ${payment.bookingTime ?? 'N/A'}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(0xFFF25019).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '₹${payment.totalAmount ?? 0}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF25019),
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.circle, size: 10, color: Colors.green),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      payment.pickupAddress ?? 'N/A',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: Colors.red),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      payment.dropAddress ?? 'N/A',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (payment.tripType != null || payment.customerName != null) ...[
                SizedBox(height: 10),
                Row(
                  children: [
                    if (payment.tripType != null)
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: MyColorName.primaryLite.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          payment.tripType!,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    if (payment.customerName != null) ...[
                      if (payment.tripType != null) SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          payment.customerName.toString(),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showPaymentDetails(EarninghistoryData payment) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Trip Details',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 20),
                    _detailRow('Trip ID', payment.tripId ?? 'N/A'),
                    _detailRow(
                        'Customer', payment.customerName?.toString() ?? 'N/A'),
                    _detailRow('Date', payment.bookingDate ?? 'N/A'),
                    _detailRow('Time', payment.bookingTime ?? 'N/A'),
                    _detailRow('Trip Type', payment.tripType ?? 'N/A'),
                    _detailRow('Vehicle', payment.vehicle?.toString() ?? 'N/A'),
                    SizedBox(height: 16),
                    Divider(),
                    SizedBox(height: 16),
                    Text(
                      'Route',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Icon(Icons.circle, size: 12, color: Colors.green),
                            Container(
                              width: 2,
                              height: 30,
                              color: Colors.grey[400],
                            ),
                            Icon(Icons.location_on,
                                size: 16, color: Colors.red),
                          ],
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payment.pickupAddress ?? 'N/A',
                                style: TextStyle(fontSize: 14),
                              ),
                              SizedBox(height: 24),
                              Text(
                                payment.dropAddress ?? 'N/A',
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                    Divider(),
                    SizedBox(height: 16),
                    Text(
                      'Fare Breakdown',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    if (payment.breakdown != null) ...[
                      _fareRow('Base Fare', payment.breakdown!.baseFare ?? 0),
                      _fareRow('GST', payment.breakdown!.gst ?? 0),
                      // _fareRow(
                      //     'Platform Fee', payment.breakdown!.platformFee ?? 0),
                      _fareRow(
                          'Night Charge', payment.breakdown!.nightCharge ?? 0),
                      Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '₹${payment.totalAmount ?? 0}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF25019),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 15,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _fareRow(String label, dynamic amount) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 15),
          ),
          Text(
            '₹${amount is double ? amount.toStringAsFixed(2) : amount}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
