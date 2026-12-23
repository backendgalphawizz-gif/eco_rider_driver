import 'package:flutter/material.dart';

import '../../Api/CustomeButton.dart';
import '../../utils/colors.dart';
import 'bankdetails.dart';

class AddressSignUpScreen extends StatefulWidget {
  String? name;
  String? email;
  String? mobile;
  String? contact;
  String? emergencycontact;
  String? emergencyemail;
  String? emergencyemailmain;
  String? gender;
  String? experience;
  String? adharf;
  String? adharb;
  String? profileimage;
  String? policeimage;
  String? licenseFrontImage;
  String? licenseBackImage;
  String? dob;
  String? edob;
  String? password;
  String? alcohal;

  AddressSignUpScreen(
      {Key,
      key,
      this.name,
      this.email,
      this.mobile,
      this.contact,
      this.emergencycontact,
      this.emergencyemail,
      this.emergencyemailmain,
      this.gender,
      this.experience,
      this.adharf,
      this.adharb,
      this.licenseFrontImage,
      this.licenseBackImage,
      this.dob,
      this.edob,
      this.profileimage,
      this.policeimage,
      this.alcohal,
      this.password});

  @override
  State<AddressSignUpScreen> createState() => _AddressSignUpScreenState();
}

class _AddressSignUpScreenState extends State<AddressSignUpScreen> {
  bool isLoading = false;
  final _formKey = GlobalKey<FormState>();
  TextEditingController statecontroller = TextEditingController();
  TextEditingController pincodecontroller = TextEditingController();
  TextEditingController citicontroller = TextEditingController();
  TextEditingController addresscontroller = TextEditingController();
  TextEditingController regioncontroller = TextEditingController();
  var lat;
  var lang;

  // ── Themed input decoration helper ─────────────────────────────────────────
  InputDecoration _dec(String label, IconData icon, {bool req = true}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: MyColorName.primaryLite, size: 20),
      label: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
          children: req
              ? const [
                  TextSpan(text: ' *', style: TextStyle(color: Colors.red))
                ]
              : [],
        ),
      ),
      filled: true,
      fillColor: Colors.white,
      counterText: '',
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
                    _stepIndicator(1),
                    Row(
                      children: const [
                        Text(
                          'Address Details',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Current Address ───────────────────────────────────
                    TextFormField(
                      controller: addresscontroller,
                      maxLines: 1,
                      decoration: _dec('Current Address', Icons.location_on),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return 'Please Enter Current Address';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim()))
                          return 'Current Address must contain only letters';
                        if (value.trim().length < 3)
                          return 'Current Address name must be at least 3 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── State ─────────────────────────────────────────────
                    TextFormField(
                      controller: statecontroller,
                      decoration: _dec('State', Icons.flag_outlined),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return 'Please Enter State';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim()))
                          return 'State must contain only letters';
                        if (value.trim().length < 3)
                          return 'State name must be at least 3 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── City ──────────────────────────────────────────────
                    TextFormField(
                      textCapitalization: TextCapitalization.words,
                      controller: citicontroller,
                      decoration: _dec('City', Icons.location_city),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return 'Please Enter City';
                        if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value.trim()))
                          return 'City must contain only letters';
                        if (value.trim().length < 3)
                          return 'City name must be at least 3 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Pin Code ──────────────────────────────────────────
                    TextFormField(
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      controller: pincodecontroller,
                      decoration: _dec('Pin Code', Icons.pin_drop),
                      validator: (value) {
                        if (value!.isEmpty) return 'Please Enter Pin Code';
                        if (value.length < 6)
                          return 'Pin Code must be exactly 6 digits';
                        if (!RegExp(r'^[0-9]+$').hasMatch(value))
                          return 'Pin Code must contain only digits';
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),

                    // ── Region ────────────────────────────────────────────
                    TextFormField(
                      controller: regioncontroller,
                      decoration: _dec('Region', Icons.terrain),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty)
                          return 'Please Enter Region';
                        if (value.trim().length < 3)
                          return 'Region must be at least 3 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // ── Next button ───────────────────────────────────────
                    InkWell(
                      onTap: () {
                        if (_formKey.currentState!.validate()) {
                          setState(() => isLoading = true);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BankDetailsScr(
                                  name: widget.name.toString(),
                                  email: widget.email.toString(),
                                  mobile: widget.mobile.toString(),
                                  contact: widget.contact.toString(),
                                  emergencycontact:
                                      widget.emergencycontact.toString(),
                                  emergencyemail:
                                      widget.emergencyemail.toString(),
                                  emergencyemailmain:
                                      widget.emergencyemailmain.toString(),
                                  gender: widget.gender.toString(),
                                  experience: widget.experience.toString(),
                                  adharf: widget.adharf.toString(),
                                  adharb: widget.adharf.toString(),
                                  licenseFrontImage:
                                      widget.licenseFrontImage.toString(),
                                  profileimage: widget.profileimage.toString(),
                                  policeimage: widget.policeimage.toString(),
                                  password: widget.password.toString(),
                                  alcohal: widget.alcohal.toString(),
                                  address: addresscontroller.text.toString(),
                                  state: statecontroller.text.toString(),
                                  city: citicontroller.text.toString(),
                                  pincode: pincodecontroller.text.toString(),
                                  region: regioncontroller.text.toString(),
                                  licenseBackImage: widget.licenseBackImage,
                                  dob: widget.dob,
                                  edob: widget.edob,
                                ),
                              ));
                          setState(() => isLoading = false);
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
                                  "Next",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 18),
                                ),
                              ),
                            )
                          : LoadingWidget(context),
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

  String _getAreaFromAddress(String formattedAddress) {
    List<String> addressComponents = formattedAddress.split(', ');
    String area = addressComponents.firstWhere(
      (element) => element.endsWith('Area'),
      orElse: () => 'N/A',
    );
    return area;
  }
}
