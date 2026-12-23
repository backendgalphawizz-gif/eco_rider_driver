import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:pristine_andaman_driver/Model/my_ride_model.dart';
import 'package:pristine_andaman_driver/Model/reason_model.dart';
import 'package:pristine_andaman_driver/Theme/style.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/PushNotificationService.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:pristine_andaman_driver/utils/widget.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

Timer? timer;

class RideInfoNew extends StatefulWidget {
  MyRideModel model;
  String? check;
  int updateIndex = 0;
  int? statusIndex;
  int complete;

  RideInfoNew(this.model,
      {this.check, this.statusIndex, required this.complete});

  @override
  State<RideInfoNew> createState() => _RideInfoNewState();
}

class _RideInfoNewState extends State<RideInfoNew> with WidgetsBindingObserver {
  DateTime? currentBackPressTime;
  bool condition = false;
  bool fromGarage = false;
  File? startMeterImg;
  File? endMeterImg;
  List<XFile> uploadedImages = [];

  Future<bool> onWill() async {
    DateTime now = DateTime.now();
    print(widget.model.bookingType.toString());
    if (widget.model.acceptReject == "3" ||
        !(widget.model.bookingType).toString().contains("Point")) {
      Navigator.pop(context);
    } else {
      if (currentBackPressTime == null ||
          now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
        currentBackPressTime = now;
        Common().toast("Can't Exit");
        return Future.value(false);
      }
      exit(1);
    }
    return Future.value();
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool acceptStatus = false;
  TextEditingController otpController = TextEditingController();
  TextEditingController odoMeterController = TextEditingController();
  TextEditingController parkingController = TextEditingController();
  TextEditingController tolltaxController = TextEditingController();
  TextEditingController railwayController = TextEditingController();
  TextEditingController nightChargeController = TextEditingController();
  TextEditingController stateChargeController = TextEditingController();

  bookingStatus(String bookingId, status1) async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        String ExtraTime = getExtraTime();
        String dropTime = widget.model.dropTime.toString();
        String dropDate = widget.model.dropDate.toString();

        String dateTimeString = "$dropDate $dropTime";
        print("Parsing: $dateTimeString");

        // Your drop time as a string (in 24-hour format)
        DateTime dropDateTime = DateTime.parse(dateTimeString);

        // Assume the current time
        DateTime currentTime = DateTime.now();

        // Parse the drop time string into a DateTime object
        DateTime formattedTime =
            DateFormat("yyyy-MM-dd HH:mm:ss").parse(dateTimeString);

        print('dateTimeString: $dateTimeString');
        print('formattedTime: $formattedTime');

        if (formattedTime.isAfter(currentTime)) {
          ExtraTime = getExtraTime();
        } else {
          ExtraTime = "0";
        }

        data = {
          "driver_id": curUserId,
          "accept_reject": status1.toString(),
          "booking_id": bookingId,
          "otp": otpController.text.toString(),
          "extra_time": ExtraTime,
          "parking_charges":
              parkingController.text == "0" || parkingController.text == 0
                  ? "0"
                  : parkingController.text,
          "toll_tax_charges":
              tolltaxController.text == "0" || tolltaxController.text == 0
                  ? "0"
                  : tolltaxController.text,
          "airport_railway_entry_charges":
              railwayController.text == "0" || railwayController.text == 0
                  ? "0"
                  : railwayController.text,
          "night_charge": nightChargeController.text == "0" ||
                  nightChargeController.text == 0
              ? "0"
              : nightChargeController.text,
          "state_tax_charge": stateChargeController.text == "0" ||
                  stateChargeController.text == 0
              ? "0"
              : stateChargeController.text,
        };

        print("COMPLETE RIDE with charge para=== $data");
        // return;
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl1 + "payment/complete_ride_driver"), data);
        print(response);
        print(response);
        setState(() {
          acceptStatus = false;
        });
        bool status = true;
        String msg = response['message'];
        UI.setSnackBar(msg, context);
        if (response['status']) {
          setState(() {
            saveStatus = true;
          });
          updatebookingStatus((widget.model.bookingId).toString(), '4');
          // Navigator.pop(context, true);
          // showDialog(
          //     context: context,
          //     builder: (context) => CompleteRideDialog(widget.model));
          // Navigator.push(context, MaterialPageRoute(builder: (context) => MyRidesPage(selected: true)));
          // remainAmountPopup();
          getSingleBooking();
        } else {}
      } on TimeoutException catch (_) {
        setState(() {
          saveStatus = true;
        });
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setState(() {
        saveStatus = true;
      });
      setSnackbar("No Internet Connection", context);
    }
  }

  String getExtraTime() {
    String dropTime = widget.model.dropTime.toString();
    String dropDate = widget.model.dropDate.toString();

    print("dropTime: $dropTime");
    print("dropDate: $dropDate");

    try {
      String dateTimeString = "$dropDate $dropTime";
      print("Parsing: $dateTimeString");

      DateTime dropDateTime = DateTime.parse(dateTimeString);
      print("Parsed dropDateTime: $dropDateTime");

      DateTime now = DateTime.now();
      print("Now: $now");

      Duration difference = now.difference(dropDateTime);
      print("Difference in minutes: ${difference.inMinutes / 60}");

      if (difference.isNegative) return "0";

      return (difference.inMinutes / 60).toString();
    } catch (e) {
      print("Date parsing failed: $e");
      return "0";
    }
  }

  startRideOtp(String bookingId, status1) async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        var request = http.MultipartRequest(
            'POST', Uri.parse(baseUrl1 + "Payment/start_ride"));
        request.fields.addAll({
          'driver_id': curUserId ?? '',
          'accept_reject': status1.toString(),
          'booking_id': bookingId,
          'otp': otpController.text.toString(),
        });
        print("Start Ride ==== ${request.fields}");
        var streamedResponse =
            await request.send().timeout(Duration(seconds: 60));
        var response = await http.Response.fromStream(streamedResponse);
        var jsonResponse = json.decode(response.body);
        print(jsonResponse);
        setState(() {
          acceptStatus = false;
        });
        String msg = jsonResponse['message'] ?? '';
        setSnackbar(msg, context);
        if (jsonResponse['status'] == true) {
          saveStatus = true;
          widget.model.acceptReject = "6";
          await showImageDialog();
        } else {}
      } catch (e) {
        print("startRideOtp error: $e");
        setState(() {
          saveStatus = true;
          acceptStatus = false;
        });
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setState(() {
        saveStatus = true;
      });
      setSnackbar("No Internet Connection", context);
    }
  }

  final ImagePicker picker = ImagePicker();
  List<File> selectedImages = [];
  bool isLoading = false;

  // -------------------------
  // PICK IMAGES FROM GALLERY
  // -------------------------
  pickFromGallery() async {
    final List<XFile>? images = await picker.pickMultiImage();
    if (images != null) {
      setState(() {
        selectedImages.addAll(images.map((e) => File(e.path)));
      });
    }
  }

  // -------------------------
  // PICK IMAGE FROM CAMERA
  // -------------------------
  pickFromCamera() async {
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        selectedImages.add(File(photo.path));
      });
    }
  }

  // -------------------------
  // REMOVE IMAGE
  // -------------------------
  removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  // -------------------------
  // SUBMIT → MULTIPART API
  // -------------------------
  uploadImages() async {
    if (selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please select at least 1 image")),
      );
      return;
    }

    setState(() => isLoading = true);

    var request = http.MultipartRequest(
      'POST',
      Uri.parse("https://yourapi.com/upload"),
    );

    for (var img in selectedImages) {
      request.files.add(await http.MultipartFile.fromPath(
        'images[]',
        img.path,
      ));
    }

    var response = await request.send();
    setState(() => isLoading = false);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload successful")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed")),
      );
    }
  }

  // -------------------------
  // SHOW DIALOG
  // -------------------------
  showImageDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: StatefulBuilder(
              builder: (context, setState2) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ------ Buttons ------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final List<XFile>? images =
                                await picker.pickMultiImage();
                            if (images != null) {
                              setState2(() {
                                selectedImages
                                    .addAll(images.map((e) => File(e.path)));
                              });
                            }
                          },
                          icon: Icon(Icons.photo),
                          label: Text("Gallery"),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final XFile? photo = await picker.pickImage(
                                source: ImageSource.camera);
                            if (photo != null) {
                              setState2(() {
                                selectedImages.add(File(photo.path));
                              });
                            }
                          },
                          icon: Icon(Icons.camera_alt),
                          label: Text("Camera"),
                        ),
                      ],
                    ),

                    SizedBox(height: 10),

                    // ------ Images Grid ------
                    selectedImages.isEmpty
                        ? Text("No images selected")
                        : SizedBox(
                            height: 150,
                            child: GridView.builder(
                              itemCount: selectedImages.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 3, crossAxisSpacing: 5),
                              itemBuilder: (_, index) {
                                return Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey),
                                        image: DecorationImage(
                                          image:
                                              FileImage(selectedImages[index]),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      top: 0,
                                      child: GestureDetector(
                                        onTap: () {
                                          setState2(() {
                                            selectedImages.removeAt(index);
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.red),
                                          child: Icon(Icons.close,
                                              color: Colors.white, size: 18),
                                        ),
                                      ),
                                    )
                                  ],
                                );
                              },
                            ),
                          ),

                    SizedBox(height: 15),

                    // ------ Submit Button ------
                    isLoading
                        ? CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: () {
                              print("asdadasdasda ${selectedImages.length}");
                              Navigator.pop(context);
                              // uploadImages();
                            },
                            style: ElevatedButton.styleFrom(
                                minimumSize: Size(double.infinity, 45)),
                            child: Text("Submit"),
                          ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> showImageUploadDialogAfterStartRide() async {
    final ImagePicker picker = ImagePicker();
    List<XFile> selectedImages = List.from(uploadedImages);

    bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Upload Ride Images"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Please upload at least one image to continue",
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 10),

                    // 🖼 Display selected images
                    selectedImages.isEmpty
                        ? Container(
                            height: 100,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Center(
                              child: Text(
                                "No images selected",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        : Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: selectedImages.map((img) {
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      File(img.path),
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: GestureDetector(
                                      onTap: () {
                                        setDialogState(() {
                                          selectedImages.remove(img);
                                        });
                                      },
                                      child: const CircleAvatar(
                                        radius: 10,
                                        backgroundColor: Colors.red,
                                        child: Icon(Icons.close,
                                            size: 12, color: Colors.white),
                                      ),
                                    ),
                                  )
                                ],
                              );
                            }).toList(),
                          ),

                    const SizedBox(height: 15),

                    // 📸 Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            // 👇 Use rootNavigator to prevent dialog closing
                            final imgs = await ImagePicker()
                                .pickMultiImage(); // Use directly

                            if (imgs.isNotEmpty) {
                              setDialogState(() {
                                for (var img in imgs) {
                                  if (!selectedImages
                                      .any((e) => e.path == img.path)) {
                                    selectedImages.add(img);
                                  }
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.photo_library),
                          label: const Text("Gallery"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            // 👇 Use rootNavigator to prevent dialog closing
                            final img = await ImagePicker().pickImage(
                              source: ImageSource.camera,
                            );

                            if (img != null) {
                              setDialogState(() {
                                if (!selectedImages
                                    .any((e) => e.path == img.path)) {
                                  selectedImages.add(img);
                                }
                              });
                            }
                          },
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Camera"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    if (selectedImages.isEmpty) {
                      UI.setSnackBar(
                          "Please upload at least one image", context);
                      return;
                    }

                    uploadedImages = selectedImages;
                    Navigator.of(dialogContext).pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text("Continue"),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true || uploadedImages.isEmpty) {
      UI.setSnackBar("Images are required for ride completion", context);
    } else {
      UI.setSnackBar("Images uploaded successfully!", context,
          color: Colors.green);
    }
  }

  startRide(String bookingId, status1) async {
    otpController.text = "";
    showDialog(
      context: context,
      // barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
                child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20))),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Start Ride",
                      style: TextStyle(
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                        onTap: () async {
                          final ImagePicker _picker = ImagePicker();
                          final XFile? pickedFile = await _picker.pickImage(
                            source: ImageSource.camera,
                          );
                          if (pickedFile != null) {
                            setState(() {
                              startMeterImg = File(pickedFile.path);
                            });
                          }
                        },
                        child: startMeterImg == null
                            ? Icon(Icons.camera_alt_outlined,
                                size: 60, color: Colors.grey)
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(8.0),
                                child: Image.file(
                                  startMeterImg!,
                                  fit: BoxFit.cover,
                                  height: 100,
                                  width: 100,
                                  // width: double.infinity, // Ensure full width image display
                                ),
                              )),
                    const SizedBox(height: 12),
                    TextFormField(
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                          counterText: "",
                          hintText: "Odometer",
                          isDense: true,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10))),
                      controller: odoMeterController,
                    ),
                    // const SizedBox(height: 12),
                    // Text("Enter OTP given by user", style: TextStyle(color: Colors.grey),),
                    const SizedBox(height: 12),
                    TextFormField(
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      decoration: InputDecoration(
                          counterText: "",
                          hintText: "OTP here",
                          isDense: true,
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10))),
                      controller: otpController,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ElevatedButton(
                        //   style: ElevatedButton.styleFrom(
                        //       primary: Theme.of(context)
                        //           .primaryColor),
                        //   child: Text("Back",
                        //     style: TextStyle(
                        //         color: Colors.black
                        //     ),),
                        //   onPressed: () async{
                        //     // setState((){
                        //     //   acceptStatus = false;
                        //     // });
                        //    Navigator.pop(context);
                        //   },
                        // ),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: AppTheme.secondaryColor,
                          ),
                          child: Text(
                            "Submit",
                            style: TextStyle(color: Colors.white),
                          ),
                          onPressed: () async {
                            final enteredOtp = otpController.text.trim();
                            final correctOtp =
                                widget.model.otp?.toString() ?? '';
                            if (enteredOtp.isEmpty) {
                              Fluttertoast.showToast(
                                  msg: "Please enter 4 digit OTP");
                              return;
                            }
                            if (enteredOtp.length < 4) {
                              Fluttertoast.showToast(
                                  msg: "Please enter 4 digit OTP");
                              return;
                            }
                            if (correctOtp.isNotEmpty &&
                                enteredOtp != correctOtp) {
                              Fluttertoast.showToast(msg: "Wrong OTP");
                              return;
                            }
                            if (odoMeterController.text.isEmpty) {
                              Fluttertoast.showToast(
                                  msg: "Odometer reading is required");
                              return;
                            }
                            Navigator.pop(context);
                            setState(() {
                              // acceptStatus = true;
                            });
                            _updateOdometer(startMeterImg, 'start_meter').then(
                                (value) => startRideOtp(bookingId, status1));
                          },
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ));
          },
        );
      },
    );
    // showDialog(
    //     context: context,
    //     barrierDismissible: false,
    //     builder: (BuildContext context) {
    //       return Padding(
    //         padding: const EdgeInsets.only(top: 200.0),
    //         child: Dialog(
    //           shape: RoundedRectangleBorder(
    //               borderRadius: BorderRadius.circular(15)),
    //           // title: Text("Start Ride"),
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.center,
    //             mainAxisAlignment: MainAxisAlignment.center,
    //             children: [
    //               Text(
    //                 "Start Ride",
    //                 style: TextStyle(
    //                   fontSize: 24,
    //                 ),
    //               ),
    //               const SizedBox(
    //                 height: 15,
    //               ),
    //               Text("Enter OTP given by user"),
    //               Padding(
    //                 padding: const EdgeInsets.only(
    //                     top: 15, bottom: 15, left: 15.0, right: 15),
    //                 child: TextFormField(
    //                   keyboardType: TextInputType.number,
    //                   maxLength: 6,
    //                   decoration: InputDecoration(
    //                       counterText: "",
    //                       hintText: "OTP here",
    //                       border: OutlineInputBorder(
    //                           borderRadius: BorderRadius.circular(10))),
    //                   controller: otpController,
    //                 ),
    //               ),
    //               Padding(
    //                 padding: const EdgeInsets.only(left: 15.0, right: 15),
    //                 child: Row(
    //                   mainAxisAlignment: MainAxisAlignment.center,
    //                   children: [
    //                     // ElevatedButton(
    //                     //   style: ElevatedButton.styleFrom(
    //                     //       primary: Theme.of(context)
    //                     //           .primaryColor),
    //                     //   child: Text("Back",
    //                     //     style: TextStyle(
    //                     //         color: Colors.black
    //                     //     ),),
    //                     //   onPressed: () async{
    //                     //     // setState((){
    //                     //     //   acceptStatus = false;
    //                     //     // });
    //                     //    Navigator.pop(context);
    //                     //   },
    //                     // ),
    //                     ElevatedButton(
    //                       style: ElevatedButton.styleFrom(
    //                           backgroundColor: Theme.of(context).primaryColor),
    //                       child: Text(
    //                         "Submit",
    //                         style: TextStyle(color: Colors.black),
    //                       ),
    //                       onPressed: () async {
    //                         if (otpController.text.isNotEmpty &&
    //                             otpController.text.length >= 4) {
    //                           Navigator.pop(context);
    //                           setState(() {
    //                             acceptStatus = true;
    //                           });
    //                           startRideOtp(bookingId, status1);
    //                         } else {
    //                           setState(() {
    //                             acceptStatus = false;
    //                           });
    //                           Fluttertoast.showToast(msg: "OTP is required");
    //                         }
    //                       },
    //                     ),
    //                   ],
    //                 ),
    //               )
    //             ],
    //           ),
    //           // actions: <Widget>[
    //           //   ElevatedButton(
    //           //     style: ElevatedButton.styleFrom(
    //           //         primary: Theme.of(context)
    //           //             .primaryColor
    //           //     ),
    //           //     child: Text("Submit"),
    //           //     onPressed: () async{
    //           //       startRideOtp(bookingId, status1);
    //           //     },
    //           //   ),
    //           //
    //           // ],
    //         ),
    //       );
    //     });
    //
  }

  final _formKey = GlobalKey<FormState>();

  completeRide(String bookingId, status1) async {
    otpController.text = "";
    showDialog(
      context: context,
      // barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
                child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Container(
                  margin: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20))),
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Complete Ride",
                        style: TextStyle(
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                          onTap: () async {
                            final ImagePicker _picker = ImagePicker();
                            final XFile? pickedFile = await _picker.pickImage(
                              source: ImageSource.camera,
                            );
                            if (pickedFile != null) {
                              setState(() {
                                endMeterImg = File(pickedFile.path);
                              });
                            }
                          },
                          child: endMeterImg == null
                              ? Icon(Icons.camera_alt_outlined,
                                  size: 40, color: Colors.grey)
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(8.0),
                                  child: Image.file(
                                    endMeterImg!,
                                    fit: BoxFit.cover,
                                    height: 100,
                                    width: 100,
                                    // width: double.infinity, // Ensure full width image display
                                  ),
                                )),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter odometer';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          counterText: "",
                          hintText: "Odometer",
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        controller: odoMeterController,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter otp';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                            counterText: "",
                            hintText: "OTP here",
                            isDense: true,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10))),
                        controller: otpController,
                      ),
                      const SizedBox(height: 8),
                      widget.model.isParking == "1"
                          ? TextFormField(
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter parking charge';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                hintText: "Parking Charge",
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              controller: parkingController,
                            )
                          : SizedBox(),
                      const SizedBox(height: 8),
                      widget.model.tollTax == "1"
                          ? TextFormField(
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter toll tax';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                hintText: "Toll tax",
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              controller: tolltaxController,
                            )
                          : SizedBox(),
                      const SizedBox(height: 8),
                      TextFormField(
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter railway/airport charge';
                          }
                          return null;
                        },
                        decoration: InputDecoration(
                          counterText: "",
                          hintText: "Railway/Airport Entry Charge",
                          isDense: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        controller: railwayController,
                      ),
                      const SizedBox(height: 8),
                      widget.model.isNightCharge == "1"
                          ? TextFormField(
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Night charge';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                hintText: "Night Charge",
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              controller: nightChargeController,
                            )
                          : SizedBox(),
                      const SizedBox(height: 8),
                      widget.model.isStateTax == "1"
                          ? TextFormField(
                              keyboardType: TextInputType.number,
                              maxLength: 4,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'State charge';
                                }
                                return null;
                              },
                              decoration: InputDecoration(
                                counterText: "",
                                hintText: "State Charge",
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              controller: stateChargeController,
                            )
                          : SizedBox(),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // ElevatedButton(
                          //   style: ElevatedButton.styleFrom(
                          //       primary: Theme.of(context)
                          //           .primaryColor),
                          //   child: Text("Back",
                          //     style: TextStyle(
                          //         color: Colors.black
                          //     ),),
                          //   onPressed: () async{
                          //     // setState((){
                          //     //   acceptStatus = false;
                          //     // });
                          //    Navigator.pop(context);
                          //   },
                          // ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: AppTheme.secondaryColor,
                            ),
                            child: Text(
                              "Submit",
                              style: TextStyle(color: Colors.white),
                            ),
                            onPressed: () async {
                              final enteredOtp = otpController.text.trim();
                              final correctOtp =
                                  widget.model.otp?.toString() ?? '';
                              if (enteredOtp.isEmpty) {
                                Fluttertoast.showToast(msg: "OTP is required");
                                return;
                              }
                              if (enteredOtp.length < 4) {
                                Fluttertoast.showToast(
                                    msg: "Please enter 4 digit OTP");
                                return;
                              }
                              if (correctOtp.isNotEmpty &&
                                  enteredOtp != correctOtp) {
                                Fluttertoast.showToast(msg: "Wrong OTP");
                                return;
                              }
                              if (_formKey.currentState!.validate()) {
                                Navigator.pop(context);
                                setState(() {
                                  acceptStatus = true;
                                });

                                ///update odometer api here
                                _updateOdometer(endMeterImg, "end_meter").then(
                                    (value) =>
                                        bookingStatus(bookingId, status1));
                              }
                            },
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ));
          },
        );
      },
    );
    // showDialog(
    //     context: context,
    //     // barrierDismissible: false,
    //     builder: (BuildContext context) {
    //       return Dialog(
    //         child: Container(
    //           margin: EdgeInsets.all(16),
    //           height: 240,
    //           decoration: BoxDecoration(
    //               borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))
    //           ),
    //           width: double.infinity,
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             mainAxisAlignment: MainAxisAlignment.center,
    //             children: [
    //               Text(
    //                 "Complete Ride",
    //                 style: TextStyle(
    //                   fontSize: 20,
    //                 ),
    //               ),
    //               const SizedBox(height: 4),
    //               Text("Enter OTP given by user", style: TextStyle(color: Colors.grey)),
    //               const SizedBox(height: 12),
    //               TextFormField(
    //                 keyboardType: TextInputType.number,
    //                 maxLength: 6,
    //                 decoration: InputDecoration(
    //                     counterText: "",
    //                     hintText: "OTP here",
    //                     isDense: true,
    //                     border: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(10),),),
    //                 controller: otpController,
    //               ),
    //               const SizedBox(height: 20),
    //               Row(
    //                 mainAxisAlignment: MainAxisAlignment.center,
    //                 children: [
    //                   // ElevatedButton(
    //                   //   style: ElevatedButton.styleFrom(
    //                   //       primary: Theme.of(context)
    //                   //           .primaryColor),
    //                   //   child: Text("Back",
    //                   //     style: TextStyle(
    //                   //         color: Colors.black
    //                   //     ),),
    //                   //   onPressed: () async{
    //                   //     // setState((){
    //                   //     //   acceptStatus = false;
    //                   //     // });
    //                   //    Navigator.pop(context);
    //                   //   },
    //                   // ),
    //
    //                   ElevatedButton(
    //                     style: ElevatedButton.styleFrom(
    //                       elevation: 0,
    //                       backgroundColor: AppTheme.secondaryColor),
    //                     child: Text(
    //                       "Submit",
    //                       style: TextStyle(color: Colors.white),
    //                     ),
    //                     onPressed: () async {
    //                                             if (otpController.text.isNotEmpty &&
    //                                                   otpController.text.length >= 4) {
    //                                                 Navigator.pop(context);
    //                                                 setState(() {
    //                                                   acceptStatus = false;
    //                                                 });
    //                                                 bookingStatus(bookingId, status1);
    //                                               } else {
    //                                                 setState(() {
    //                                                   acceptStatus = false;
    //                                                 });
    //                                                 Fluttertoast.showToast(msg: "OTP is required");
    //                                                 Navigator.pop(context);
    //                                               }
    //                     },
    //                   ),
    //                 ],
    //               )
    //             ],
    //           ),
    //         ),
    //       );
    //     });
  }

  cancelStatus(String bookingId, status1) async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        data = {
          "type": "schedule_booking",
          "driver_id": curUserId,
          "accept_reject": "5",
          "booking_id": bookingId,
          "reason": reasonList[indexReason].reason,
        };
        print("cancel_ride Ride ==== $data");
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl1 + "payment/cancel_ride_user_driver"), data);
        print(response);
        print(response);
        setState(() {
          acceptStatus = false;
        });
        bool status = true;
        String msg = response['message'];
        setSnackbar(msg, context);
        if (response['status']) {
          Navigator.pop(context);
          Navigator.pop(context, true);
        } else {}
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  Future<void> _updateOdometer(File? Img, String imgType) async {
    ///MultiPart request
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      setState(() {
        saveStatus = false;
      });
      try {
        var request = http.MultipartRequest(
          'POST',
          Uri.parse(
              "https://developmentalphawizz.com/eco_rider/api/payment/update_booking_status_images"),
        );
        Map<String, String> headers = {
          "token": App.localStorage.getString("token").toString(),
          "Content-type": "multipart/form-data"
        };
        request.headers.addAll(headers);
        request.fields.addAll({
          // "user_id": curUserId.toString(),
          'booking_id': (widget.model.bookingId).toString(),
          'text': odoMeterController.text.toString(),
          'type': imgType.toString(),
        });
        if (Img != null)
          request.files.add(
            http.MultipartFile(
              'image',
              Img.readAsBytes().asStream(),
              Img.lengthSync(),
              filename: path.basename(Img.path),
              contentType: MediaType('image', 'jpeg'),
            ),
          );
        // if (vehicleFront != null)
        //   request.files.add(
        //     http.MultipartFile(
        //       'vehicle_front',
        //       vehicleFront!.readAsBytes().asStream(),
        //       vehicleFront!.lengthSync(),
        //       filename: path.basename(vehicleFront!.path),
        //       contentType: MediaType('image', 'jpeg'),
        //     ),
        //   );
        // if (vehicleBack != null)
        //   request.files.add(
        //     http.MultipartFile(
        //       'vehicle_back',
        //       vehicleBack!.readAsBytes().asStream(),
        //       vehicleBack!.lengthSync(),
        //       filename: path.basename(vehicleBack!.path),
        //       contentType: MediaType('image', 'jpeg'),
        //     ),
        //   );
        // if (vehicleImg != null)
        //   request.files.add(
        //     http.MultipartFile(
        //       'vehicle',
        //       vehicleImg!.readAsBytes().asStream(),
        //       vehicleImg!.lengthSync(),
        //       filename: path.basename(vehicleImg!.path),
        //       contentType: MediaType('image', 'jpeg'),
        //     ),
        //   );
        print("odo meter: " + request.toString());
        http.StreamedResponse res = await request.send();
        print("This is response:" + res.toString());
        // setState(() {
        //   loading = false;
        // });
        print("${res.statusCode}");
        if (res.statusCode == 200) {
          final respStr = await res.stream.bytesToString();
          print("This is response:" + respStr.toString());
          Map data = jsonDecode(respStr.toString());

          if (data['status']) {
            //  Map info = data['data'];
            setSnackbar(data['message'].toString(), context);
            // Navigator.pushAndRemoveUntil(
            //     context,
            //     MaterialPageRoute(builder: (context) => LoginPage()),
            //         (route) => false);
          } else {
            setSnackbar(data['message'].toString(), context);
          }
        }
        odoMeterController.clear();
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
        // setState(() {
        //   loading = true;
        // });
      }
    } else {
      setSnackbar("No Internet Connection", context);
      // setState(() {
      //   loading = true;
      // });
    }
  }

  updatebookingStatus(String bookingId, String driverStatus) async {
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      setState(() {
        saveStatus = false;
      });
      try {
        Map data;
        data = {"booking_id": bookingId, "driver_status": driverStatus};

        print("COMPLETE RIDE === $data");
        // return;
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl1 + "payment/update_driver_booking_status"), data);
        print(response);
        print(response);
        setState(() {
          acceptStatus = false;
        });
        bool status = true;
        String msg = response['message'];
        UI.setSnackBar(msg, context);
        if (response['status']) {
          setState(() {
            saveStatus = true;
          });
          getBookingDetail();
          // Navigator.pop(context, true);
          // showDialog(
          //     context: context,
          //     builder: (context) => CompleteRideDialog(widget.model));
          // Navigator.push(context, MaterialPageRoute(builder: (context) => MyRidesPage(selected: true)));
        } else {}
      } on TimeoutException catch (_) {
        setState(() {
          saveStatus = true;
        });
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setState(() {
        saveStatus = true;
      });
      setSnackbar("No Internet Connection", context);
    }
  }

  remainAmountPopup() async {
    showDialog(
      context: context,
      // barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              child: Container(
                margin: EdgeInsets.all(16),
                height: 250,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20))),
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Row(
                    //   mainAxisAlignment:
                    //   MainAxisAlignment.spaceAround,
                    //   children: [
                    //     text("Remaining Amount : ",
                    //         fontSize: 10.sp,
                    //         fontFamily: fontMedium,
                    //         textColor: Colors.black),
                    //     text("₹${(double.parse(widget.model.finalTotal.toString()) - double.parse(widget.model.paidAmount.toString())).toStringAsFixed(2)}",
                    //         fontSize: 10.sp,
                    //         fontFamily: fontMedium,
                    //         textColor: Colors.black),
                    //   ],
                    // ),

                    const SizedBox(height: 5),

                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).primaryColor),
                          child: Text(
                            "Submit",
                            style: TextStyle(color: Colors.white),
                          ),
                          onPressed: () async {
                            if (parkingController.text.isEmpty) {
                              Fluttertoast.showToast(
                                  msg: "Please Fill Parking Charge");
                            } else if (tolltaxController.text.isEmpty) {
                              Fluttertoast.showToast(
                                  msg: "Please Fill Toll Tax");
                            } else if (railwayController.text.isEmpty) {
                              Fluttertoast.showToast(
                                  msg:
                                      "Please Fill railway/Airport Entry Charge");
                            } else {
                              Navigator.pop(context);
                            }
                            // setState((){
                            //   acceptStatus = false;
                            // });

                            // Navigator.push(context, MaterialPageRoute(builder: (context) => ,));
                          },
                        ),
                      ],
                    )
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    // showDialog(
    //     context: context,
    //     // barrierDismissible: false,
    //     builder: (BuildContext context) {
    //       return Dialog(
    //         child: Container(
    //           margin: EdgeInsets.all(16),
    //           height: 240,
    //           decoration: BoxDecoration(
    //               borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))
    //           ),
    //           width: double.infinity,
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             mainAxisAlignment: MainAxisAlignment.center,
    //             children: [
    //               Text(
    //                 "Complete Ride",
    //                 style: TextStyle(
    //                   fontSize: 20,
    //                 ),
    //               ),
    //               const SizedBox(height: 4),
    //               Text("Enter OTP given by user", style: TextStyle(color: Colors.grey)),
    //               const SizedBox(height: 12),
    //               TextFormField(
    //                 keyboardType: TextInputType.number,
    //                 maxLength: 6,
    //                 decoration: InputDecoration(
    //                     counterText: "",
    //                     hintText: "OTP here",
    //                     isDense: true,
    //                     border: OutlineInputBorder(
    //                         borderRadius: BorderRadius.circular(10),),),
    //                 controller: otpController,
    //               ),
    //               const SizedBox(height: 20),
    //               Row(
    //                 mainAxisAlignment: MainAxisAlignment.center,
    //                 children: [
    //                   // ElevatedButton(
    //                   //   style: ElevatedButton.styleFrom(
    //                   //       primary: Theme.of(context)
    //                   //           .primaryColor),
    //                   //   child: Text("Back",
    //                   //     style: TextStyle(
    //                   //         color: Colors.black
    //                   //     ),),
    //                   //   onPressed: () async{
    //                   //     // setState((){
    //                   //     //   acceptStatus = false;
    //                   //     // });
    //                   //    Navigator.pop(context);
    //                   //   },
    //                   // ),
    //
    //                   ElevatedButton(
    //                     style: ElevatedButton.styleFrom(
    //                       elevation: 0,
    //                       backgroundColor: AppTheme.secondaryColor),
    //                     child: Text(
    //                       "Submit",
    //                       style: TextStyle(color: Colors.white),
    //                     ),
    //                     onPressed: () async {
    //                                             if (otpController.text.isNotEmpty &&
    //                                                   otpController.text.length >= 4) {
    //                                                 Navigator.pop(context);
    //                                                 setState(() {
    //                                                   acceptStatus = false;
    //                                                 });
    //                                                 bookingStatus(bookingId, status1);
    //                                               } else {
    //                                                 setState(() {
    //                                                   acceptStatus = false;
    //                                                 });
    //                                                 Fluttertoast.showToast(msg: "OTP is required");
    //                                                 Navigator.pop(context);
    //                                               }
    //                     },
    //                   ),
    //                 ],
    //               )
    //             ],
    //           ),
    //         ),
    //       );
    //     });
  }

  List<ReasonModel> reasonList = [];

  getReason() async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data;
        data = {
          "type": "Driver",
        };
        print("cancel_ride Reason ==== $data");
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl1 + "payment/cancel_ride_reason"), data);
        print(response);
        print(response);
        setState(() {
          acceptStatus = false;
        });
        bool status = true;
        String msg = response['message'];
        setSnackbar(msg, context);
        if (response['status']) {
          for (var v in response['data']) {
            setState(() {
              reasonList.add(new ReasonModel.fromJson(v));
            });
          }
        } else {}
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    print("alsdfajklfjakfsd ${widget.complete}");
    getBookingDetail();
    WidgetsBinding.instance.addObserver(this);
    PushNotificationService pushNotificationService =
        new PushNotificationService(
            context: context,
            onResult: (result) {
              widget.updateIndex++;
              print("result" + result);
              if (result == "update") {
                setState(() {
                  saveStatus = false;
                });
                getCurrentInfo();
              } else if (result == "cancelled") {
                setState(() {
                  saveStatus = false;
                });
                getCurrentInfo();
              }
            });
    pushNotificationService.initialise();
    if (widget.check != null) {
      showMore = !showMore;
    } else {
      getReason();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant RideInfoNew oldWidget) {
    // TODO: implement didUpdateWidget
    super.didUpdateWidget(oldWidget);
    if (oldWidget.updateIndex != widget.updateIndex) {
      getCurrentInfo();
    }
  }

  bool background = false;

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   switch (state) {
  //     case AppLifecycleState.resumed:
  //       if (background) {
  //         background = false;
  //         getCurrentInfo();
  //         print("app in resumed from background");
  //       }
  //       //you can add your codes here
  //       break;
  //     case AppLifecycleState.inactive:
  //       background = true;
  //       print("app is in inactive state");
  //       break;
  //     case AppLifecycleState.paused:
  //       background = true;
  //       print("app is in paused state");
  //       break;
  //     case AppLifecycleState.detached:
  //       background = true;
  //       print("app has been removed");
  //       break;
  //     case AppLifecycleState.hidden:
  //       background = true;
  //       print("app has been hidden");
  //       // TODO: Handle this case.
  //       break;
  //   }
  // }

  bool saveStatus = true;

  getCurrentInfo() async {
    try {
      Map params = {
        "driver_id": curUserId,
      };
      print("GET DRIVER BOOKING RIDE ====== $params");
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Payment/get_driver_booking_ride"), params);
      if (mounted)
        setState(() {
          saveStatus = true;
        });
      if (response['status']) {
        var v = response["data"][0];
        if (mounted)
          setState(() {
            widget.model = MyRideModel.fromJson(v);
          });
      } else {
        if (mounted) {
          setState(() {
            condition = true;
          });
          Navigator.pop(context, true);
        }
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  SingleRideModel? detailModel;
  getSingleBooking() async {
    setState(() {
      saveStatus = false;
    });
    try {
      var headers = {'Cookie': 'ci_session=o939pk13gr3sn6bipbs6bb6grm09jg8g'};
      var request = http.MultipartRequest(
          'POST', Uri.parse(baseUrl1 + "payment/get_single_booking"));
      request.fields.addAll({
        "booking_id": widget.model.bookingId.toString(),
      });

      request.headers.addAll(headers);

      print("GET SINGLE BOOKING DETAILS ====== $request");

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        setState(() {
          saveStatus = true;
        });
        // print(await response.stream.bytesToString());
        final str = await response.stream.bytesToString();
        print("SINGLE BOOKING DETAILS RESPONSE ====== $str");
        setState(() {
          detailModel = SingleRideModel.fromJson(json.decode(str));
          print('$imagePath');
        });
      } else {
        return null;
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  getBookingDetail() async {
    setState(() {
      saveStatus = false;
    });
    try {
      Map params = {
        "driver_id": curUserId,
        "booking_id": widget.model.bookingId,
      };
      print("GET BOOKING DETAILS ====== $params");
      Map response = await apiBase.postAPICall(
          Uri.parse(baseUrl1 + "Payment/get_all_complete_single"), params);
      if (mounted)
        setState(() {
          saveStatus = true;
        });
      if (response['status']) {
        var v = response["data"][0];
        if (mounted)
          setState(() {
            widget.model = MyRideModel.fromJson(v);
          });
      } else {
        if (mounted) {
          setState(() {
            condition = true;
          });
          Navigator.pop(context, true);
        }
      }
    } on TimeoutException catch (_) {
      setSnackbar("Something Went Wrong", context);
      setState(() {
        saveStatus = true;
      });
    }
  }

  bool showMore = true;
  int indexReason = 0;
  PersistentBottomSheetController? persistentBottomSheetController1;
  GlobalKey<ScaffoldState> scaffoldKey = new GlobalKey<ScaffoldState>();

  showBottom1() async {
    persistentBottomSheetController1 =
        await scaffoldKey.currentState!.showBottomSheet((context) {
      return Container(
        decoration:
            boxDecoration(radius: 0, showShadow: true, color: Colors.white),
        padding: EdgeInsets.all(getWidth(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            boxHeight(20),
            text("Select Reason",
                textColor: MyColorName.colorTextPrimary,
                fontSize: 16.sp,
                fontFamily: fontBold),
            boxHeight(20),
            reasonList.length > 0
                ? Container(
                    child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: reasonList.length,
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () {
                              persistentBottomSheetController1!.setState!(() {
                                indexReason = index;
                              });
                              // Navigator.pop(context);
                            },
                            child: Container(
                              color: indexReason == index
                                  ? MyColorName.primaryLite.withOpacity(0.2)
                                  : Colors.white,
                              padding: EdgeInsets.all(getWidth(10)),
                              child: text(reasonList[index].reason.toString(),
                                  textColor: MyColorName.colorTextPrimary,
                                  fontSize: 16.sp,
                                  fontFamily: fontMedium,
                                  isLongText: true),
                            ),
                          );
                        }),
                  )
                : SizedBox(),
            boxHeight(20),
            Row(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: !acceptStatus
                      ? Container(
                          width: 35.w,
                          height: 5.h,
                          margin: EdgeInsets.all(getWidth(14)),
                          decoration: boxDecoration(
                              radius: 5,
                              bgColor: Theme.of(context).primaryColor),
                          child: Center(
                              child: text("Back",
                                  fontFamily: fontMedium,
                                  fontSize: 16.sp,
                                  isCentered: true,
                                  textColor: Colors.white)),
                        )
                      : CircularProgressIndicator(),
                ),
                boxWidth(10),
                InkWell(
                  onTap: () {
                    persistentBottomSheetController1!.setState!(() {
                      acceptStatus = true;
                    });
                    cancelStatus(widget.model.bookingId!, "5");
                  },
                  child: !acceptStatus
                      ? Container(
                          width: 35.w,
                          height: 5.h,
                          margin: EdgeInsets.all(getWidth(14)),
                          decoration: boxDecoration(
                              radius: 5,
                              bgColor: Theme.of(context).primaryColor),
                          child: Center(
                              child: text("Continue",
                                  fontFamily: fontMedium,
                                  fontSize: 16.sp,
                                  isCentered: true,
                                  textColor: Colors.white)),
                        )
                      : CircularProgressIndicator(),
                ),
              ],
            ),
            boxHeight(40),
          ],
        ),
      );
    });
  }

  File? _image;

  Future<void> _getImageFromCamera() async {
    // Using ImagePickerGalleryCamera to capture from camera
    // final pickedFile = await ImagePickerGC.pickImage(
    //   context: context,
    //   source: ImgSource.Camera, // Camera source
    //   cameraIcon: Icon(Icons.camera_alt), // Camera icon customization
    // );

    // if (pickedFile != null) {
    //   setState(() {
    //     _image = File(pickedFile.path);
    //   });
    // showDialog(
    //     context: context,
    //     barrierDismissible: false,
    //     builder: (_) => selfieDialog()
    // );
    // }
    // showDialog(
    //   context: context,
    //   builder: (_) => SelfieDialog(), // To re-open the dialog with updated image
    // );
  }

  selfieDialog() {
    return AlertDialog(
      title: Text('Capture Selfie'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Would you like to take a selfie?'),
          SizedBox(height: 20),
          _image != null
              ? Image.file(_image!, height: 120, width: 120, fit: BoxFit.cover)
              : Icon(Icons.camera_alt, size: 80, color: Colors.grey),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            _getImageFromCamera();
          },
          child: Text('Take Selfie'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text('Cancel'),
        ),
      ],
    );
  }

  bool isGarage = false;

  @override
  Widget build(BuildContext context) {
    print(
        "USER IMAGE====== $imagePath${widget.model.userImage.toString().split("/").last}");
    print("USER IMAGE====== ${widget.model.vehicleImage}");
    var theme = Theme.of(context);
    return SafeArea(
        child: WillPopScope(
      onWillPop: onWill,
      child: RefreshIndicator(
        onRefresh: () async {
          await getBookingDetail();
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Colors.white,
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              icon: Icon(
                Icons.arrow_back,
                color: Colors.white,
              ),
            ),
            backgroundColor: AppTheme.primaryColor,
            centerTitle: true,
            title: Text(
              "Ride Details",
              style: theme.textTheme.headlineSmall!
                  .copyWith(color: Colors.white, fontSize: 18),
            ),
          ),
          body: saveStatus
              ? Container(
                  color: Colors.white,
                  height: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: widget.check != null
                            ? MainAxisSize.max
                            : MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          SizedBox(height: 20),
                          Container(
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                    width: 1, color: Colors.grey.shade300)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(12.0),
                                  child: Row(
                                    children: [
                                      ///image
                                      // Padding(
                                      //   padding: const EdgeInsets.all(10.0),
                                      //   child: ClipRRect(
                                      //     borderRadius:
                                      //     BorderRadius.circular(8),
                                      //     child: Container(
                                      //         height: getWidth(80),
                                      //         width: getWidth(80),
                                      //         decoration: boxDecoration(
                                      //             radius: 10,
                                      //             color: Colors.grey),
                                      //         child: Image.network(
                                      //           imagePath +
                                      //               rideList[index]
                                      //                   .userImage
                                      //                   .toString(),
                                      //           height: getWidth(80),
                                      //           width: getWidth(80),
                                      //         )),
                                      //   ),
                                      // ),
                                      Expanded(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                  getString1(widget
                                                      .model.tripType
                                                      .toString()),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleMedium!
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 16),
                                                ),
                                                ),
                                                SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                  'Trip ID-${getString1(widget.model.uneaqueId.toString())}',
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  textAlign: TextAlign.end,
                                                  style: theme
                                                      .textTheme.titleSmall,
                                                ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: 4,
                                            ),
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Card(
                                                  margin: EdgeInsets.zero,
                                                  elevation: 0,
                                                  color: Colors.grey.shade100,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            4.0),
                                                    child: Text(
                                                      '${widget.model.vehicleModel}',
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                          color: AppTheme
                                                              .primaryColor,
                                                          fontSize: 12),
                                                    ),
                                                  ),
                                                ),
                                                ),
                                                SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                  getString1(widget.model.status
                                                      .toString()),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  textAlign: TextAlign.end,
                                                  style: theme
                                                      .textTheme.titleMedium!
                                                      .copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          fontSize: 14),
                                                ),
                                                ),
                                              ],
                                            ),
                                            // SizedBox(height: 4),
                                            // widget.model.orderType ==
                                            //             null ||
                                            //         widget.model
                                            //                 .orderType ==
                                            //             'null'
                                            //     ? SizedBox()
                                            //     : Text(
                                            //         '${widget.model.orderType ?? ''}',
                                            //         textAlign:
                                            //             TextAlign.end,
                                            //         style: theme.textTheme
                                            //             .bodySmall!
                                            //             .copyWith(
                                            //           fontSize: 15,
                                            //         ),
                                            //       ),
                                            SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                  'Pick Date - ${widget.model.pickupDate} ${widget.model.pickupTime}',
                                                  maxLines: 2,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.bodySmall!
                                                      .copyWith(
                                                          color: Colors.green,
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold),
                                                ),
                                                ),
                                              ],
                                            ),

                                            widget.model.returnDate == null ||
                                                    widget.model.returnDate ==
                                                        "" ||
                                                    widget.model.returnDate ==
                                                        "false"
                                                ? SizedBox()
                                                : Text(
                                                    'Return Date - ${widget.model.returnDate}',
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: theme
                                                        .textTheme.bodySmall!
                                                        .copyWith(
                                                            color: Colors.green,
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                  ),
                                            widget.model.hours == null ||
                                                    widget.model.hours == "null"
                                                ? SizedBox()
                                                : Text(
                                                    'Hour - ${widget.model.hours}',
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: theme
                                                        .textTheme.bodySmall!
                                                        .copyWith(fontSize: 14),
                                                  ),
                                            // SizedBox(
                                            //   height: 4,
                                            // ),
                                            // Text(
                                            //     '\u{20B9} ${widget.model.finalTotal}',
                                            //     style: theme
                                            //         .textTheme.titleLarge!
                                            //         .copyWith(
                                            //         fontWeight:
                                            //         FontWeight.bold,
                                            //         color: AppTheme
                                            //             .secondaryColor)),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                // widget.model.status == 'complete'
                                //     ? SizedBox()
                                //     :
                                Column(
                                  children: [
                                    Divider(
                                      height: 0,
                                      color: Colors.grey.shade300,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8.0),
                                      child: Text(
                                        "Pickup & Drop",
                                        style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                    ListTile(
                                      minLeadingWidth: 0,
                                      leading: Icon(
                                        Icons.location_on_rounded,
                                        color: AppTheme.secondaryColor,
                                      ),
                                      title: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Pickup Location',
                                            style:
                                                TextStyle(color: Colors.grey),
                                          ),
                                          Text('${widget.model.pickupAddress}',
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                    ),
                                    widget.model.dropAddress == null ||
                                            widget.model.dropAddress == ""
                                        ? SizedBox()
                                        : ListTile(
                                            minLeadingWidth: 0,
                                            leading: Icon(
                                              Icons.location_on_rounded,
                                              color: Colors.red,
                                            ),
                                            title: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Drop Location',
                                                  style: TextStyle(
                                                      color: Colors.grey),
                                                ),
                                                Text(
                                                    '${widget.model.dropAddress}',
                                                    maxLines: 3,
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              ],
                                            ),
                                          ),
                                    SizedBox(height: 12),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Container(
                          //   height: 100,
                          //   padding: EdgeInsets.all(getWidth(10)),
                          //   decoration: BoxDecoration(
                          //     color: theme.backgroundColor,
                          //     borderRadius: BorderRadius.circular(16),
                          //   ),
                          //   child: Row(
                          //     children: [
                          //       ClipRRect(
                          //         borderRadius: BorderRadius.circular(12),
                          //         child: Container(
                          //           height: 50,
                          //           width: 50,
                          //           decoration: boxDecoration(
                          //               radius: 12, color: Colors.grey),
                          //           child: Image.network(
                          //             "$imagePath${widget.model.userImage1.toString().split("/").last}",
                          //             height: getWidth(72),
                          //             width: getWidth(72),
                          //           ),
                          //         ),
                          //       ),
                          //       SizedBox(width: 16),
                          //       Column(
                          //         crossAxisAlignment: CrossAxisAlignment.start,
                          //         children: [
                          //           Text(
                          //             widget.model.username.toString(),
                          //             style: theme.textTheme.headline6,
                          //           ),
                          //           Spacer(flex: 2),
                          //           Text(
                          //             getTranslated(context, "BOOKED_ON")!,
                          //             style: theme.textTheme.caption,
                          //           ),
                          //           Spacer(),
                          //           Text(
                          //             '${widget.model.dateAdded}',
                          //             style: theme.textTheme.bodySmall,
                          //           ),
                          //         ],
                          //       ),
                          //       Spacer(),
                          //       Column(
                          //         children: [
                          //           Text(
                          //             'Trip ID-${getString1(widget.model.bookingId.toString())}',
                          //             style: theme.textTheme.titleSmall,
                          //           ),
                          //         ],
                          //       ),
                          //     ],
                          //   ),
                          // ),
                          SizedBox(height: 12),
                          widget.model.status != 'complete' &&
                                  widget.model.userName == "Post Booking"
                              ? Container(
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                          width: 1,
                                          color: Colors.grey.shade300)),
                                  padding: EdgeInsets.all(getWidth(16)),
                                  margin: EdgeInsets.only(bottom: 12),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "User Detail",
                                            style: TextStyle(
                                                fontSize: 17,
                                                fontWeight: FontWeight.w700),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            "${widget.model.username}",
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontWeight: FontWeight.w600),
                                          ),
                                          Text("${widget.model.mobile}",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis),
                                        ],
                                      ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          launch(
                                              "tel://${widget.model.mobile}");
                                        },
                                        child: Container(
                                          width: 28.w,
                                          height: 5.h,
                                          decoration: boxDecoration(
                                              radius: 5,
                                              bgColor: AppTheme.secondaryColor),
                                          child: Center(
                                              child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.call,
                                                color: Colors.white,
                                              ),
                                              boxWidth(5),
                                              text("Call",
                                                  fontFamily: fontMedium,
                                                  fontSize: 10.sp,
                                                  isCentered: true,
                                                  textColor: Colors.white),
                                            ],
                                          )),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : SizedBox(),
                          Column(
                            children: [
                              // Container(
                              //   decoration: BoxDecoration(
                              //       color: theme.backgroundColor,
                              //       borderRadius: BorderRadius.circular(16)),
                              //   child: Column(
                              //     children: [
                              //       // ListTile(
                              //       //   title: Text(
                              //       //     getTranslated(context, "RIDE_INFO")!,
                              //       //     style: theme.textTheme.headline6!.copyWith(
                              //       //         color: theme.hintColor, fontSize: 18),
                              //       //   ),
                              //       //   trailing: Text('${widget.model.km} km',
                              //       //       style: theme.textTheme.headline6!
                              //       //           .copyWith(fontSize: 18)),
                              //       // ),
                              //       ListTile(
                              //         leading: Icon(
                              //           Icons.location_on,
                              //           color: theme.primaryColor,
                              //         ),
                              //         title: Text('${widget.model.pickupAddress}'),
                              //       ),
                              //       ListTile(
                              //         leading: Icon(
                              //           Icons.navigation,
                              //           color: theme.primaryColor,
                              //         ),
                              //         title: Text('${widget.model.dropAddress}'),
                              //       ),
                              //     ],
                              //   ),
                              // ),
                              // SizedBox(height: 12),
                              // Container(
                              //   padding: EdgeInsets.all(16),
                              //   decoration: BoxDecoration(
                              //       color: theme.backgroundColor,
                              //       borderRadius: BorderRadius.vertical(
                              //           top: Radius.circular(16))),
                              //   child: Row(
                              //     children: [
                              //       RowItem(
                              //           getTranslated(context, "PAYMENT_VIA"),
                              //           '${widget.model.transaction}',
                              //           Icons.account_balance_wallet),
                              //       // Spacer(),
                              //       RowItem(
                              //           getTranslated(context, "RIDE_FARE"),
                              //           '\u{20B9} ${widget.model.amount}',
                              //           Icons.account_balance_wallet),
                              //       // Spacer(),
                              //       RowItem(
                              //           getTranslated(context, "RIDE_TYPE"),
                              //           '${widget.model.bookingType}',
                              //           Icons.drive_eta),
                              //     ],
                              //   ),
                              // ),

                              widget.model.status == 'complete'
                                  ? Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(5),
                                          border: Border.all(
                                              width: 1,
                                              color: Colors.grey.shade300)),
                                      padding: EdgeInsets.all(getWidth(16)),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(Icons.calendar_today,
                                                  size: 18),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '${widget.model.pickupDate} at ${widget.model.pickupTime}',
                                                      maxLines: 2,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                    SizedBox(height: 4),
                                                    Text(
                                                      'Estimated Fare ₹ ${widget.model.amount}',
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          // Row(
                                          //   children: [
                                          //     const Icon(Icons.calendar_today,
                                          //         size: 18),
                                          //     const SizedBox(width: 8),
                                          //     Text(
                                          //         '${widget.model.pickupDate} at ${widget.model.pickupTime}'),
                                          //     const Spacer(),
                                          //     Text(
                                          //         'Estimated Fare ₹ ${widget.model.amount}'),
                                          //   ],
                                          // ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              const Icon(Icons.payment_outlined,
                                                  size: 18),
                                              Expanded(
                                                child: Text('  Payment Mode',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              ),
                                              Flexible(
                                                child: Text(
                                                    '${widget.model.paymentMedia}',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    textAlign: TextAlign.end),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                          Column(children: [
                                            // Total Hours
                                            if ((double.tryParse(widget
                                                            .model.duration
                                                            ?.toString() ??
                                                        '0') ??
                                                    0) !=
                                                0) ...[
                                              Row(
                                                children: [
                                                  const Expanded(
                                                      child: Text('Total Hours',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis)),
                                                  Text(
                                                      '${double.tryParse(widget.model.duration?.toString() ?? '0')?.toStringAsFixed(2) ?? '0'} hrs',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                            ],
                                            // Distance Charges
                                            if ((double.tryParse(widget.model
                                                            .distanceAmount
                                                            ?.toString() ??
                                                        '0') ??
                                                    0) !=
                                                0) ...[
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                            'Distance Charges'),
                                                  Text(
                                                      '₹${widget.model.perKmCharge ?? '0'} × ${widget.model.distanceKm ?? '0'} km',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          const TextStyle(
                                                              fontSize: 11,
                                                              color: Colors
                                                                  .grey),
                                                    ),
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                      '₹ ${widget.model.distanceAmount ?? '0'}'),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                            ],
                                            // Day Charge
                                            if ((double.tryParse(widget
                                                            .model.dayAmount
                                                            ?.toString() ??
                                                        '0') ??
                                                    0) !=
                                                0) ...[
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                            'Day Charge'),
                                                  Text(
                                                      '₹${widget.model.perHourCharge ?? '0'}/hr × ${double.tryParse(widget.model.dayHours?.toString() ?? '0')?.toStringAsFixed(2) ?? '0.00'} hrs',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style:
                                                          const TextStyle(
                                                              fontSize: 11,
                                                              color: Colors
                                                                  .grey),
                                                    ),
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                      '₹ ${double.tryParse(widget.model.dayAmount?.toString() ?? '0')?.toStringAsFixed(2) ?? '0.00'}'),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                            ],
                                            // Night Charge
                                            if ((double.tryParse(widget
                                                            .model.nightCharge
                                                            ?.toString() ??
                                                        '0') ??
                                                    0) !=
                                                0) ...[
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        const Text(
                                                            'Night Charge'),
                                                        Text(
                                                          '₹${widget.model.nightChargePerHour ?? '0'}/hr × ${widget.model.nightHours ?? '0'} hrs',
                                                          maxLines: 2,
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                          style:
                                                              const TextStyle(
                                                                  fontSize: 11,
                                                                  color: Colors
                                                                      .grey),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Text(
                                                      '₹ ${widget.model.nightCharge ?? '0'}'),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                            ],
                                            // Base Charge
                                            if ((double.tryParse(widget
                                                            .model.baseFare
                                                            ?.toString() ??
                                                        '0') ??
                                                    0) !=
                                                0) ...[
                                              Row(
                                                children: [
                                                  const Expanded(
                                                      child: Text('Base Charge',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis)),
                                                  Text(
                                                      '₹ ${widget.model.baseFare ?? '0'}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis),
                                                ],
                                              ),
                                              const SizedBox(height: 8),
                                            ],
                                            // Platform Charge
                                            if ((double.tryParse(widget.model
                                                            .admin_commision
                                                            ?.toString() ??
                                                        '0') ??
                                                    0) !=
                                                0) ...[
                                              Row(
                                                children: [
                                                  const Expanded(
                                                      child: Text(
                                                          'Admin Commission Charge',
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis)),
                                                  Text(
                                                      '₹ ${widget.model.admin_commision ?? '0'}',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis),
                                                ],
                                              ),
                                              const SizedBox(height: 8),

                                              if ((double.tryParse(widget
                                                              .model.gstAmount
                                                              ?.toString() ??
                                                          '0') ??
                                                      0) !=
                                                  0) ...[
                                                Row(
                                                  children: [
                                                    const Expanded(
                                                        child: Text(
                                                            'Admin Commission Charge',
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis)),
                                                    Text(
                                                        '₹ ${widget.model.gstAmount ?? '0'}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis),
                                                  ],
                                                ),
                                              ],
                                              const Divider(height: 1),
                                              const SizedBox(height: 8),
                                              // Total Charge
                                              Row(
                                                children: [
                                                  const Text(
                                                    'Total Charge',
                                                    style: TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.bold),
                                                  ),
                                                  const Spacer(),
                                                  Text(
                                                    '₹ ${widget.model.amount}',
                                                    style: TextStyle(
                                                        fontSize: 15,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: AppTheme
                                                            .primaryColor),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ]),
                                          const SizedBox(height: 6),
                                          const Divider(),
                                          const SizedBox(height: 5),
                                          widget.model.username == null ||
                                                  widget.model.username == ""
                                              ? SizedBox()
                                              : Container(
                                                  width: double.infinity,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      vertical: 8,
                                                      horizontal: 10),
                                                  decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      border: Border.all(
                                                          color:
                                                              Colors.black38)),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      const Text(
                                                        "User Details: ",
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .w600),
                                                      ),
                                                      Text(
                                                          "User Name: ${widget.model.username}",
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis),
                                                      Text(
                                                          "User Number: ${widget.model.userNumber}",
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis),
                                                    ],
                                                  ),
                                                ),
                                          const SizedBox(height: 5),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                children: [
                                                  const SizedBox(height: 4),
                                                  Text(
                                                      '${widget.model.vehicleModel}',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      textAlign:
                                                          TextAlign.center),
                                                ],
                                              ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                children: [
                                                  const SizedBox(height: 4),
                                                  Text(
                                                      '${widget.model.tripType}',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      textAlign:
                                                          TextAlign.center),
                                                ],
                                              ),
                                              ),
                                              Expanded(
                                                child: Column(
                                                children: [
                                                  Image.asset(
                                                    "assets/manual.png",
                                                    height: 50,
                                                    width: 50,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                      '${widget.model.manualType}',
                                                      maxLines: 2,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      textAlign:
                                                          TextAlign.center),
                                                ],
                                              ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    )
                                  : SizedBox(),

                              detailModel != null
                                  ? Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                            width: 1,
                                            color: Colors.grey.shade300),
                                      ),
                                      padding: EdgeInsets.all(getWidth(16)),
                                      margin:
                                          EdgeInsets.only(bottom: 12, top: 12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Ride Detail",
                                                style: TextStyle(
                                                    fontSize: 17,
                                                    fontWeight:
                                                        FontWeight.w700),
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                "Start Meter",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.w600),
                                              ),
                                              Text(
                                                "Reading : ${detailModel?.odhometer?[0].value ?? ''}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ),
                                              Container(
                                                height: 100,
                                                width: 150,
                                                child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: detailModel
                                                                ?.odhometer?[0]
                                                                .image ==
                                                            null
                                                        ? DottedBorder(
                                                            color: Colors.green,
                                                            // Dotted border color
                                                            strokeWidth: 2,
                                                            dashPattern: [8, 4],
                                                            // Dotted pattern
                                                            borderType:
                                                                BorderType
                                                                    .RRect,
                                                            radius: const Radius
                                                                .circular(8),
                                                            child: Container(
                                                              height: 100,
                                                              color: Colors
                                                                  .green
                                                                  .shade50,
                                                              alignment:
                                                                  Alignment
                                                                      .center,
                                                              child: Text(
                                                                "Odometer",
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        18,
                                                                    color: Colors
                                                                        .green),
                                                              ),
                                                            ),
                                                          )
                                                        : Image.network(
                                                            imgUrl +
                                                                "${detailModel?.odhometer?[0].image}",
                                                            height: 100,
                                                            width: 150,
                                                            fit: BoxFit.fill,
                                                            colorBlendMode:
                                                                profileStatus ==
                                                                        "0"
                                                                    ? BlendMode
                                                                        .hardLight
                                                                    : BlendMode
                                                                        .color,
                                                            color: profileStatus ==
                                                                    "0"
                                                                ? Colors.white
                                                                    .withOpacity(
                                                                        0.4)
                                                                : Colors
                                                                    .transparent,
                                                          )),
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                "End Meter",
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.w600),
                                              ),
                                              Text(
                                                "Reading : ${detailModel?.odhometer?[1].value ?? ''}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ),
                                              Container(
                                                height: 100,
                                                width: 150,
                                                child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    child: detailModel
                                                                ?.odhometer?[1]
                                                                .image ==
                                                            null
                                                        ? DottedBorder(
                                                            color: Colors.green,
                                                            // Dotted border color
                                                            strokeWidth: 2,
                                                            dashPattern: [8, 4],
                                                            // Dotted pattern
                                                            borderType:
                                                                BorderType
                                                                    .RRect,
                                                            radius: const Radius
                                                                .circular(8),
                                                            child: Container(
                                                              height: 100,
                                                              color: Colors
                                                                  .green
                                                                  .shade50,
                                                              alignment:
                                                                  Alignment
                                                                      .center,
                                                              child: Text(
                                                                "Odometer",
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                style: const TextStyle(
                                                                    fontSize:
                                                                        18,
                                                                    color: Colors
                                                                        .green),
                                                              ),
                                                            ),
                                                          )
                                                        : Image.network(
                                                            imgUrl +
                                                                "${detailModel?.odhometer?[1].image}",
                                                            height: 100,
                                                            width: 150,
                                                            fit: BoxFit.fill,
                                                            colorBlendMode:
                                                                profileStatus ==
                                                                        "0"
                                                                    ? BlendMode
                                                                        .hardLight
                                                                    : BlendMode
                                                                        .color,
                                                            color: profileStatus ==
                                                                    "0"
                                                                ? Colors.white
                                                                    .withOpacity(
                                                                        0.4)
                                                                : Colors
                                                                    .transparent,
                                                          )),
                                              ),
                                            ],
                                      ),
                                    )
                                  : SizedBox()
                            ],
                          ),
                          // Spacer(),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                )
              : Center(
                  child: CircularProgressIndicator(),
                ),
          // bottomNavigationBar: /*!widget.complete &&*/
          //     widget.model.driverStatus != "4" &&
          //             widget.model.status != "Cancelled" &&
          //             widget.model.driverStatus != "0"
          //         ? Padding(
          //             padding: const EdgeInsets.only(
          //                 right: 16.0, left: 16, bottom: 16),
          //             child: InkWell(
          //                 onTap: () async {
          //                   /*setState(() {acceptStatus = true;});*/
          //                   if (widget.model.acceptReject == "0"
          //                       // widget.model.status == "accept"
          //                       ) {
          //                     /*setState(() {widget.model.acceptReject="6";});*/
          //                     // showDialog(context: context, builder: (context) => selfieDialog());
          //                     if (widget.model.driverStatus == '0') {
          //                       fromGarage = await Navigator.push(
          //                         context,
          //                         MaterialPageRoute(
          //                           builder: (context) => StartGarageScreen(
          //                               bookingId: widget.model.bookingId,
          //                               garage: isGarage),
          //                         ),
          //                       );
          //                       if (fromGarage) {
          //                         setState(() {
          //                           getBookingDetail();
          //                         });
          //                       }
          //                     } else if (widget.model.driverStatus == '1') {
          //                       updatebookingStatus(
          //                           widget.model.bookingId!, '2');
          //                     } else if (widget.model.driverStatus == '2') {
          //                       startRide(widget.model.bookingId!, "6");
          //                     }
          //                   } else {
          //                     print("complete");
          //                     completeRide(widget.model.bookingId!, "3");
          //                   }
          //                 },
          //                 child: Container(
          //                     height: 6.h,
          //                     decoration: boxDecoration(
          //                         radius: 5,
          //                         bgColor: AppTheme.secondaryColor),
          //                     child: Center(
          //                         child: !acceptStatus
          //                             ? Row(
          //                                 mainAxisAlignment:
          //                                     MainAxisAlignment.center,
          //                                 children: [
          //                                   // Icon(
          //                                   //   Icons.check,
          //                                   //   color: Colors
          //                                   //       .white,
          //                                   // ),
          //                                   // boxWidth(5),
          //                                   text(
          //                                       widget.model.driverStatus ==
          //                                               "0"
          //                                           ? "Start from garage"
          //                                           : isGarage &&
          //                                                   widget.model
          //                                                           .driverStatus ==
          //                                                       "1"
          //                                               ? "Reached Location"
          //                                               : widget.model
          //                                                           .driverStatus ==
          //                                                       "2"
          //                                                   ? "Start ride"
          //                                                   : "Complete ride",
          //                                       fontFamily: fontMedium,
          //                                       fontSize: 12.sp,
          //                                       isCentered: true,
          //                                       textColor: Colors.white),
          //                                 ],
          //                               )
          //                             : CircularProgressIndicator()))),
          //           )
          //         : SizedBox()),
        ),
      ),
    ));
  }

  getDifference() {
    String date = widget.model.pickupDate.toString();
    DateTime temp = DateTime.parse(date);
    print(temp);
    print(date);
    if (temp.day == DateTime.now().day) {
      String time = widget.model.pickupTime.toString().split(" ")[0];
      int i = 0;
      if (widget.model.pickupTime.toString().split(" ").length > 1 &&
          widget.model.pickupTime.toString().split(" ")[1].toLowerCase() ==
              "pm") {
        i = 12;
      }
      print(time);
      if (time != "") {
        DateTime temp = DateTime(
            DateTime.now().year,
            DateTime.now().month,
            DateTime.now().day,
            int.parse(time.split(":")[0]) + i,
            int.parse(time.split(":")[1]));
        print("check" + temp.difference(DateTime.now()).inMinutes.toString());
        print(temp);
        print(DateTime.now());
        print(1 > temp.difference(DateTime.now()).inMinutes);
        return 1 > temp.difference(DateTime.now()).inMinutes;
      } else {
        return true;
      }
    } else {
      print(false);
      return false;
    }
  }
}
