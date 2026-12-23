import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pristine_andaman_driver/Auth/Registration/signupaddress.dart';

import '../../Api/CustomSnackbar.dart';
import '../../Api/CustomeButton.dart';
import '../../utils/colors.dart';
import '../../DrawerPages/privacy_policy/privacypolicy.dart';
import '../../DrawerPages/terms&condition/terms_and_conditions.dart';

class SignUpScr extends StatefulWidget {
  final String? mobile;
  const SignUpScr({this.mobile, Key? key});

  @override
  State<SignUpScr> createState() => _SignUpScrState();
}

class _SignUpScrState extends State<SignUpScr> {
  final nameC = TextEditingController();
  final ecperienceC = TextEditingController();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final confirmPasswordC = TextEditingController();
  TextEditingController dobCon = TextEditingController();
  TextEditingController edobCon = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscureText = false;
  bool _obscureText1 = false;
  TextEditingController mobilecontroller = TextEditingController();
  TextEditingController emergencycontactcontroller = TextEditingController();
  TextEditingController emergencycontact2controller = TextEditingController();
  TextEditingController emergencyemailcontroller = TextEditingController();
  TextEditingController emergencyemail2controller = TextEditingController();
  bool isLoading = false;
  String? _selectvehiclecat;
  List selectvehicle_List = ['Male', 'Female', 'Others'];
  File? adharfronImg;
  File? adharbackImg;
  File? userImg;
  File? policeImg;
  File? licenceFrontImg;
  File? licenceBackImg;
  bool uploadadhar = false;
  bool upIsselfie = false;
  bool uppoliceverification = false;
  bool drivingLicence = false;
  var alcchohal;
  bool _termsAccepted = false;

  @override
  void initState() {
    super.initState();
    if (widget.mobile != null && widget.mobile!.isNotEmpty) {
      mobilecontroller.text = widget.mobile!;
    }
  }

  DateTime startDate =
      DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);

  // ── Themed input decoration helper ─────────────────────────────────────────
  InputDecoration _dec(
    String label,
    IconData icon, {
    bool req = true,
    Widget? suffix,
    String? hint,
    String counterText = '',
  }) {
    Widget? labelWidget = hint == null
        ? RichText(
            text: TextSpan(
              text: label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              children: req
                  ? const [
                      TextSpan(text: ' *', style: TextStyle(color: Colors.red))
                    ]
                  : [],
            ),
          )
        : null;
    return InputDecoration(
      prefixIcon: Icon(icon, color: MyColorName.primaryLite, size: 20),
      suffixIcon: suffix,
      label: labelWidget,
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
      filled: true,
      fillColor: Colors.white,
      counterText: counterText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: MyColorName.primaryLite, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  // ── Step progress indicator ─────────────────────────────────────────────────
  Widget _stepIndicator(int currentStep) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) {
          final bool active = i == currentStep;
          final bool done = i < currentStep;
          return Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: active ? 36 : 30,
                width: active ? 36 : 30,
                decoration: BoxDecoration(
                  color: (active || done)
                      ? MyColorName.primaryLite
                      : const Color(0xFFE0E0E0),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.check, color: Colors.white, size: 14)
                      : Text(
                          (i + 1).toString(),
                          style: TextStyle(
                            color:
                                active ? Colors.white : const Color(0xFF9E9E9E),
                            fontWeight: FontWeight.bold,
                            fontSize: active ? 15 : 13,
                          ),
                        ),
                ),
              ),
              if (i < 2)
                Container(
                  width: 40,
                  height: 2,
                  color:
                      done ? MyColorName.primaryLite : const Color(0xFFE0E0E0),
                ),
            ],
          );
        }),
      ),
    );
  }

  // ── Upload button (collapsed state) ────────────────────────────────────────
  Widget _uploadButton(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 52,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Icon(icon, color: MyColorName.primaryLite, size: 20),
            const SizedBox(width: 10),
            RichText(
              text: TextSpan(
                text: label,
                style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                children: const [
                  TextSpan(text: ' *', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
            const Spacer(),
            const Icon(Icons.file_upload_outlined,
                color: MyColorName.primaryLite, size: 20),
          ],
        ),
      ),
    );
  }

  // ── Image preview row ───────────────────────────────────────────────────────
  Widget _imageRow(
      File? img, String assetPath, String btnLabel, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            height: 80,
            width: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: img == null
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(assetPath, fit: BoxFit.contain),
                    )
                  : Image.file(img, fit: BoxFit.cover),
            ),
          ),
          const Spacer(),
          Container(
            width: 170,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: MyColorName.primaryLite,
            ),
            child: Center(
              child: Text(
                btnLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Form(
        key: _formKey,
        child: Stack(
          children: [
            customAuthDegine(context, "assets/sign up.png"),
            Container(
              margin: EdgeInsets.only(
                  top: MediaQuery.of(context).size.height * 0.33),
              height: MediaQuery.of(context).size.height * 0.69,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                color: Color(0xffF6F6F6),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _stepIndicator(0),
                    Row(
                      children: const [
                        Text(
                          'Sign Up',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Name ─────────────────────────────────────────────
                    TextFormField(
                      controller: nameC,
                      decoration: _dec('Name', Icons.person),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return 'Please Enter Name';
                        if (value.trim().length < 3)
                          return 'Name must be at least 3 characters';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim()))
                          return 'Name must contain only letters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Email ─────────────────────────────────────────────
                    TextFormField(
                      controller: emailC,
                      decoration: _dec('Email', Icons.email),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Please Enter Email';
                        if (!value.contains('@')) return 'Email must contain @';
                        if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,}$')
                            .hasMatch(value))
                          return 'Please enter valid email (example@gmail.com)';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Password ──────────────────────────────────────────
                    TextFormField(
                      controller: passwordC,
                      obscureText: _obscureText,
                      decoration: _dec(
                        'Password',
                        Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: MyColorName.primaryLite,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscureText = !_obscureText),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please Enter Password';
                        if (value.length < 6)
                          return 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Confirm Password ──────────────────────────────────
                    TextFormField(
                      controller: confirmPasswordC,
                      obscureText: _obscureText1,
                      decoration: _dec(
                        'Confirm Password',
                        Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _obscureText1
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: MyColorName.primaryLite,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscureText1 = !_obscureText1),
                        ),
                      ),
                      validator: (value) {
                        if (value!.isEmpty)
                          return 'Please Enter Confirm Password';
                        if (value != passwordC.text)
                          return 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Date of Birth ─────────────────────────────────────
                    TextFormField(
                      controller: dobCon,
                      readOnly: true,
                      onTap: () => selectDate(context),
                      decoration: _dec('Date of Birth', Icons.date_range),
                      validator: (value) {
                        if (value!.isEmpty)
                          return 'Please select Date of Birth';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Licence Expiry ────────────────────────────────────
                    TextFormField(
                      controller: edobCon,
                      readOnly: true,
                      onTap: () => selectExpriyDate(context),
                      decoration:
                          _dec('Licence Expiry Date', Icons.calendar_month),
                      validator: (value) {
                        if (value!.isEmpty)
                          return 'Please Select Licence Expiry Date';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Mobile ────────────────────────────────────────────
                    TextFormField(
                      maxLength: 10,
                      controller: mobilecontroller,
                      keyboardType: TextInputType.number,
                      readOnly:
                          widget.mobile != null && widget.mobile!.isNotEmpty,
                      decoration:
                          _dec('Mobile Number', Icons.call, counterText: ''),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please Enter Mobile Number';
                        if (value.length < 10)
                          return 'Please Enter Valid Mobile Number';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Emergency Contact 1 ───────────────────────────────
                    TextFormField(
                      maxLength: 10,
                      controller: emergencycontactcontroller,
                      keyboardType: TextInputType.number,
                      decoration: _dec(
                          'First Emergency Contact Number (Optional)',
                          Icons.mobile_friendly,
                          req: false,
                          counterText: ''),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (value.length < 10)
                            return 'Please Enter Valid First Emergency Contact Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Emergency Contact 2 ───────────────────────────────
                    TextFormField(
                      maxLength: 10,
                      controller: emergencycontact2controller,
                      keyboardType: TextInputType.number,
                      decoration: _dec(
                          'Second Emergency Contact Number (Optional)',
                          Icons.mobile_off_rounded,
                          req: false,
                          counterText: ''),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (value.length < 10)
                            return 'Please Enter Valid Second Emergency Contact Number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Emergency Email 1 ─────────────────────────────────
                    TextFormField(
                      controller: emergencyemailcontroller,
                      keyboardType: TextInputType.text,
                      decoration: _dec('First Emergency Email (Optional)',
                          Icons.email_outlined,
                          req: false, counterText: ''),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (!value.contains('@'))
                            return 'Email must contain @';
                          if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,}$')
                              .hasMatch(value))
                            return 'Please enter valid Emergency email (example@gmail.com)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Emergency Email 2 ─────────────────────────────────
                    TextFormField(
                      controller: emergencyemail2controller,
                      keyboardType: TextInputType.text,
                      decoration: _dec('Second Emergency Email (Optional)',
                          Icons.mark_email_read_outlined,
                          req: false, counterText: ''),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          if (!value.contains('@'))
                            return 'Email must contain @';
                          if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,}$')
                              .hasMatch(value))
                            return 'Please enter valid Second Emergency email (example@gmail.com)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Gender dropdown ───────────────────────────────────
                    Container(
                      height: 52,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFFE0E0E0), width: 1),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          const Icon(Icons.wc,
                              color: MyColorName.primaryLite, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton2(
                                hint: RichText(
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  text: const TextSpan(
                                    text: 'Select Gender',
                                    style: TextStyle(
                                        color: Color(0xFF9E9E9E), fontSize: 13),
                                    children: [
                                      TextSpan(
                                          text: ' *',
                                          style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                                value: _selectvehiclecat,
                                onChanged: (newValue) {
                                  setState(() {
                                    _selectvehiclecat = newValue.toString();
                                  });
                                },
                                items: selectvehicle_List.map((location) {
                                  return DropdownMenuItem(
                                    child: Text(location),
                                    value: location,
                                  );
                                }).toList(),
                                buttonStyleData:
                                    const ButtonStyleData(height: 50),
                                dropdownStyleData: DropdownStyleData(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Experience ────────────────────────────────────────
                    // TextFormField(
                    //   controller: ecperienceC,
                    //   keyboardType: TextInputType.number,
                    //   decoration: _dec('Total Driving Experience',
                    //       Icons.data_exploration_rounded,
                    //       suffix: const Padding(
                    //         padding: EdgeInsets.only(top: 15, right: 12),
                    //         child: Text("Year's",
                    //             style: TextStyle(
                    //                 color: Color(0xFF9E9E9E), fontSize: 12)),
                    //       )),
                    //   validator: (value) {
                    //     if (value!.isEmpty)
                    //       return 'Please Enter Driving Experience';
                    //     return null;
                    //   },
                    // ),
                    TextFormField(
                      controller: ecperienceC,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly, // sirf numbers
                        LengthLimitingTextInputFormatter(2), // max 2 digits
                      ],
                      decoration: _dec(
                        'Total Driving Experience',
                        Icons.data_exploration_rounded,
                        suffix: const Padding(
                          padding: EdgeInsets.only(top: 15, right: 12),
                          child: Text(
                            "Year's",
                            style: TextStyle(
                                color: Color(0xFF9E9E9E), fontSize: 12),
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please Enter Driving Experience';
                        }
                        if (int.tryParse(value)! > 99) {
                          return 'Maximum allowed is 99 years';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Upload Aadhar ─────────────────────────────────────
                    !uploadadhar
                        ? _uploadButton('Upload Aadhar', Icons.card_giftcard,
                            () {
                            setState(() => uploadadhar = true);
                          })
                        : Column(
                            children: [
                              const SizedBox(height: 10),
                              _imageRow(
                                adharfronImg,
                                'assets/images/adhar.png',
                                'Aadhar Front',
                                () => showAlertDialog(context, 'aadharfront'),
                              ),
                              const SizedBox(height: 10),
                              _imageRow(
                                adharbackImg,
                                'assets/images/adhar.png',
                                'Aadhar Back',
                                () => showAlertDialog(context, 'aadharback'),
                              ),
                              const SizedBox(height: 8),
                            ],
                          ),
                    const SizedBox(height: 8),

                    // ── Upload Driving Licence ────────────────────────────
                    !drivingLicence
                        ? _uploadButton(
                            'Upload Driving Licence', Icons.add_card, () {
                            setState(() => drivingLicence = true);
                          })
                        : Column(
                            children: [
                              _imageRow(
                                licenceFrontImg,
                                'assets/images/d.png',
                                'Licence Front',
                                () => showAlertDialog(context, 'licenseFront'),
                              ),
                              const SizedBox(height: 10),
                              // _imageRow(
                              //   licenceBackImg,
                              //   'assets/images/d.png',
                              //   'Licence Back',
                              //   () => showAlertDialog(context, 'licenseBack'),
                              // ),
                            ],
                          ),
                    const SizedBox(height: 8),

                    // ── Upload Profile Image ──────────────────────────────
                    !upIsselfie
                        ? _uploadButton('Upload Profile Image', Icons.person,
                            () {
                            setState(() => upIsselfie = true);
                          })
                        : Column(
                            children: [
                              _imageRow(
                                userImg,
                                'assets/images/p.png',
                                'Profile Image',
                                () => showAlertDialog(context, 'profile'),
                              ),
                            ],
                          ),
                    const SizedBox(height: 8),

                    // ── Upload Police Verification ────────────────────────
                    !uppoliceverification
                        ? _uploadButton(
                            'Upload Police Verification', Icons.verified, () {
                            setState(() => uppoliceverification = true);
                          })
                        : Column(
                            children: [
                              const SizedBox(height: 10),
                              _imageRow(
                                policeImg,
                                'assets/images/adhar.png',
                                'Police Verification',
                                () => showAlertDialog(context, 'Verification'),
                              ),
                              const SizedBox(height: 10),
                            ],
                          ),
                    const SizedBox(height: 8),

                    // ── Alcohol question ──────────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFFE0E0E0), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Driver Consume Alcohol',
                            style: TextStyle(
                                color: Color(0xFF5B5959),
                                fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              InkWell(
                                onTap: () => setState(() => alcchohal = 'Yes'),
                                child: Row(
                                  children: [
                                    Text(
                                      'Yes',
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: alcchohal == 'Yes'
                                              ? MyColorName.primaryLite
                                              : const Color(0xFF5B5959)),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      height: 24,
                                      width: 24,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(3),
                                        border: Border.all(
                                            color: MyColorName.primaryLite,
                                            width: 1.5),
                                      ),
                                      child: Center(
                                        child: alcchohal == 'Yes'
                                            ? const Icon(Icons.check,
                                                color: MyColorName.primaryLite,
                                                size: 16)
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 32),
                              InkWell(
                                onTap: () => setState(() => alcchohal = 'No'),
                                child: Row(
                                  children: [
                                    Text(
                                      'No',
                                      style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: alcchohal == 'No'
                                              ? MyColorName.primaryLite
                                              : const Color(0xFF5B5959)),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      height: 24,
                                      width: 24,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(3),
                                        border: Border.all(
                                            color: MyColorName.primaryLite,
                                            width: 1.5),
                                      ),
                                      child: Center(
                                        child: alcchohal == 'No'
                                            ? const Icon(Icons.check,
                                                color: MyColorName.primaryLite,
                                                size: 16)
                                            : const SizedBox(),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Terms & Conditions checkbox ───────────────────────
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () =>
                              setState(() => _termsAccepted = !_termsAccepted),
                          child: Container(
                            height: 22,
                            width: 22,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                  color: _termsAccepted
                                      ? MyColorName.primaryLite
                                      : const Color(0xFF9E9E9E),
                                  width: 1.5),
                              color: _termsAccepted
                                  ? MyColorName.primaryLite
                                  : Colors.white,
                            ),
                            child: _termsAccepted
                                ? const Icon(Icons.check,
                                    color: Colors.white, size: 14)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Text('I agree to the ',
                                  style: TextStyle(
                                      fontSize: 13, color: Color(0xFF5B5959))),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const TermsAndConditions())),
                                child: const Text('Terms & Conditions',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: MyColorName.primaryLite,
                                        fontWeight: FontWeight.w600)),
                              ),
                              const Text(' and ',
                                  style: TextStyle(
                                      fontSize: 13, color: Color(0xFF5B5959))),
                              GestureDetector(
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const PrivacyPolicy())),
                                child: const Text('Privacy Policy',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: MyColorName.primaryLite,
                                        fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Next button ───────────────────────────────────────
                    InkWell(
                      onTap: () {
                        if (!_termsAccepted) {
                          customSnackbar(context,
                              'Please accept Terms & Conditions and Privacy Policy');
                          return;
                        }
                        if (_formKey.currentState!.validate()) {
                          if (_selectvehiclecat == null) {
                            customSnackbar(context, "Please Select Gender");
                          } else if (ecperienceC.text.isEmpty) {
                            customSnackbar(context, "Please Enter Experience");
                          } else if (adharfronImg == null) {
                            customSnackbar(
                                context, "Please Upload Aadhar Front Image");
                          } else if (adharbackImg == null) {
                            customSnackbar(
                                context, "Please Upload Aadhar Back Image");
                          } else if (licenceFrontImg == null) {
                            customSnackbar(
                                context, "Please Upload License Front Image");
                            // } else if (licenceBackImg == null) {
                            //   customSnackbar(
                            //       context, "Please Upload License Back Image");
                          } else if (userImg == null) {
                            customSnackbar(
                                context, "Please Upload Profile Photo");
                          } else if (policeImg == null) {
                            customSnackbar(
                                context, "Please Upload Police Image");
                          } else if (alcchohal == null) {
                            customSnackbar(
                                context, "Please Select Console Alcohol");
                          } else {
                            setState(() {
                              isLoading = true;
                            });
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddressSignUpScreen(
                                    name: nameC.text,
                                    email: emailC.text,
                                    mobile: mobilecontroller.text.toString(),
                                    contact: emergencycontactcontroller.text
                                        .toString(),
                                    emergencycontact:
                                        emergencycontact2controller.text
                                            .toString(),
                                    emergencyemail: emergencyemailcontroller
                                        .text
                                        .toString(),
                                    emergencyemailmain:
                                        emergencyemail2controller.text
                                            .toString(),
                                    gender: _selectvehiclecat.toString(),
                                    experience: ecperienceC.text,
                                    adharf: adharfronImg!.path,
                                    adharb: adharbackImg!.path,
                                    licenseFrontImage: licenceFrontImg!.path,
                                    profileimage: userImg!.path,
                                    policeimage: policeImg!.path,
                                    password: passwordC.text.toString(),
                                    alcohal: alcchohal.toString(),
                                    // licenseBackImage: licenceBackImg!.path,
                                    dob: dobCon.text,
                                    edob: edobCon.text,
                                  ),
                                ));
                            setState(() {
                              isLoading = false;
                            });
                          }
                        }
                      },
                      child: !isLoading
                          ? Container(
                              height: 52,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: MyColorName.primaryLite),
                              child: const Center(
                                child: Text(
                                  'Next',
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 18),
                                ),
                              ),
                            )
                          : LoadingWidget(context),
                    ),
                    const SizedBox(height: 20),

                    // ── Login link ────────────────────────────────────────
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            "Already have an account?",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            " Log In",
                            style: TextStyle(
                                color: MyColorName.primaryLite,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> pickImage(ImageSource source, String type) async {
    // Camera needs explicit permission; gallery uses system picker (no permission needed on Android 13+)
    if (source == ImageSource.camera) {
      if (await Permission.camera.isPermanentlyDenied) {
        await openAppSettings();
        return;
      }
      final PermissionStatus status = await Permission.camera.request();
      if (status != PermissionStatus.granted) {
        if (await Permission.camera.isPermanentlyDenied) {
          await openAppSettings();
        }
        return;
      }
    }

    final pickedFile = await ImagePicker().pickImage(
      source: source,
      maxHeight: 400,
      maxWidth: 400,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        if (type == 'aadharfront') {
          adharfronImg = File(pickedFile.path);
        } else if (type == 'aadharback') {
          adharbackImg = File(pickedFile.path);
        } else if (type == 'profile') {
          userImg = File(pickedFile.path);
        } else if (type == 'Verification') {
          policeImg = File(pickedFile.path);
        } else if (type == 'licenseFront') {
          licenceFrontImg = File(pickedFile.path);
        } else if (type == 'licenseBack') {
          licenceBackImg = File(pickedFile.path);
        }
      });
    }
  }

  showAlertDialog(BuildContext context, String type) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      backgroundColor: Colors.white,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Image Source',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      pickImage(ImageSource.gallery, type);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: MyColorName.primaryLite.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: MyColorName.primaryLite.withOpacity(0.3),
                            width: 1),
                      ),
                      child: Column(
                        children: const [
                          Icon(Icons.photo_library_outlined,
                              color: MyColorName.primaryLite, size: 28),
                          SizedBox(height: 6),
                          Text('Gallery',
                              style: TextStyle(
                                  color: MyColorName.primaryLite,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      pickImage(ImageSource.camera, type);
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: MyColorName.primaryLite.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: MyColorName.primaryLite.withOpacity(0.3),
                            width: 1),
                      ),
                      child: Column(
                        children: const [
                          Icon(Icons.camera_alt_outlined,
                              color: MyColorName.primaryLite, size: 28),
                          SizedBox(height: 6),
                          Text('Camera',
                              style: TextStyle(
                                  color: MyColorName.primaryLite,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: MyColorName.primaryLite,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: MyColorName.primaryLite,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
        dobCon.text = DateFormat("dd-MM-yyyy").format(startDate);
      });
    }
  }

  Future<void> selectExpriyDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime(2050),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: MyColorName.primaryLite,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: MyColorName.primaryLite,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        startDate = picked;
        edobCon.text = DateFormat("dd-MM-yyyy").format(startDate);
      });
    }
  }
}
