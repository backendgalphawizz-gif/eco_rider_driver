import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pristine_andaman_driver/DrawerPages/Home/offline_page.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Api/CustomSnackbar.dart';
import '../../Api/CustomeButton.dart';
import '../../utils/PushNotificationService.dart';

class UpdateProfile extends StatefulWidget {
  const UpdateProfile({Key? key}) : super(key: key);

  @override
  State<UpdateProfile> createState() => _UpdateProfileState();
}

class _UpdateProfileState extends State<UpdateProfile> {
  static const String _displayDateFormat = 'dd-MM-yyyy';
  static const String _apiDateFormat = 'yyyy-MM-dd';

  String profileImageBaseUrl =
      'https://developmentalphawizz.com/eco_rider/upload/customer_profiles/';

  String? _readDataField(Map data, List<String> keys) {
    for (final key in keys) {
      final value = data[key]?.toString().trim();
      if (value != null &&
          value.isNotEmpty &&
          value.toLowerCase() != 'null') {
        return value;
      }
    }
    return null;
  }

  String _resolveImageUrl(String? fileName) {
    if (fileName == null ||
        fileName.trim().isEmpty ||
        fileName.toLowerCase() == 'null') {
      return '';
    }
    final value = fileName.trim();
    if (value.startsWith('http')) return value;
    final base = profileImageBaseUrl.endsWith('/')
        ? profileImageBaseUrl
        : '$profileImageBaseUrl/';
    if (value.startsWith('/')) {
      return 'https://developmentalphawizz.com/eco_rider$value';
    }
    return base + value;
  }

  String _formatDateForDisplay(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final value = raw.trim();

    final displayFormats = [_displayDateFormat, 'dd-MM-yy', 'dd/MM/yyyy', 'dd/MM/yy'];
    for (final format in displayFormats) {
      try {
        return DateFormat(_displayDateFormat)
            .format(DateFormat(format).parse(value));
      } catch (_) {}
    }

    final apiFormats = [
      _apiDateFormat,
      'yyyy-MM-dd HH:mm:ss',
      'yyyy/MM/dd',
      'dd MMM yyyy',
    ];
    for (final format in apiFormats) {
      try {
        return DateFormat(_displayDateFormat)
            .format(DateFormat(format).parse(value));
      } catch (_) {}
    }

    try {
      return DateFormat(_displayDateFormat).format(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  String _formatDateForApi(String displayValue) {
    if (displayValue.trim().isEmpty) return '';
    final value = displayValue.trim();

    final parseFormats = [
      _displayDateFormat,
      'dd-MM-yy',
      'dd/MM/yyyy',
      'dd/MM/yy',
      _apiDateFormat,
      'yyyy-MM-dd HH:mm:ss',
    ];
    for (final format in parseFormats) {
      try {
        return DateFormat(_apiDateFormat)
            .format(DateFormat(format).parse(value));
      } catch (_) {}
    }

    try {
      return DateFormat(_apiDateFormat).format(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  Future<void> _selectDobDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (dobCon.text.isNotEmpty) {
      try {
        initialDate = DateFormat(_displayDateFormat).parse(dobCon.text);
      } catch (_) {
        try {
          initialDate = DateTime.parse(dobCon.text);
        } catch (_) {}
      }
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        dobCon.text = DateFormat(_displayDateFormat).format(picked);
      });
    }
  }

  Future<void> _selectExpiryDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (edobCon.text.isNotEmpty) {
      try {
        initialDate = DateFormat(_displayDateFormat).parse(edobCon.text);
      } catch (_) {
        try {
          initialDate = DateTime.parse(edobCon.text);
        } catch (_) {}
      }
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(DateTime.now())
          ? DateTime.now()
          : initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        edobCon.text = DateFormat(_displayDateFormat).format(picked);
      });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getuserdata();
  }

  // ── Shared input decoration ────────────────────────────────────────────────
  InputDecoration _fieldDecoration({
    required String hint,
    required IconData icon,
    bool isRequired = false,
  }) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: MyColorName.primaryLite, size: 20),
      label: isRequired
          ? RichText(
              text: TextSpan(
                text: hint,
                style: const TextStyle(fontSize: 13, color: Color(0xFFAAAAAA)),
                children: const [
                  TextSpan(
                      text: ' *',
                      style: TextStyle(color: Colors.red, fontSize: 13)),
                ],
              ),
            )
          : null,
      hintText: isRequired ? null : hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFAAAAAA)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide:
            const BorderSide(color: MyColorName.primaryLite, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red, width: 1.5),
      ),
    );
  }

  // ── Section header ─────────────────────────────────────────────────────────
  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: MyColorName.primaryLite, size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: MyColorName.primaryLite,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Divider(
                color: MyColorName.primaryLite.withOpacity(0.25), thickness: 1),
          ),
        ],
      ),
    );
  }

  // ── Document upload tile ───────────────────────────────────────────────────
  Widget _buildDocPreview(
      File? imageFile, String networkUrl, IconData docIcon) {
    if (imageFile != null) {
      return Image.file(
        imageFile,
        fit: BoxFit.cover,
        key: ValueKey(imageFile.path),
      );
    }
    if (networkUrl.isEmpty) {
      return Icon(docIcon, size: 32, color: Colors.grey.shade400);
    }
    return Image.network(
      networkUrl,
      fit: BoxFit.cover,
      key: ValueKey(networkUrl),
      errorBuilder: (_, __, ___) =>
          Icon(docIcon, size: 32, color: Colors.grey.shade400),
    );
  }

  Widget _docTile({
    required String label,
    required String sublabel,
    required File? imageFile,
    required String networkUrl,
    required VoidCallback onTap,
    required IconData docIcon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 72,
                width: 88,
                color: Colors.grey.shade100,
                child: _buildDocPreview(imageFile, networkUrl, docIcon),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: Colors.black87),
                  ),
                  if (sublabel.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        sublabel,
                        style: TextStyle(
                            fontSize: 11, color: Colors.grey.shade500),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: MyColorName.primaryLite.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: MyColorName.primaryLite.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.upload_rounded,
                            size: 14, color: MyColorName.primaryLite),
                        const SizedBox(width: 4),
                        Text(
                          imageFile != null ? 'Change' : 'Upload',
                          style: const TextStyle(
                              fontSize: 12,
                              color: MyColorName.primaryLite,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: const Color(0xffF6F6F6),
        appBar: AppBar(
          backgroundColor: MyColorName.primaryLite,
          centerTitle: true,
          title: const Text('Update Profile',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              )),
          elevation: 0,
        ),
        bottomNavigationBar: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: MyColorName.primaryLite,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  if (_selectvehiclecat == null) {
                    customSnackbar(context, 'Please Select Gender');
                    return;
                  }
                  if (alcchohal == null) {
                    customSnackbar(
                        context, 'Please Select Alcohol Consumption');
                    return;
                  }
                  updateProfile();
                }
              },
              child: const Text(
                'Update Profile',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        body: !isLoading
            ? Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Personal Information ─────────────────────────
                      _sectionHeader(
                          'Personal Information', Icons.person_outline_rounded),
                      TextFormField(
                        controller: ownernameController,
                        decoration: _fieldDecoration(
                            hint: 'Full Name', icon: Icons.person_rounded),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Please Enter Full Name';
                          if (v.trim().length < 2)
                            return 'Please enter a valid Name';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emailC,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _fieldDecoration(
                            hint: 'Email Address', icon: Icons.email_rounded),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'Please Enter Email';
                          if (!value.contains('@'))
                            return 'Email must contain @';
                          if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,}$')
                              .hasMatch(value))
                            return 'Please enter valid email (example@gmail.com)';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        maxLength: 10,
                        controller: mobilecontroller,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                                hint: 'Mobile Number',
                                icon: Icons.phone_android_rounded)
                            .copyWith(counterText: ''),
                        validator: (v) {
                          if (v!.isEmpty) return 'Please Enter Mobile Number';
                          if (v.length < 10)
                            return 'Please Enter Valid Mobile Number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      // Gender Dropdown
                      Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Row(
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(left: 14, right: 8),
                              child: Icon(Icons.wc_rounded,
                                  color: MyColorName.primaryLite, size: 20),
                            ),
                            Expanded(
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton2(
                                  hint: Text(
                                    'Select Gender',
                                    style: TextStyle(
                                        color: Colors.grey.shade500,
                                        fontSize: 13),
                                  ),
                                  value: _selectvehiclecat,
                                  onChanged: (newValue) {
                                    setState(() => _selectvehiclecat =
                                        newValue.toString());
                                  },
                                  items: selectvehicle_List.map((location) {
                                    return DropdownMenuItem(
                                      child: Text(location),
                                      value: location,
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: ecperienceC,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                            hint: 'Driving Experience (Years)',
                            icon: Icons.drive_eta_rounded),
                        validator: (v) => v!.isEmpty
                            ? 'Please Enter Driving Experience'
                            : null,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        readOnly: true,
                        controller: dobCon,
                        onTap: () => _selectDobDate(context),
                        decoration: _fieldDecoration(
                            hint: 'Date of Birth', icon: Icons.cake_rounded),
                        validator: (v) =>
                            v!.isEmpty ? 'Please select Date Of Birth' : null,
                      ),

                      // ── Documents ────────────────────────────────────
                      _sectionHeader('Documents', Icons.folder_copy_rounded),
                      _docTile(
                        label: 'Aadhar Card',
                        sublabel: 'Front Side',
                        imageFile: adharfronImg,
                        networkUrl: _resolveImageUrl(adharf),
                        onTap: () => showAlertDialog(context, 'aadharfront'),
                        docIcon: Icons.credit_card_rounded,
                      ),
                      _docTile(
                        label: 'Aadhar Card',
                        sublabel: 'Back Side',
                        imageFile: adharbackImg,
                        networkUrl: _resolveImageUrl(adharb),
                        onTap: () => showAlertDialog(context, 'aadharback'),
                        docIcon: Icons.credit_card_rounded,
                      ),
                      _docTile(
                        label: 'Driving Licence',
                        sublabel: 'Front Side',
                        imageFile: licenceImg,
                        networkUrl: _resolveImageUrl(licenceImage),
                        onTap: () => showAlertDialog(context, 'license'),
                        docIcon: Icons.badge_rounded,
                      ),
                      _docTile(
                        label: 'Profile Photo',
                        sublabel: 'Tap to capture',
                        imageFile: userImg,
                        networkUrl: _resolveImageUrl(imagepath),
                        onTap: () => pickImage(ImageSource.camera, 'profile'),
                        docIcon: Icons.person_rounded,
                      ),
                      _docTile(
                        label: 'Police Verification',
                        sublabel: 'Document',
                        imageFile: policeImg,
                        networkUrl: _resolveImageUrl(police),
                        onTap: () => showAlertDialog(context, 'Verification'),
                        docIcon: Icons.verified_user_rounded,
                      ),
                      const SizedBox(height: 4),
                      TextFormField(
                        keyboardType: TextInputType.text,
                        controller: licenceNumberc,
                        maxLength: 25,
                        decoration: _fieldDecoration(
                                hint: 'Licence Number',
                                icon: Icons.badge_rounded)
                            .copyWith(counterText: ''),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Please Select Licence Number';
                          if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(v.trim()))
                            return 'Licence Number must be alphanumeric';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        readOnly: true,
                        controller: edobCon,
                        onTap: () => _selectExpiryDate(context),
                        decoration: _fieldDecoration(
                            hint: 'Licence Expiry Date',
                            icon: Icons.event_busy_rounded),
                        validator: (v) => v!.isEmpty
                            ? 'Please Select Licence Expiry Date'
                            : null,
                      ),

                      // ── Address Details ──────────────────────────────
                      _sectionHeader('Address Details', Icons.home_rounded),
                      TextFormField(
                        controller: addresscontroller,
                        maxLines: 1,
                        decoration: _fieldDecoration(
                            hint: 'Current Address',
                            icon: Icons.home_rounded,
                            isRequired: true),

                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Please Enter Current Address';
                          if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v.trim()))
                            return 'Current Address must contain only letters';
                          if (v.trim().length < 3)
                            return 'At least 3 characters';
                          return null;
                        },
                        // validator: (v) {
                        //   if (v == null || v.trim().isEmpty)
                        //     return 'Please Enter Current Address';
                        //   final words = v.trim().split(RegExp(r'\s+'));
                        //   if (words.length < 3)
                        //     return 'Address must contain at least 3 words';
                        //   if (v.trim().length < 10)
                        //     return 'Please enter a complete address';
                        //   return null;
                        // },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: regioncontroller,
                        decoration: _fieldDecoration(
                            hint: 'Region',
                            icon: Icons.my_location_rounded,
                            isRequired: true),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Please Enter Region';
                          if (v.trim().length < 3)
                            return 'Region must be at least 3 characters';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: statecontroller,
                              decoration: _fieldDecoration(
                                  hint: 'State',
                                  icon: Icons.flag_outlined,
                                  isRequired: true),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty)
                                  return 'Please Enter State';
                                if (!RegExp(r'^[a-zA-Z\s]+$')
                                    .hasMatch(v.trim()))
                                  return 'State must contain only letters';
                                if (v.trim().length < 3)
                                  return 'At least 3 characters';
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              textCapitalization: TextCapitalization.words,
                              controller: citicontroller,
                              decoration: _fieldDecoration(
                                  hint: 'City',
                                  icon: Icons.location_city_rounded,
                                  isRequired: true),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty)
                                  return 'Please Enter City';
                                if (!RegExp(r'^[a-zA-Z\s]+$')
                                    .hasMatch(v.trim())) return 'Letters only';
                                if (v.trim().length < 3)
                                  return 'At least 3 characters';
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: pincodecontroller,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: _fieldDecoration(
                                hint: 'Pin Code',
                                icon: Icons.pin_drop_rounded,
                                isRequired: true)
                            .copyWith(counterText: ''),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Please Enter Pin Code';
                          if (!RegExp(r'^[0-9]+$').hasMatch(v))
                            return 'Pin Code must contain only digits';
                          if (v.length < 6)
                            return 'Pin Code must be exactly 6 digits';
                          return null;
                        },
                      ),

                      // ── Banking Details ──────────────────────────────
                      _sectionHeader(
                          'Banking Details', Icons.account_balance_rounded),
                      TextFormField(
                        controller: banknameC,
                        textCapitalization: TextCapitalization.words,
                        decoration: _fieldDecoration(
                            hint: 'Bank Name',
                            icon: Icons.account_balance_rounded,
                            isRequired: true),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Please Enter Bank Name';
                          final val = v.trim();
                          if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(val))
                            return 'Bank Name must contain only letters';
                          if (val.length < 3)
                            return 'Please enter a valid Bank Name';
                          if (RegExp(r'^(.)\1+$')
                              .hasMatch(val.replaceAll(' ', '')))
                            return 'Please enter a valid Bank Name';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        controller: accountNumberC,
                        maxLength: 18,
                        decoration: _fieldDecoration(
                                hint: 'Account Number',
                                icon: Icons.credit_card_rounded,
                                isRequired: true)
                            .copyWith(counterText: ''),
                        validator: (v) {
                          if (v == null || v.isEmpty)
                            return 'Please Enter Account Number';
                          if (!RegExp(r'^[0-9]+$').hasMatch(v))
                            return 'Account Number must contain only digits';
                          if (v.length < 9)
                            return 'Account Number must be at least 9 digits';
                          if (v.length > 18)
                            return 'Account Number must not exceed 18 digits';
                          if (RegExp(r'^(.)\1+$').hasMatch(v))
                            return 'Please enter a valid Account Number';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        maxLength: 11,
                        textCapitalization: TextCapitalization.characters,
                        controller: ifscC,
                        decoration: _fieldDecoration(
                                hint: 'IFSC Code',
                                icon: Icons.account_balance_outlined,
                                isRequired: true)
                            .copyWith(counterText: ''),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty)
                            return 'Please Enter IFSC Code';
                          final val = v.trim().toUpperCase();
                          if (val.length != 11)
                            return 'IFSC Code must be exactly 11 characters';
                          if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(val))
                            return 'Invalid IFSC (e.g. SBIN0001234)';
                          if (RegExp(r'^(.)\1+$').hasMatch(val.substring(5)))
                            return 'Please enter a valid IFSC Code';
                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        maxLength: 50,
                        controller: upiIdC,
                        decoration: _fieldDecoration(
                                hint: 'UPI ID (e.g. name@bank)',
                                icon: Icons.payment_rounded,
                                isRequired: false)
                            .copyWith(counterText: ''),
                        validator: (v) {
                          if (v != null && v.trim().isNotEmpty) {
                            final val = v.trim();
                            if (!RegExp(r'^[a-zA-Z0-9.\-_]{2,}@[a-zA-Z]{2,}$')
                                .hasMatch(val))
                              return 'Invalid UPI ID — format: name@bank (e.g. abc@okaxis)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 80),

                      // ── Emergency Contacts ───────────────────────────
                      _sectionHeader(
                          'Emergency Contacts', Icons.emergency_rounded),
                      TextFormField(
                        maxLength: 10,
                        controller: emergencyContact1C,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                                hint: 'Emergency Contact 1',
                                icon: Icons.phone_forwarded_rounded)
                            .copyWith(counterText: ''),
                        // validator: (v) {
                        //   if (v != null && v.isNotEmpty && v.length < 10)
                        //     return 'Please Enter Valid Contact Number';
                        //   return null;
                        // },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        maxLength: 10,
                        controller: emergencyContact2C,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                                hint: 'Emergency Contact 2',
                                icon: Icons.phone_forwarded_rounded)
                            .copyWith(counterText: ''),
                        // validator: (v) {
                        //   if (v != null && v.isNotEmpty && v.length < 10)
                        //     return 'Please Enter Valid Contact Number';
                        //   return null;
                        // },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emergencyEmail1C,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _fieldDecoration(
                            hint: 'Emergency Email 1',
                            icon: Icons.email_outlined),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return null; // optional field, no error
                          }

                          if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,}$')
                              .hasMatch(value)) {
                            return 'Please enter valid email (example@gmail.com)';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: emergencyEmail2C,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _fieldDecoration(
                            hint: 'Emergency Email 2',
                            icon: Icons.email_outlined),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return null; // optional field, no error
                          }

                          if (!RegExp(r'^[^@]+@[^@]+\.[a-zA-Z]{2,}$')
                              .hasMatch(value)) {
                            return 'Please enter valid email (example@gmail.com)';
                          }

                          return null;
                        },
                      ),

                      // ── Driver Alcohol ───────────────────────────────
                      _sectionHeader(
                          'Other Details', Icons.info_outline_rounded),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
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
                                  onTap: () =>
                                      setState(() => alcchohal = 'Yes'),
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
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          border: Border.all(
                                              color: MyColorName.primaryLite,
                                              width: 1.5),
                                        ),
                                        child: Center(
                                          child: alcchohal == 'Yes'
                                              ? const Icon(Icons.check,
                                                  color:
                                                      MyColorName.primaryLite,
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
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          border: Border.all(
                                              color: MyColorName.primaryLite,
                                              width: 1.5),
                                        ),
                                        child: Center(
                                          child: alcchohal == 'No'
                                              ? const Icon(Icons.check,
                                                  color:
                                                      MyColorName.primaryLite,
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
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              )
            : Center(child: LoadingWidget(context)),
      ),
    );
  }

  bool isLoading = false;
  var getdataa;
  var imagepath;
  var adharf;
  var police;
  var adharb;
  var licenceImage;
  String? _selectvehiclecat;
  List selectvehicle_List = ['Male', 'Female', 'Others'];
  final _formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  TextEditingController ownernameController = TextEditingController();
  TextEditingController mobilecontroller = TextEditingController();
  getuserdata() async {
    setState(() {
      isLoading = true;
    });
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    var param = {
      'user_id': userId.toString(),
    };

    apiBaseHelper
        .postAPICall(
            Uri.parse(
                'https://developmentalphawizz.com/eco_rider/api/driver/Authentication/get_profile_driver'),
            param)
        .then(
      (getDta) {
        bool error = getDta['status'];
        String msg = getDta['message'];
        if (error == true) {
          print(
              "===my technic==== api===${getDta['data']['gender']}===============");
          String getGender = "${getDta['data']['gender']}";
          String capitalizedA =
              "${getGender[0].toUpperCase()}${getGender.substring(1)}";

          setState(() {
            print("===my technic=====convert==${capitalizedA}===============");
            profileImageBaseUrl = getDta['image_path']?.toString() ??
                profileImageBaseUrl;
            _selectvehiclecat = capitalizedA.toString();
            ownernameController.text =
                getDta['data']['user_name']?.toString() ?? '';
            emailC.text = getDta['data']['email']?.toString() ?? '';
            mobilecontroller.text = getDta['data']['phone']?.toString() ?? '';
            imagepath = getDta['data']['user_image']?.toString() ?? '';
            ecperienceC.text = getDta['data']['driving_exp']?.toString() ?? '';
            addresscontroller.text =
                getDta['data']['address']?.toString() ?? '';
            statecontroller.text = getDta['data']['state']?.toString() ?? '';
            citicontroller.text = getDta['data']['city']?.toString() ?? '';
            pincodecontroller.text =
                getDta['data']['pin_code']?.toString() ?? '';
            edobCon.text =
                _formatDateForDisplay(getDta['data']['driving_expire']?.toString());
            dobCon.text = _formatDateForDisplay(getDta['data']['dob']?.toString());
            licenceNumberc.text =
                getDta['data']['license_no']?.toString() ?? '';
            regioncontroller.text = getDta['data']['region']?.toString() ?? '';
            banknameC.text = getDta['data']['bank_name']?.toString() ?? '';
            accountNumberC.text =
                getDta['data']['account_number']?.toString() ?? '';
            ifscC.text = getDta['data']['ifsc_code']?.toString() ?? '';
            upiIdC.text = getDta['data']['upi_id']?.toString() ?? '';
            emergencyContact1C.text =
                getDta['data']['emergency_contact1']?.toString() ?? '';
            emergencyContact2C.text =
                getDta['data']['emergency_contact2']?.toString() ?? '';
            emergencyEmail1C.text =
                getDta['data']['emergency_contact1_email']?.toString() ?? '';
            emergencyEmail2C.text =
                getDta['data']['emergency_contact2_email']?.toString() ?? '';
            final rawAlcohal =
                getDta['data']['driver_console_alcohal']?.toString() ?? '';
            alcchohal = rawAlcohal.isNotEmpty
                ? '${rawAlcohal[0].toUpperCase()}${rawAlcohal.substring(1).toLowerCase()}'
                : null;
            // licenceImage = getDta['data']['driving_licence_photo1'].toString();
            licenceImage = _readDataField(getDta['data'],
                ['driving_licence_photo', 'driving_licence_photo1']);
            adharf = _readDataField(getDta['data'],
                ['aadhar_card_f', 'aadhar_card_f1']);
            adharb = _readDataField(getDta['data'], [
              'aadhar_card_b',
              'aadhar_card_b1',
              'aadhar_card_back',
            ]);
            if (adharb != null && adharf != null && adharb == adharf) {
              adharb = null;
            }
            police = _readDataField(getDta['data'],
                ['police_verification_document']);
            lat = getDta['data']['latitude'].toString();
            lang = getDta['data']['longitude'].toString();
            setState(() {
              isLoading = false;
            });
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }
      },
    );
  }

  List<Map<String, dynamic>> checKImageFile = [];

  Future<void> updateProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    var userId = prefs.getString('userId');
    setState(() {
      isLoading = true;
    });
    var param = {
      'driver_id': userId.toString(),
      'user_fullname': ownernameController.text.toString(),
      'user_phone': mobilecontroller.text.toString(),
      'user_email': emailC.text.toString(),
      'gender': _selectvehiclecat.toString(),
      'driving_exp': ecperienceC.text.toString(),
      'driver_console_alcohal': alcchohal.toString(),
      'current_address': addresscontroller.text.toString(),
      'region': regioncontroller.text.toString(),
      'state': statecontroller.text.toString(),
      'city': citicontroller.text.toString(),
      'pin_code': pincodecontroller.text.toString(),
      'bank_name': banknameC.text.toString(),
      'account_number': accountNumberC.text.toString(),
      'driving_expire': _formatDateForApi(edobCon.text),
      'dob': _formatDateForApi(dobCon.text),
      'license_no': licenceNumberc.text.toString(),
      'ifsc_code': ifscC.text.toString(),
      'upi_id': upiIdC.text.toString(),
      'emergency_contact1': emergencyContact1C.text.toString(),
      'emergency_contact2': emergencyContact2C.text.toString(),
      'emergency_contact1_email': emergencyEmail1C.text.toString(),
      'emergency_contact2_email': emergencyEmail2C.text.toString(),
      'driver_console_alcohal': alcchohal?.toString() ?? '',
      'longitude': '${lang.toString()}',
      'latitude': '${lat.toString()}',
    };
    print('Updateprofile_____${param}______');

    if (userImg != null) {
      List<Map<String, dynamic>> imagefile = [
        {"key": "user_image", "filePath": "${userImg!.path}"},
      ];

      checKImageFile.addAll(imagefile);
      setState(() {});
    }
    if (adharfronImg != null) {
      List<Map<String, dynamic>> imagefile = [
        {"key": "aadhar_card_f", "filePath": "${adharfronImg!.path}"},
      ];

      checKImageFile.addAll(imagefile);
      setState(() {});
    }
    if (policeImg != null) {
      List<Map<String, dynamic>> imagefile = [
        {
          "key": "police_verification_document",
          "filePath": "${policeImg!.path}"
        },
      ];

      checKImageFile.addAll(imagefile);
      setState(() {});
    }
    if (adharbackImg != null) {
      List<Map<String, dynamic>> imagefile = [
        {"key": "aadhar_card_b", "filePath": "${adharbackImg!.path}"},
      ];

      checKImageFile.addAll(imagefile);
      setState(() {});
    }
    if (licenceImg != null) {
      List<Map<String, dynamic>> imagefile = [
        {"key": "driving_licence_photo", "filePath": "${licenceImg!.path}"},
      ];

      checKImageFile.addAll(imagefile);
      setState(() {});
    }

    try {
      final getData = await apiBaseHelper.postMultipartAPICall(
          Uri.parse(
              'https://developmentalphawizz.com/eco_rider/api/Authentication/api_driverupdateprofile'),
          param,
          checKImageFile);
      if (!mounted) return;
      bool error = getData['status'];
      String? msg = getData['message'];
      setState(() => isLoading = false);
      if (error == true) {
        customSnackbar(context, msg.toString());
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OfflinePage(''),
            ));
      } else {
        customSnackbar(context, msg?.toString() ?? 'Update failed');
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        customSnackbar(context, 'Something went wrong. Please try again.');
      }
    }
  }

  final ecperienceC = TextEditingController();

  File? adharfronImg;
  File? adharbackImg;
  File? userImg;
  File? policeImg;
  File? licenceImg;

  Future<void> pickImage(ImageSource source, String type) async {
    final pickedFile = await ImagePicker().pickImage(
      source: source,
      maxHeight: 100,
      maxWidth: 100,
      imageQuality: 50, // You can adjust the image quality here
    );

    if (pickedFile != null) {
      setState(() {
        if (type == 'aadharfront') {
          adharfronImg = File(pickedFile.path);
          print('====dhfghh=====${adharfronImg!.path}');
        } else if (type == 'aadharback') {
          adharbackImg = File(pickedFile.path);
          print('=======vjhhhjhj=====${adharbackImg!.path}');
        } else if (type == 'profile') {
          userImg = File(pickedFile.path);
          print('=========zdvdgfnhnxv===${userImg!.path}');
        } else if (type == 'Verification') {
          policeImg = File(pickedFile.path);
          print('=======sccvjhhhjhj=====${policeImg!.path}');
        } else if (type == 'license') {
          licenceImg = File(pickedFile.path);
          print('=======vsdvshdfhfdv=====${licenceImg!.path}');
        }
      });
    }
  }

  showAlertDialog(BuildContext context, String type) {
    AlertDialog alert = AlertDialog(
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 25),
          child: Container(
            height: 250,
            color: Colors.transparent, //could change this to Color(0xFF737373),
            //so you don't have to change MaterialApp canvasColor
            child: Container(
                decoration: new BoxDecoration(
                    color: Colors.white,
                    borderRadius: new BorderRadius.only(
                        topLeft: const Radius.circular(10.0),
                        topRight: const Radius.circular(10.0))),
                child: Column(
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    Container(
                      height: 5,
                      width: 150,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(75),
                          color: Colors.grey),
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    Text(
                      'Select Any One Option',
                      style: TextStyle(
                          fontSize: 17,
                          color: Colors.black,
                          fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    InkWell(
                      onTap: () {
                        print(type);
                        Navigator.of(context).pop();
                        pickImage(ImageSource.gallery, type);
                      },
                      child: Card(
                        elevation: 5,
                        child: Container(
                          width: 200,
                          height: 50,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8)),
                          child: Center(child: Text('Select From Gallery')),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    InkWell(
                      onTap: () {
                        print(type);
                        Navigator.of(context).pop();
                        pickImage(ImageSource.camera, type);
                      },
                      child: Card(
                        elevation: 5,
                        child: Container(
                          width: 200,
                          height: 50,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8)),
                          child: Center(child: Text('Select From Camera')),
                        ),
                      ),
                    )
                  ],
                )),
          ),
        ),
      ],
    );

    // show the dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return alert;
      },
    );
  }

  var alcchohal;

  TextEditingController statecontroller = TextEditingController();
  TextEditingController pincodecontroller = TextEditingController();
  TextEditingController citicontroller = TextEditingController();
  TextEditingController addresscontroller = TextEditingController();
  TextEditingController regioncontroller = TextEditingController();
  // void showPlacePicker() async {
  //   LocationResult result = await Navigator.of(context).push(MaterialPageRoute(
  //       builder: (context) =>
  //           PlacePicker("AIzaSyDPsdTq-a4AHYHSNvQsdAlZgWvRu11T9pM")));
  //
  //   // Check if the user picked a place
  //   if (result != null) {
  //     setState(() {
  //       addresscontroller.text = '${result.formattedAddress}';
  //       print(addresscontroller.text);
  //     });
  //     setState(() {
  //       lat = "${result.latLng!.latitude}";
  //       print(lat);
  //
  //       lang = "${result.latLng!.longitude}";
  //       print(lang);
  //       citicontroller.text = result.city!.name.toString();
  //       statecontroller.text = result.administrativeAreaLevel1!.name.toString();
  //       pincodecontroller.text = result.postalCode.toString();
  //
  //       print(citicontroller.text);
  //     });
  //   }
  // }

  String _getAreaFromAddress(String formattedAddress) {
    List<String> addressComponents = formattedAddress.split(', ');

    String area = addressComponents.firstWhere(
      (element) => element.endsWith('Area'),
      orElse: () => 'N/A',
    );

    return area;
  }

  var lat;
  var lang;
  final banknameC = TextEditingController();
  final accountNumberC = TextEditingController();
  final licenceNumberc = TextEditingController();
  TextEditingController dobCon = new TextEditingController();
  TextEditingController edobCon = new TextEditingController();
  final edob = TextEditingController();
  final ifscC = TextEditingController();
  final upiIdC = TextEditingController();
  final emergencyContact1C = TextEditingController();
  final emergencyContact2C = TextEditingController();
  final emergencyEmail1C = TextEditingController();
  final emergencyEmail2C = TextEditingController();
}
