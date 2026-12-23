import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pristine_andaman_driver/Theme/style.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class AddMoneyPage extends StatefulWidget {
  const AddMoneyPage({Key? key}) : super(key: key);

  @override
  State<AddMoneyPage> createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final TextEditingController _amountController = TextEditingController();
  bool _loading = false;
  bool _historyLoading = false;
  double _walletBalance = 0;
  List<Map<String, dynamic>> _historyList = [];
  Razorpay? _razorpay;

  static const _chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  final Random _rnd = Random();

  String _getRandomString(int length) => String.fromCharCodes(Iterable.generate(
      length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

  @override
  void initState() {
    super.initState();
    _initRazorpay();
    _fetchHistory();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay?.clear();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _fetchHistory() async {
    if (curUserId == null) return;
    setState(() => _historyLoading = true);
    try {
      final response = await http
          .get(
            Uri.parse(
                'https://developmentalphawizz.com/eco_rider/api/driver/WalletV2/history?driver_id=$curUserId'),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          final bool status = decoded['status'] == true ||
              decoded['status'] == 1 ||
              decoded['status'].toString() == '1' ||
              decoded['status'].toString().toLowerCase() == 'true';

          if (status) {
            final dataList = decoded['data'];
            if (dataList is List) {
              final list = List<Map<String, dynamic>>.from(
                  dataList.map((e) => Map<String, dynamic>.from(e)));
              // Find current balance from most recent transaction that has a balance
              String? latestDate;
              double? latestBalance;
              for (final item in list) {
                final bal = item['balance'];
                if (bal == null) continue;
                final parsed = double.tryParse(bal.toString());
                if (parsed == null) continue;
                final dateStr =
                    (item['txn_date'] ?? item['date_modified'])?.toString();
                if (dateStr == null) continue;
                if (latestDate == null || dateStr.compareTo(latestDate) > 0) {
                  latestDate = dateStr;
                  latestBalance = parsed;
                }
              }
              setState(() {
                _historyList = list;
                if (latestBalance != null) {
                  _walletBalance = latestBalance!;
                }
              });
            }
          }
        }
      }
    } on TimeoutException {
      _showSnack("Request timed out. Please try again.");
    } catch (e) {
      debugPrint('Error fetching wallet history: $e');
    }
    setState(() => _historyLoading = false);
  }

  Future<void> _createRazorpayOrder() async {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty) {
      _showSnack("Please enter an amount");
      return;
    }
    final double? amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      _showSnack("Please enter a valid amount");
      return;
    }

    setState(() => _loading = true);

    try {
      final String basicAuth =
          'Basic ' + base64Encode(utf8.encode('$razorPayKey:$razorPaySecret'));
      final int amountInPaise = (amount * 100).toInt();

      final res = await http
          .post(
            Uri.parse('https://api.razorpay.com/v1/orders'),
            headers: {
              'authorization': basicAuth,
              'content-type': 'application/json',
            },
            body: jsonEncode({
              "amount": amountInPaise.toString(),
              "currency": "INR",
              "receipt": "receipt_${_getRandomString(5)}",
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (res.statusCode == 200) {
        final orderData = jsonDecode(res.body);
        _openCheckout(amountInPaise.toString(), orderData['id'] ?? '');
      } else {
        setState(() => _loading = false);
        _showSnack("Failed to create payment order. Please try again.");
      }
    } on TimeoutException {
      setState(() => _loading = false);
      _showSnack("Request timed out. Please try again.");
    } catch (e) {
      setState(() => _loading = false);
      _showSnack("Something went wrong. Please try again.");
    }
  }

  void _openCheckout(String amountInPaise, String orderId) {
    final options = {
      'key': razorPayKey,
      'amount': amountInPaise,
      'name': 'EcoRider Driver',
      'order_id': orderId,
      'description': 'Add Money to Wallet',
      'external': {
        'wallets': ['paytm'],
      },
      'prefill': {
        'name': name,
        'contact': mobile,
        'email': email,
      },
      'notify': {'sms': true, 'email': true},
      'reminder_enable': true,
    };
    try {
      _razorpay!.open(options);
    } catch (e) {
      setState(() => _loading = false);
      debugPrint('Razorpay open error: $e');
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _capturePayment(
      paymentId: response.paymentId ?? '',
      paymentStatus: 'success',
      errorMessage: '',
      errorCode: '',
    );
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _capturePayment(
      paymentId: '',
      paymentStatus: 'failed',
      errorMessage: response.message ?? '',
      errorCode: response.code?.toString() ?? '',
    );
    _showSnack("Payment cancelled or failed.");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    setState(() => _loading = false);
  }

  Future<void> _capturePayment({
    required String paymentId,
    required String paymentStatus,
    required String errorMessage,
    required String errorCode,
  }) async {
    final String amountStr = _amountController.text.contains('.')
        ? _amountController.text.split('.')[0]
        : _amountController.text;

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://developmentalphawizz.com/eco_rider/api/driver/WalletV2/capture_payment'),
      );
      request.fields.addAll({
        'driver_id': curUserId ?? '',
        'amount': amountStr,
        'payment_status': paymentStatus,
        'payment_id': paymentId,
        'error_message': errorMessage,
        'error_code': errorCode,
      });
      print('adddmoney:_____${request.fields}______');

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final responseBody = await streamedResponse.stream.bytesToString();

      setState(() => _loading = false);

      if (streamedResponse.statusCode == 200) {
        final decoded = jsonDecode(responseBody);
        if (paymentStatus == 'success') {
          _showSnack(decoded['message'] ?? 'Amount added successfully!');
          _amountController.clear();
          _fetchHistory();
        }
      } else {
        if (paymentStatus == 'success') {
          _showSnack(
              "Payment done but failed to update wallet. Contact support.");
          _fetchHistory();
        }
      }
    } on TimeoutException {
      setState(() => _loading = false);
      if (paymentStatus == 'success') {
        _showSnack("Payment done. Please refresh to see updated balance.");
        _fetchHistory();
      }
    } catch (e) {
      setState(() => _loading = false);
      debugPrint('Error capturing payment: $e');
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  String _formatDate(dynamic dateVal) {
    if (dateVal == null) return '';
    try {
      final dt = DateTime.parse(dateVal.toString());
      return DateFormat('dd MMM yyyy, hh:mm a').format(dt);
    } catch (_) {
      return dateVal.toString();
    }
  }

  bool _isCredit(Map<String, dynamic> item) {
    final crDr = (item['cr_dr'] ?? '').toString().toLowerCase().trim();
    if (crDr == 'cr' || crDr == 'credit') return true;
    if (crDr == '-1' || crDr == 'dr' || crDr == 'debit') return false;
    final sign = (item['sign'] ?? '').toString().trim();
    if (sign == '+') return true;
    if (sign == '-') return false;
    // fallback: Razorpay topup entries have payment_mode = razorpay
    final mode = (item['payment_mode'] ?? '').toString().toLowerCase();
    if (mode == 'razorpay') return true;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Add Money",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _fetchHistory,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Wallet Balance Card ──────────────────────────────────
              // Container(
              //   width: double.infinity,
              //   margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              //   padding:
              //       const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              //   decoration: BoxDecoration(
              //     color: AppTheme.primaryColor,
              //     borderRadius: BorderRadius.circular(14),
              //     boxShadow: [
              //       BoxShadow(
              //         color: AppTheme.primaryColor.withOpacity(0.3),
              //         blurRadius: 12,
              //         offset: const Offset(0, 4),
              //       )
              //     ],
              //   ),
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text(
              //         "Wallet Balance",
              //         style: theme.textTheme.bodyMedium!
              //             .copyWith(color: Colors.white70),
              //       ),
              //       const SizedBox(height: 6),
              //       Text(
              //         '\u{20B9}${_walletBalance.toStringAsFixed(2)}',
              //         style: theme.textTheme.headlineMedium!.copyWith(
              //           color: Colors.white,
              //           fontWeight: FontWeight.bold,
              //         ),
              //       ),
              //     ],
              //   ),
              // ),

              const SizedBox(height: 16),

              // ── Add Money Card ───────────────────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Add Money to Wallet",
                      style: theme.textTheme.titleMedium!
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _amountController,
                      cursorColor: AppTheme.primaryColor,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        labelText: "Enter Amount",
                        labelStyle: TextStyle(color: Colors.grey.shade600),
                        floatingLabelStyle: TextStyle(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                        prefixIcon: Icon(
                          Icons.currency_rupee,
                          color: AppTheme.primaryColor,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(
                            color: AppTheme.primaryColor,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _createRazorpayOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          disabledBackgroundColor:
                              AppTheme.primaryColor.withOpacity(0.6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                "Add Money",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ── Transaction History ──────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "Transaction History",
                  style: theme.textTheme.titleMedium!
                      .copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 10),
              _historyLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : _historyList.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              "No transactions found",
                              style: theme.textTheme.bodyMedium!
                                  .copyWith(color: Colors.grey),
                            ),
                          ),
                        )
                      : ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: _historyList.length,
                          itemBuilder: (context, index) {
                            final item = _historyList[index];
                            final bool credit = _isCredit(item);
                            final String amountDisplay =
                                (item['txn_amount'] != null &&
                                        item['txn_amount']
                                            .toString()
                                            .trim()
                                            .isNotEmpty)
                                    ? item['txn_amount'].toString()
                                    : (item['balance'] != null
                                        ? item['balance'].toString()
                                        : '0');
                            final String noteVal =
                                (item['Note'] ?? item['note'] ?? '')
                                    .toString()
                                    .trim();
                            final String title = noteVal.isNotEmpty
                                ? noteVal
                                : (item['description'] ?? '')
                                        .toString()
                                        .trim()
                                        .isNotEmpty
                                    ? item['description'].toString().trim()
                                    : 'Txn ID: ${item['txn_id'] ?? item['wallet_id'] ?? '-'}';
                            final dynamic dateVal = item['txn_date'] ??
                                item['date_modified'] ??
                                item['date_added'];
                            return Container(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.04),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ],
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 4),
                                leading: CircleAvatar(
                                  backgroundColor: credit
                                      ? Colors.green.shade50
                                      : Colors.red.shade50,
                                  child: Icon(
                                    credit
                                        ? Icons.arrow_downward_rounded
                                        : Icons.arrow_upward_rounded,
                                    color: credit ? Colors.green : Colors.red,
                                    size: 20,
                                  ),
                                ),
                                title: Text(
                                  title,
                                  style: theme.textTheme.bodyMedium!.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: dateVal != null
                                    ? Text(
                                        _formatDate(dateVal),
                                        style: theme.textTheme.bodySmall!
                                            .copyWith(color: Colors.grey),
                                      )
                                    : null,
                                trailing: Text(
                                  '${credit ? '+' : '-'}\u{20B9}$amountDisplay',
                                  style: TextStyle(
                                    color: credit ? Colors.green : Colors.red,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
