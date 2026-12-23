import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pristine_andaman_driver/Theme/style.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/widget.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class WalletPage extends StatefulWidget {
  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  ApiBaseHelper apiBase = ApiBaseHelper();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _accountNumberController = TextEditingController();
  final TextEditingController _bankCodeController = TextEditingController();
  final TextEditingController _withdrawAmountController = TextEditingController();
  Razorpay? _razorpay;

  int _walletAction = 0;
  double totalBal = 0;
  double minimumBal = 0;
  bool saveStatus = true;
  bool loading = false;
  bool withdrawLoading = false;
  bool historyLoading = false;

  List<Map<String, dynamic>> historyList = [];
  List<WithdrawModel> withdrawList = [];

  static const _chars =
      'AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz1234567890';
  final Random _rnd = Random();

  String _getRandomString(int length) => String.fromCharCodes(Iterable.generate(
      length, (_) => _chars.codeUnitAt(_rnd.nextInt(_chars.length))));

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _initRazorpay();
    _bankNameController.text = bankName;
    _accountNumberController.text = accountNumber;
    _bankCodeController.text = code;
    getSetting();
    getWallet();
    getWithdraw();
    fetchHistory();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _razorpay?.clear();
    _amountController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _bankCodeController.dispose();
    _withdrawAmountController.dispose();
    super.dispose();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  Future<void> getSetting() async {
    try {
      setState(() => saveStatus = false);
      Map params = {"user_id": curUserId.toString()};
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Authentication/minimum_balance"), params);
      setState(() => saveStatus = true);
      if (response['status']) {
        var data = response["data"][0];
        minimumBal = double.parse(data['wallet_amount'].toString());
      } else {
        setSnackbar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() => saveStatus = true);
    }
  }

  Future<void> getWallet() async {
    try {
      setState(() => saveStatus = false);
      Map params = {"user_id": curUserId.toString()};
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Authentication/get_wallet"), params);
      setState(() => saveStatus = true);
      if (response['status']) {
        totalBal = double.parse(response['wallet'].toString());
        setState(() {});
      } else {
        setSnackbar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() => saveStatus = true);
    }
  }

  Future<void> getWithdraw() async {
    try {
      setState(() => saveStatus = false);
      Map params = {"driver_id": curUserId.toString()};
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Authentication/get_widrwwal"), params);
      setState(() {
        saveStatus = true;
        withdrawList.clear();
      });
      if (response['status']) {
        var data = response["data"];
        for (var v in data) {
          withdrawList.add(WithdrawModel(
              v['id'], v['amount'], v['status'], v['added_date']));
        }
        totalBal = double.parse(response['wallet'].toString());
        setState(() {});
      } else {
        setSnackbar(response['message'], context);
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() => saveStatus = true);
    }
  }

  Future<void> fetchHistory() async {
    if (curUserId == null) return;
    setState(() => historyLoading = true);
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
                historyList = list;
                if (latestBalance != null) {
                  totalBal = latestBalance!;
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
    setState(() => historyLoading = false);
  }

  Future<void> _refreshAll() async {
    await Future.wait([getWallet(), getWithdraw(), fetchHistory()]);
  }

  Future<void> submitWithdraw() async {
    if (_bankNameController.text.trim().isEmpty) {
      _showSnack("Please Enter Bank Name");
      return;
    }
    if (_accountNumberController.text.trim().isEmpty ||
        _accountNumberController.text.trim().length < 10) {
      _showSnack("Please Enter Account Number");
      return;
    }
    if (_withdrawAmountController.text.trim().isEmpty) {
      _showSnack("Please Enter Amount");
      return;
    }

    final double? withdrawAmount =
        double.tryParse(_withdrawAmountController.text.trim());
    if (withdrawAmount == null || withdrawAmount <= 0) {
      _showSnack("Please enter a valid amount");
      return;
    }

    final double maxWithdraw = totalBal - minimumBal;
    if (withdrawAmount > maxWithdraw) {
      _showSnack(
          "You can withdraw only \u{20B9}${maxWithdraw.toStringAsFixed(0)}");
      return;
    }

    try {
      setState(() => withdrawLoading = true);
      Map params = {
        "driver_id": curUserId.toString(),
        "amount": _withdrawAmountController.text.trim(),
      };
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Authentication/send_windraw_request"), params);
      setState(() => withdrawLoading = false);
      if (response['status']) {
        _showSnack(response['message'] ?? 'Withdrawal request submitted');
        _withdrawAmountController.clear();
        _refreshAll();
      } else {
        _showSnack(response['message'] ?? 'Withdrawal failed');
      }
    } on TimeoutException catch (_) {
      setState(() => withdrawLoading = false);
      _showSnack("Something Went Wrong");
    }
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

    setState(() => loading = true);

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
        setState(() => loading = false);
        _showSnack("Failed to create payment order. Please try again.");
      }
    } on TimeoutException {
      setState(() => loading = false);
      _showSnack("Request timed out. Please try again.");
    } catch (e) {
      setState(() => loading = false);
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
      setState(() => loading = false);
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
    setState(() => loading = false);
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

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 30));
      final responseBody = await streamedResponse.stream.bytesToString();

      setState(() => loading = false);

      if (streamedResponse.statusCode == 200) {
        final decoded = jsonDecode(responseBody);
        if (paymentStatus == 'success') {
          _showSnack(decoded['message'] ?? 'Amount added successfully!');
          _amountController.clear();
          _refreshAll();
        }
      } else {
        if (paymentStatus == 'success') {
          _showSnack(
              "Payment done but failed to update wallet. Contact support.");
          _refreshAll();
        }
      }
    } on TimeoutException {
      setState(() => loading = false);
      if (paymentStatus == 'success') {
        _showSnack("Payment done. Please refresh to see updated balance.");
        _refreshAll();
      }
    } catch (e) {
      setState(() => loading = false);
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

  Future<bool> onWill() {
    Navigator.pop(context, true);
    return Future.value(false);
  }

  bool _hasValidAmount(String? amount) {
    if (amount == null) return false;
    final value = amount.trim().toLowerCase();
    return value.isNotEmpty && value != 'null';
  }

  String _withdrawAmountText(WithdrawModel item) {
    if (!_hasValidAmount(item.amount)) return '\u{20B9}0';
    return '-\u{20B9}${item.amount}';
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
    final mode = (item['payment_mode'] ?? '').toString().toLowerCase();
    if (mode == 'razorpay') return true;
    return false;
  }

  Widget _buildBalanceCard(ThemeData theme) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.85),
            MyColorName.primaryDark,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated(context, "AVAILABLE_AMOUNT") ??
                      "Available Balance",
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '\u{20B9}${totalBal.toStringAsFixed(2)}',
                    style: theme.textTheme.headlineMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required Widget child,
    EdgeInsetsGeometry margin = const EdgeInsets.symmetric(horizontal: 16),
  }) {
    return Container(
      width: double.infinity,
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Colors.grey.shade300),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scrollableTabContent({
    required Future<void> Function() onRefresh,
    required Widget child,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          onRefresh: onRefresh,
          color: AppTheme.primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: child,
            ),
          ),
        );
      },
    );
  }

  InputDecoration _fieldDecoration(String label, {IconData? prefixIcon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600),
      floatingLabelStyle: TextStyle(
        color: AppTheme.primaryColor,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: Colors.grey.shade50,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, color: AppTheme.primaryColor)
          : null,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppTheme.primaryColor, width: 1.5),
      ),
    );
  }

  Widget _buildWalletActionToggle(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildWalletToggleButton(
              theme: theme,
              index: 0,
              icon: Icons.add_card_rounded,
              label: getTranslated(context, "Addmoney") ?? "Add Money",
            ),
          ),
          Expanded(
            child: _buildWalletToggleButton(
              theme: theme,
              index: 1,
              icon: Icons.account_balance_outlined,
              label: getTranslated(context, "Withdrawmoney") ?? "Withdraw",
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletToggleButton({
    required ThemeData theme,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool selected = _walletAction == index;
    return GestureDetector(
      onTap: () => setState(() => _walletAction = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? AppTheme.primaryColor : Colors.grey.shade600,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppTheme.primaryColor : Colors.grey.shade600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddMoneyFields(ThemeData theme) {
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTranslated(context, "Addmoney") ?? "Add Money to Wallet",
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            cursorColor: AppTheme.primaryColor,
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _fieldDecoration(
              getTranslated(context, "Enteramonut") ?? "Enter Amount",
              prefixIcon: Icons.currency_rupee,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: loading ? null : _createRazorpayOrder,
              icon: loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.payment_rounded, color: Colors.white),
              label: Text(
                getTranslated(context, "Addmoney") ?? "Add Money",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                disabledBackgroundColor:
                    AppTheme.primaryColor.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawFields(ThemeData theme) {
    final double maxWithdraw =
        (totalBal - minimumBal).clamp(0, double.infinity);
    return _buildSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTranslated(context, "Withdrawmoney") ?? "Withdraw Money",
            style: theme.textTheme.titleMedium!.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Available to withdraw: \u{20B9}${maxWithdraw.toStringAsFixed(0)}",
            style: theme.textTheme.bodySmall!.copyWith(
              color: Colors.grey.shade600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bankNameController,
            cursorColor: AppTheme.primaryColor,
            style: const TextStyle(fontSize: 15),
            decoration: _fieldDecoration(
              getTranslated(context, "BANK_NAME") ?? "Bank Name",
              prefixIcon: Icons.account_balance,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _accountNumberController,
            cursorColor: AppTheme.primaryColor,
            style: const TextStyle(fontSize: 15),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _fieldDecoration(
              getTranslated(context, "ACC_NUM") ?? "Account Number",
              prefixIcon: Icons.numbers_rounded,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bankCodeController,
            cursorColor: AppTheme.primaryColor,
            style: const TextStyle(fontSize: 15),
            textCapitalization: TextCapitalization.characters,
            decoration: _fieldDecoration(
              getTranslated(context, "BANK_CODE") ?? "IFSC Code",
              prefixIcon: Icons.code_rounded,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _withdrawAmountController,
            cursorColor: AppTheme.primaryColor,
            style: const TextStyle(fontSize: 15),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _fieldDecoration(
              getTranslated(context, "ENTER_AMOUNT_TO_TRANSFER") ??
                  "Enter Withdraw Amount",
              prefixIcon: Icons.currency_rupee,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: withdrawLoading ? null : submitWithdraw,
              icon: withdrawLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white),
              label: Text(
                getTranslated(context, "SUBMIT") ?? "Submit",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColorName.primaryDark,
                disabledBackgroundColor:
                    MyColorName.primaryDark.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletTab(ThemeData theme) {
    return _scrollableTabContent(
      onRefresh: _refreshAll,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildWalletActionToggle(theme),
          _walletAction == 0
              ? _buildAddMoneyFields(theme)
              : _buildWithdrawFields(theme),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTxnCard({
    required ThemeData theme,
    required bool credit,
    required String title,
    required String? dateText,
    required String amountText,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (dateText != null && dateText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    dateText,
                    style: theme.textTheme.bodySmall!.copyWith(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: TextStyle(
              color: iconColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab(ThemeData theme) {
    if (historyLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (historyList.isEmpty) {
      return _scrollableTabContent(
        onRefresh: fetchHistory,
        child: _buildEmptyState(
          icon: Icons.receipt_long_outlined,
          message: getTranslated(context, "Notransaction") ??
              "No transactions found",
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: fetchHistory,
      color: AppTheme.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: historyList.length,
        itemBuilder: (context, index) {
          final item = historyList[index];
          final bool credit = _isCredit(item);
          final String amountDisplay = (item['txn_amount'] != null &&
                  item['txn_amount'].toString().trim().isNotEmpty)
              ? item['txn_amount'].toString()
              : (item['balance'] != null
                  ? item['balance'].toString()
                  : '0');
          final String noteVal =
              (item['Note'] ?? item['note'] ?? '').toString().trim();
          final String title = noteVal.isNotEmpty
              ? noteVal
              : (item['description'] ?? '').toString().trim().isNotEmpty
                  ? item['description'].toString().trim()
                  : 'Txn ID: ${item['txn_id'] ?? item['wallet_id'] ?? '-'}';
          final dynamic dateVal =
              item['txn_date'] ?? item['date_modified'] ?? item['date_added'];
          return _buildTxnCard(
            theme: theme,
            credit: credit,
            title: title,
            dateText: dateVal != null ? _formatDate(dateVal) : null,
            amountText: '${credit ? '+' : '-'}\u{20B9}$amountDisplay',
            icon: credit
                ? Icons.arrow_downward_rounded
                : Icons.arrow_upward_rounded,
            iconColor: credit ? Colors.green.shade700 : Colors.red.shade700,
            iconBg: credit ? Colors.green.shade50 : Colors.red.shade50,
          );
        },
      ),
    );
  }

  Color _withdrawStatusColor(String status) {
    if (status == "1") return Colors.green.shade700;
    if (status == "0") return Colors.orange.shade700;
    return Colors.red.shade700;
  }

  String _withdrawStatusLabel(String status) {
    if (status == "1") return "Confirmed";
    if (status == "0") return "Pending";
    return "Cancelled";
  }

  IconData _withdrawStatusIcon(String status) {
    if (status == "1") return Icons.check_circle_outline;
    if (status == "0") return Icons.hourglass_top_rounded;
    return Icons.cancel_outlined;
  }

  Widget _buildWithdrawalTab(ThemeData theme) {
    if (!saveStatus) {
      return const Center(child: CircularProgressIndicator());
    }
    if (withdrawList.isEmpty) {
      return _scrollableTabContent(
        onRefresh: getWithdraw,
        child: _buildEmptyState(
          icon: Icons.account_balance_outlined,
          message: "No withdrawal requests yet",
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: getWithdraw,
      color: AppTheme.primaryColor,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        itemCount: withdrawList.length,
        itemBuilder: (context, index) {
          final item = withdrawList[index];
          final statusColor = _withdrawStatusColor(item.status);
          final amountText = _withdrawAmountText(item);
          final amountColor = item.status == "1"
              ? Colors.red.shade700
              : item.status == "0"
                  ? Colors.orange.shade700
                  : Colors.grey.shade600;
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _withdrawStatusIcon(item.status),
                    color: statusColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _withdrawStatusLabel(item.status),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        getDate(item.added_date),
                        style: theme.textTheme.bodySmall!.copyWith(
                          color: Colors.grey.shade600,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      amountText,
                      style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    if (item.status == "0") ...[
                      const SizedBox(height: 2),
                      Text(
                        "Pending",
                        style: TextStyle(
                          color: Colors.orange.shade600,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTab(IconData icon, String label) {
    return Tab(
      height: 56,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return WillPopScope(
      onWillPop: onWill,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F6F8),
        appBar: AppBar(
          centerTitle: true,
          elevation: 0,
          title: Text(
            getTranslated(context, "WALLET") ?? "Wallet",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
          backgroundColor: AppTheme.primaryColor,
          leading: IconButton(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        body: saveStatus
            ? Column(
                children: [
                  _buildBalanceCard(theme),
                  Material(
                    color: Colors.white,
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.center,
                      indicatorColor: AppTheme.primaryColor,
                      indicatorWeight: 3,
                      labelColor: AppTheme.primaryColor,
                      unselectedLabelColor: Colors.grey.shade500,
                      dividerColor: Colors.grey.shade200,
                      labelPadding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      tabs: [
                        _buildTab(Icons.account_balance_wallet_outlined,
                            getTranslated(context, "WALLET") ?? "Wallet"),
                        _buildTab(Icons.history_rounded,
                            getTranslated(context, "RECENT_TRANS") ?? "History"),
                        _buildTab(Icons.account_balance_outlined,
                            getTranslated(context, "Withdrawhistory") ??
                                "Withdraw"),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildWalletTab(theme),
                        _buildTransactionsTab(theme),
                        _buildWithdrawalTab(theme),
                      ],
                    ),
                  ),
                ],
              )
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class WithdrawModel {
  String id, amount, status, added_date;
  WithdrawModel(this.id, this.amount, this.status, this.added_date);
}
