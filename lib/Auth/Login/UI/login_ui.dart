import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pristine_andaman_driver/Api/constant.dart';
import 'package:pristine_andaman_driver/Components/button_custom.dart';
import 'package:pristine_andaman_driver/Provider/UserProvider.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:provider/provider.dart';

import '../../../Model/GetSignInModel.dart';
import '../../Registration/signUp.dart';
import '../../Verification/UI/verification_page.dart';
import 'LoginScreen.dart';
import 'login_interactor.dart';

class LoginUI extends StatefulWidget {
  final LoginInteractor loginInteractor;

  LoginUI(this.loginInteractor);

  @override
  _LoginUIState createState() => _LoginUIState();
}

class _LoginUIState extends State<LoginUI> {
  // final TextEditingController _numberController =
  //     TextEditingController(text: '+91 9854596545');
  final _numberController = TextEditingController();
  String isoCode = '';

  var snackBar = SnackBar(
    content: Text('Can not Empty!'),
  );

  _signIn() async {
    // print("click");
    var user = Provider.of<UserProvider>(context, listen: false);
    if (_numberController.text.toString().isNotEmpty &&
        _numberController.text.toString().length > 9 &&
        _numberController.text.toString().length < 11) {
      GetSignInModel? model =
          await getSingIn(_numberController.text.toString());
      if (model!.status == true) {
        user.userId = model.data.toString();
        user.otp = model.otp.toString();
        user.mobileno = model.phone.toString();
        user.message = model.message.toString();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerificationPage(
              _numberController.text.trim().toString(),
              model.otp.toString(),
            ),
          ),
        );

        // widget.loginInteractor.loginWithMobile(isoCode, _numberController.text);
      } else {
        // Toast.show("${model.message}", duration: Toast.lengthShort, gravity:  Toast.bottom);
        // ScaffoldMessenger.of(context).showSnackBar(snackBar);
        // Toast.show("Toast plugin app", duration: Toast.lengthShort, gravity:  Toast.bottom);
        // Fluttertoast.showToast(
        //     msg: "This is Center Short Toast",
        //     toastLength: Toast.LENGTH_SHORT,
        //     gravity: ToastGravity.BOTTOM,
        //     timeInSecForIosWeb: 1,
        //     backgroundColor: Colors.red,
        //     textColor: Colors.white,
        //     fontSize: 16.0
        // );
      }
    } else if (_numberController.text.toString().length > 9 &&
        _numberController.text.toString().length < 11) {
      Fluttertoast.showToast(
          msg: "Please Enter Valid Mobile Number",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0);
    } else {
      Fluttertoast.showToast(
          msg: "Please Enter Valid Mobile Number",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0);
      // Toast.show("Toast plugin app", duration: Toast.lengthShort, gravity:  Toast.bottom);
      // ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 100,
            ),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/login_image.png", scale: 4.5),
                  // SizedBox(width: 12),
                  // Text("Pristine\nAndaman", style: TextStyle(fontSize: 28, color: AppTheme.primaryColor),),
                ],
              ),
            ),
            SizedBox(
              height: 40,
            ),
            Container(
              width: (MediaQuery.of(context).size.width) - 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Enter your',
                      style:
                          TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    Text('mobile number',
                        style: TextStyle(
                            fontSize: 32, fontWeight: FontWeight.w900)),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20.0),
                      child: Text('We will send you a confirmation code'),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    TextFormField(
                      keyboardType: TextInputType.phone,
                      controller: _numberController,
                      maxLength: 10,
                      decoration: InputDecoration(
                        fillColor: MyColorName.lightGrey,
                        counterText: "",
                        hintText: "Enter Number",
                        hintStyle: TextStyle(
                            color: Colors.grey, fontWeight: FontWeight.bold),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    !loading
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10.0),
                            child: GestureDetector(
                                onTap: () {
                                  if (_numberController.text == "" ||
                                      _numberController.text.length != 10) {
                                    UI.setSnackBar(
                                        "Please Enter Valid Mobile Number",
                                        context);
                                    return;
                                  }
                                  setState(() {
                                    loading = true;
                                  });
                                  loginUser();
                                },
                                child: ButtonCustom(
                                  title: 'SEND OTP',
                                )),
                          )
                        : Center(
                            child: Container(
                              width: 50,
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                          ),
                    SizedBox(
                      height: 15,
                    )
                  ],
                ),
              ),
            ),
            InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SignUpScr(),
                  ),
                );
              },
              child: Text(
                'Don’t have an account? Sign Up',
                style:
                    theme.textTheme.titleMedium!.copyWith(color: Colors.black),
              ),
            ),
            SizedBox()
          ],
        ),
      ),
    );
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool loading = false;
  loginUser() async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        Map data;
        data = {
          "user_phone": _numberController.text.trim().toString(),
          "fcm_id": fcmToken.toString(),
          "device_id": androidInfo.id.toString(),
        };
        print('PrintData:_____${data}______');
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl + "send_otp_driver"), data);
        print(response);
        bool status = true;
        String msg = response['message'];
        setState(() {
          loading = false;
        });

        if (response['status']) {
          UI.setSnackBar(msg, context, color: Colors.green);
          //navigateScreen(context, RegisterPage(_numberController.text.trim()));
          navigateScreen(
              context,
              VerificationPage(_numberController.text.trim().toString(),
                  response['otp'].toString()));
          // navigateScreen(context, VerificationPage(_numberController.text.trim()));
        } else {
          if (msg.contains("Approve")) {
            showDialog(
                context: context,
                barrierDismissible: false,
                builder: (BuildContext context) {
                  return AlertDialog(
                    title: Text("Alert"),
                    content: Text("Wait For Admin Approval"),
                    actions: <Widget>[
                      ElevatedButton(
                          child: Text('OK'),
                          style: ButtonStyle(
                            backgroundColor: MaterialStateProperty.all(
                                MyColorName.primaryLite),
                          ),
                          /* shape: RoundedRectangleBorder(
                                    side: BorderSide(color: Colors.transparent)),
                                textColor: Theme.of(context).colorScheme.primary,*/
                          onPressed: () async {
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LoginScreen(),
                                ),
                                (route) => false);
                          }),
                    ],
                  );
                });
            /* showDialog(
                context: context,
                builder: (context) {
                  return Dialog(
                    child: Container(
                      padding: EdgeInsets.all(getWidth(10)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          text("Wait For Admin Approval",
                            fontFamily: fontMedium,
                            textColor: Colors.black,
                            isCentered:   true,
                            fontSize: 10.sp,),
                          boxHeight(20),
                          ElevatedButton(onPressed: (){
                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(builder: (context) => LoginUi()),
                                    (route) => false);
                          }, child: text("OK", fontFamily: fontMedium,
                            textColor: Colors.white,
                            isCentered:   true,
                            fontSize: 10.sp,))
                        ],
                      ),),
                  );
                });*/
          } else {
            UI.setSnackBar(msg, context);
            // navigateScreen(
            //     context, RegisterPage(_numberController.text.trim()));
          }
        }
      } on TimeoutException catch (_) {
        UI.setSnackBar("Something Went Wrong", context);
        setState(() {
          loading = false;
        });
      }
    } else {
      UI.setSnackBar("No Internet Connection", context);
      setState(() {
        loading = false;
      });
    }
  }
}
