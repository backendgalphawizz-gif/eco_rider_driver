import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';
import 'package:pristine_andaman_driver/BookRide/complete_ride_dialog.dart';
import 'package:pristine_andaman_driver/Components/row_item.dart';
import 'package:pristine_andaman_driver/Model/my_ride_model.dart';
import 'package:pristine_andaman_driver/Model/reason_model.dart';
import 'package:pristine_andaman_driver/utils/ApiBaseHelper.dart';
import 'package:pristine_andaman_driver/utils/PushNotificationService.dart';
import 'package:pristine_andaman_driver/utils/Session.dart';
import 'package:pristine_andaman_driver/utils/colors.dart';
import 'package:pristine_andaman_driver/utils/common.dart';
import 'package:pristine_andaman_driver/utils/constant.dart';
import 'package:pristine_andaman_driver/utils/map.dart';
import 'package:pristine_andaman_driver/utils/new_utils/ui.dart';
import 'package:pristine_andaman_driver/utils/widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../ContactUs/ChatScreen.dart';

Timer? timer;

class RideInfoPage extends StatefulWidget {
  MyRideModel model;
  String? check;
  int updateIndex = 0;
  RideInfoPage(this.model, {this.check});

  @override
  State<RideInfoPage> createState() => _RideInfoPageState();
}

class _RideInfoPageState extends State<RideInfoPage>
    with WidgetsBindingObserver {
  DateTime? currentBackPressTime;
  bool condition = false;
  // List<XFile> uploadedImages = [];

  Future<bool> onWill() async {
    DateTime now = DateTime.now();
    print(widget.model.bookingType.toString());
    if (widget.model.acceptReject == "3" ||
        !widget.model.bookingType.toString().contains("Point")) {
      Navigator.pop(context);
    } else {
      if (currentBackPressTime == null ||
          now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
        currentBackPressTime = now;
        Common().toast("Can't Exit");
        return Future.value(false);
      }
      exit(1);
      return Future.value();
    }
    return Future.value();
  }

  ApiBaseHelper apiBase = new ApiBaseHelper();
  bool isNetwork = false;
  bool acceptStatus = false;
  TextEditingController otpController = TextEditingController();

  // STEP 1: Start Ride with OTP + images
  startRideOtp(
      String bookingId, status1, List<XFile> localSelectedImages) async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        var uri = Uri.parse("${baseUrl1}Payment/start_ride");
        var request = http.MultipartRequest('POST', uri);
        request.fields["driver_id"] = curUserId ?? '';
        request.fields["accept_reject"] = status1.toString();
        request.fields["booking_id"] = bookingId;
        request.fields["otp"] = otpController.text.toString();
        print('startride fields: ${request.fields}');

        for (var img in localSelectedImages) {
          try {
            final mimeStr = lookupMimeType(img.path);
            MediaType contentType;
            if (mimeStr != null) {
              final parts = mimeStr.split('/');
              contentType = MediaType(parts[0], parts[1]);
            } else {
              contentType = MediaType('image', 'jpeg');
            }
            request.files.add(await http.MultipartFile.fromPath(
              'ride_start_images[]',
              img.path,
              contentType: contentType,
            ));
            print("Attached image: ${img.path}");
          } catch (e) {
            print("Failed to attach image ${img.path}: $e");
          }
        }

        print("Total images attached: ${request.files.length}");

        var streamedResponse =
            await request.send().timeout(const Duration(seconds: 120));
        var response = await http.Response.fromStream(streamedResponse);

        print("start_ride status: ${response.statusCode}");
        print("start_ride body: ${response.body}");

        if (response.body.trim().isEmpty) {
          setState(() {
            acceptStatus = false;
          });
          setSnackbar("Server error. Please try with smaller images.", context);
          return;
        }

        dynamic jsonResponse;
        try {
          jsonResponse = json.decode(response.body);
        } catch (_) {
          setState(() {
            acceptStatus = false;
          });
          setSnackbar("Server error (code ${response.statusCode})", context);
          return;
        }

        setState(() {
          acceptStatus = false;
        });

        String msg = jsonResponse['message'] ?? '';
        setSnackbar(msg.isNotEmpty ? msg : "Something Went Wrong", context);

        if (jsonResponse['status'] == true) {
          setState(() {
            widget.model.acceptReject = "6";
          });
        }
      } catch (e) {
        print("startRideOtp error: $e");
        setState(() {
          acceptStatus = false;
        });
        setSnackbar(
            "Something Went Wrong. Please check your connection.", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
      setState(() {
        acceptStatus = false;
      });
    }
  }

  final ImagePicker picker = ImagePicker();
  List<XFile> selectedImages = [];
  bool isLoading = false;

  pickFromGallery() async {
    final List<XFile>? images = await picker.pickMultiImage();
    if (images != null) {
      setState(() {
        selectedImages.addAll(images);
      });
    }
  }

  pickFromCamera() async {
    final XFile? photo = await picker.pickImage(source: ImageSource.camera);
    if (photo != null) {
      setState(() {
        selectedImages.add(photo);
      });
    }
  }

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
      try {
        // Prefer reading bytes from XFile
        final bytes = await img.readAsBytes();
        final fileName = img.name.isNotEmpty
            ? img.name
            : img.path.split(Platform.pathSeparator).last;
        final mimeStr = lookupMimeType(img.path) ?? lookupMimeType(fileName);
        MediaType? contentType;
        if (mimeStr != null) {
          final parts = mimeStr.split('/');
          contentType = MediaType(parts[0], parts[1]);
        }

        final multipartFile = http.MultipartFile.fromBytes(
          'images[]',
          bytes,
          filename: fileName,
          contentType: contentType,
        );
        request.files.add(await multipartFile);
      } catch (e) {
        // Fallback to fromPath if bytes fail
        try {
          request.files
              .add(await http.MultipartFile.fromPath('images[]', img.path));
        } catch (e2) {
          print('uploadImages: failed to attach ${img.path}: $e2');
        }
      }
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

  // Returns the list of picked image files (or null if cancelled).
  Future<List<XFile>?> showImageDialog() async {
    List<XFile> localSelected = List.from(selectedImages);

    final result = await showDialog<List<XFile>>(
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            final List<XFile>? images =
                                await picker.pickMultiImage();
                            if (images != null) {
                              setState2(() {
                                localSelected.addAll(images);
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
                                localSelected.add(photo);
                              });
                            }
                          },
                          icon: Icon(Icons.camera_alt),
                          label: Text("Camera"),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    localSelected.isEmpty
                        ? Text("No images selected")
                        : SizedBox(
                            height: 150,
                            child: GridView.builder(
                              itemCount: localSelected.length,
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
                                          image: FileImage(
                                              File(localSelected[index].path)),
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
                                            localSelected.removeAt(index);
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
                    isLoading
                        ? CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: () {
                              // Return the locally selected images to caller
                              Navigator.pop(context, localSelected);
                            },
                            style: ElevatedButton.styleFrom(
                                minimumSize: Size(
                              double.infinity,
                              45,
                            )),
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
    // The dialog returns the selected images or null if dismissed
    return result;
  }

  Future<void> bookingStatus(String bookingId, String status1) async {
    acceptStatus = true;
    setState(() {});
    await App.init();
    isNetwork = await isNetworkAvailable();

    if (isNetwork) {
      try {
        String ExtraTime = getExtraTime();
        String dropTime = widget.model.dropTime.toString();
        String dropDate = widget.model.dropDate.toString();
        String dateTimeString = "$dropDate $dropTime";
        DateTime formattedTime =
            DateFormat("yyyy-MM-dd HH:mm:ss").parse(dateTimeString);
        if (formattedTime.isBefore(DateTime.now())) {
          ExtraTime = "0";
        }
        var uri = Uri.parse("${baseUrl1}payment/complete_ride_driver");
        var request = http.MultipartRequest('POST', uri);
        request.fields['driver_id'] = curUserId ?? '';
        request.fields['accept_reject'] = status1;
        request.fields['booking_id'] = bookingId;
        request.fields['otp'] = otpController.text.toString();
        request.fields['extra_time'] = ExtraTime;
        print("filesssssss ${request.fields}");

        // for (var img in uploadedImages) {
        //   try {
        //     File file = File(img.path);
        //     request.files.add(
        //         await http.MultipartFile.fromPath('ride_images[]', file.path));
        //   } catch (e) {
        //     print(" Error adding image: $e");
        //   }
        // }

        print("Total Images to Upload: ${selectedImages.length}");

        for (var img in selectedImages) {
          try {
            print("Attempting to attach XFile: ${img.path}");
            final bytes = await img.readAsBytes();
            final fileName = img.name.isNotEmpty
                ? img.name
                : img.path.split(Platform.pathSeparator).last;
            final mimeStr =
                lookupMimeType(img.path) ?? lookupMimeType(fileName);
            MediaType? contentType;
            if (mimeStr != null) {
              final parts = mimeStr.split('/');
              contentType = MediaType(parts[0], parts[1]);
            }

            final multipartFile = http.MultipartFile.fromBytes(
              'ride_complete_images[]',
              bytes,
              filename: fileName,
              contentType: contentType,
            );
            request.files.add(await multipartFile);
          } catch (e) {
            print("Failed to attach image ${img.path}: $e");
          }
        }

        print("Total Images Added: ${request.files.length}");
        for (var f in request.files) {
          print("📸 File: ${f.filename}");
        }
        try {
          // Add timeouts so the UI doesn't wait indefinitely
          var streamedResponse =
              await request.send().timeout(Duration(seconds: 30));
          var response = await http.Response.fromStream(streamedResponse)
              .timeout(Duration(seconds: 30));
          var jsonResponse = json.decode(response.body);

          String msg = jsonResponse['message'] ?? '';
          if (jsonResponse['status'] == true) {
            UI.setSnackBar(msg, context, color: Colors.green);
            Navigator.pop(context, true);
            showDialog(
              context: context,
              builder: (context) => CompleteRideDialog(widget.model),
            );
          } else {
            UI.setSnackBar(msg.isEmpty ? "Something went wrong" : msg, context);
          }
        } on TimeoutException catch (_) {
          // Timeout while sending or waiting for response
          print('bookingStatus: request timed out');
          UI.setSnackBar("Upload timed out. Please try again", context);
        } catch (e) {
          print('bookingStatus: unexpected error: $e');
          UI.setSnackBar("Error: $e", context);
        } finally {
          acceptStatus = false;
          setState(() {});
        }
      } on TimeoutException {
        UI.setSnackBar("Something Went Wrong (Timeout)", context);
      } catch (e) {
        UI.setSnackBar("Error: $e", context);
        print("❌ Upload Error: $e");
      } finally {
        acceptStatus = false;
        setState(() {});
      }
    } else {
      UI.setSnackBar("No Internet Connection", context);
      acceptStatus = false;
      setState(() {});
    }
  }

  String getExtraTime() {
    String dropTime = widget.model.dropTime.toString();
    String dropDate = widget.model.dropDate.toString();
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

  static const String _selfieGuideAsset = 'assets/selfie_guide.png';
  static const String _carFrontGuideAsset = 'assets/car_front_guide.png';

  Future<bool> _showRidePhotoGuideDialog({
    required int photoIndex,
  }) async {
    final isSelfie = photoIndex == 0;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isSelfie ? 'Photo 1: Driver Selfie' : 'Photo 2: Car Front',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isSelfie
                      ? 'Take a clear selfie showing your face inside the vehicle.'
                      : 'Take a clear photo of the car front with number plate visible.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: MyColorName.primaryLite, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      isSelfie ? _selfieGuideAsset : _carFrontGuideAsset,
                      height: 170,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MyColorName.primaryLite,
                        ),
                        child: const Text(
                          'Open Camera',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return result == true;
  }

  Future<void> _captureRidePhoto({
    required int photoIndex,
    required List<XFile?> ridePhotos,
    required StateSetter setState2,
  }) async {
    if (ridePhotos[photoIndex] != null) return;
    final proceed = await _showRidePhotoGuideDialog(photoIndex: photoIndex);
    if (!proceed) return;

    final XFile? photo = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice:
          photoIndex == 0 ? CameraDevice.front : CameraDevice.rear,
    );
    if (photo != null) {
      setState2(() {
        ridePhotos[photoIndex] = photo;
      });
    }
  }

  List<XFile> _ridePhotosAsList(List<XFile?> ridePhotos) {
    return ridePhotos.whereType<XFile>().toList();
  }

  Widget _ridePhotoGuideCards() {
    return Row(
      children: [
        Expanded(
          child: _ridePhotoGuideCard(
            title: '1. Selfie',
            asset: _selfieGuideAsset,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ridePhotoGuideCard(
            title: '2. Car Front',
            asset: _carFrontGuideAsset,
          ),
        ),
      ],
    );
  }

  Widget _ridePhotoGuideCard({
    required String title,
    required String asset,
  }) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            asset,
            height: 90,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }

  Widget _ridePhotoCaptureSection({
    required List<XFile?> ridePhotos,
    required StateSetter setState2,
  }) {
    final selfieDone = ridePhotos[0] != null;
    final carDone = ridePhotos[1] != null;

    return Column(
      children: [
        _ridePhotoGuideCards(),
        const SizedBox(height: 12),
        Text(
          '2 photos required: Selfie + Car Front',
          style: TextStyle(
            color: Colors.grey.shade800,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: selfieDone
                    ? null
                    : () => _captureRidePhoto(
                          photoIndex: 0,
                          ridePhotos: ridePhotos,
                          setState2: setState2,
                        ),
                icon: const Icon(Icons.face, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColorName.primaryLite,
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                label: Text(selfieDone ? 'Selfie Done' : 'Take Selfie'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: carDone
                    ? null
                    : () => _captureRidePhoto(
                          photoIndex: 1,
                          ridePhotos: ridePhotos,
                          setState2: setState2,
                        ),
                icon: const Icon(Icons.directions_car, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: MyColorName.primaryLite,
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                label: Text(carDone ? 'Car Done' : 'Take Car Photo'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${_ridePhotosAsList(ridePhotos).length}/2 photos added',
          style: TextStyle(
            color: _ridePhotosAsList(ridePhotos).length < 2
                ? Colors.red
                : Colors.green,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (ridePhotos.any((photo) => photo != null)) ...[
          const SizedBox(height: 10),
          ...List.generate(2, (index) {
            final photo = ridePhotos[index];
            if (photo == null) return const SizedBox.shrink();
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey.shade100,
              ),
              child: Stack(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        color: MyColorName.primaryLite.withOpacity(0.12),
                        child: Text(
                          index == 0 ? 'Selfie Photo' : 'Car Front Photo',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(8),
                        ),
                        child: Image.file(
                          File(photo.path),
                          width: double.infinity,
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    right: 5,
                    top: 5,
                    child: GestureDetector(
                      onTap: () {
                        setState2(() {
                          ridePhotos[index] = null;
                        });
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                        child: const Icon(Icons.close,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  startRide(String bookingId, status1) async {
    otpController.text = "";
    List<XFile?> ridePhotos = [null, null];

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return StatefulBuilder(
            builder: (context, setState2) {
              return Padding(
                padding: const EdgeInsets.only(top: 100.0, bottom: 20.0),
                child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Start Ride",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text("Enter OTP given by user"),
                          const SizedBox(height: 15),
                          TextFormField(
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            cursorColor: MyColorName.primaryLite,
                            style: TextStyle(color: Colors.black),
                            decoration: InputDecoration(
                                counterText: "",
                                hintText: "OTP here",
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: MyColorName.primaryLite, width: 2),
                                )),
                            controller: otpController,
                          ),
                          const SizedBox(height: 15),
                          _ridePhotoCaptureSection(
                            ridePhotos: ridePhotos,
                            setState2: setState2,
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey),
                                child: Text(
                                  "Back",
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                              SizedBox(width: 20),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: MyColorName.primaryLite),
                                child: Text(
                                  "Submit",
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: () async {
                                  final enteredOtp = otpController.text.trim();
                                  if (enteredOtp.isEmpty) {
                                    Fluttertoast.showToast(
                                        msg: "OTP is required");
                                    return;
                                  }
                                  if (enteredOtp.length < 4) {
                                    Fluttertoast.showToast(
                                        msg: "Please enter 4 digit OTP");
                                    return;
                                  }
                                  final photos = _ridePhotosAsList(ridePhotos);
                                  if (photos.length < 2) {
                                    Fluttertoast.showToast(
                                        msg:
                                            "Please add Selfie and Car Front photo");
                                    return;
                                  }
                                  Navigator.pop(context);
                                  setState(() {
                                    acceptStatus = true;
                                  });
                                  startRideOtp(bookingId, status1, photos);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        });
  }

  completeRide(String bookingId, status1) async {
    otpController.text = "";
    List<XFile?> ridePhotos = [null, null];

    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return StatefulBuilder(
            builder: (context, setState2) {
              return Padding(
                padding: const EdgeInsets.only(top: 100.0, bottom: 20.0),
                child: Dialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            "Complete Ride",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text("Enter OTP given by user"),
                          const SizedBox(height: 15),
                          TextFormField(
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            cursorColor: MyColorName.primaryLite,
                            decoration: InputDecoration(
                                counterText: "",
                                hintText: "OTP here",
                                border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10)),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide(
                                      color: MyColorName.primaryLite, width: 2),
                                )),
                            controller: otpController,
                          ),
                          const SizedBox(height: 15),
                          _ridePhotoCaptureSection(
                            ridePhotos: ridePhotos,
                            setState2: setState2,
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey),
                                child: Text(
                                  "Back",
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                              ),
                              SizedBox(width: 20),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: MyColorName.primaryLite),
                                child: Text(
                                  "Submit",
                                  style: TextStyle(color: Colors.white),
                                ),
                                onPressed: () async {
                                  final enteredOtp = otpController.text.trim();
                                  if (enteredOtp.isEmpty) {
                                    Fluttertoast.showToast(
                                        msg: "OTP is required");
                                    return;
                                  }
                                  if (enteredOtp.length < 4) {
                                    Fluttertoast.showToast(
                                        msg: "Please enter 4 digit OTP");
                                    return;
                                  }
                                  final photos = _ridePhotosAsList(ridePhotos);
                                  if (photos.length < 2) {
                                    Fluttertoast.showToast(
                                        msg:
                                            "Please add Selfie and Car Front photo");
                                    return;
                                  }
                                  Navigator.pop(context);

                                  setState(() {
                                    selectedImages = photos;
                                    acceptStatus = true;
                                  });
                                  await bookingStatus(bookingId, status1);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        });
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
        setState(() {
          acceptStatus = false;
        });
        String msg = response['message'];
        setSnackbar(msg, context);
        if (response['status']) {
          Navigator.pop(context);
          Navigator.pop(context, true);
        }
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  List<ReasonModel> reasonList = [];

  getReason() async {
    await App.init();
    isNetwork = await isNetworkAvailable();
    if (isNetwork) {
      try {
        Map data = {"type": "Driver"};
        print("cancel_ride Reason ==== $data");
        Map response = await apiBase.postAPICall(
            Uri.parse(baseUrl1 + "payment/cancel_ride_reason"), data);
        print(response);
        setState(() {
          acceptStatus = false;
        });
        String msg = response['message'];
        setSnackbar(msg, context);
        if (response['status']) {
          for (var v in response['data']) {
            setState(() {
              reasonList.add(new ReasonModel.fromJson(v));
            });
          }
        }
      } on TimeoutException catch (_) {
        setSnackbar("Something Went Wrong", context);
      }
    } else {
      setSnackbar("No Internet Connection", context);
    }
  }

  @override
  void initState() {
    super.initState();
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
  void didUpdateWidget(covariant RideInfoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.updateIndex != widget.updateIndex) {
      getCurrentInfo();
    }
  }

  bool background = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (background) {
          background = false;
          getCurrentInfo();
          print("app in resumed from background");
        }
        break;
      case AppLifecycleState.inactive:
        background = true;
        print("app is in inactive state");
        break;
      case AppLifecycleState.paused:
        background = true;
        print("app is in paused state");
        break;
      case AppLifecycleState.detached:
        background = true;
        print("app has been removed");
        break;
      case AppLifecycleState.hidden:
        background = true;
        print("app has been hidden");
        break;
    }
  }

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

  bool showMore = false;
  int indexReason = 0;
  PersistentBottomSheetController? persistentBottomSheetController1;
  GlobalKey<ScaffoldState> scaffoldKey = new GlobalKey<ScaffoldState>();

  showBottom1() async {
    persistentBottomSheetController1 =
        scaffoldKey.currentState!.showBottomSheet((context) {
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
            // Row(
            //   children: [
            //     InkWell(
            //       onTap: () {
            //         Navigator.pop(context);
            //       },
            //       child: !acceptStatus
            //           ? Container(
            //               width: 35.w,
            //               height: 5.h,
            //               margin: EdgeInsets.all(getWidth(14)),
            //               decoration: boxDecoration(
            //                   radius: 5, bgColor: MyColorName.primaryLite),
            //               child: Center(
            //                   child: text("Back",
            //                       fontFamily: fontMedium,
            //                       fontSize: 16.sp,
            //                       isCentered: true,
            //                       textColor: Colors.white)),
            //             )
            //           : CircularProgressIndicator(),
            //     ),
            //     boxWidth(10),
            //     InkWell(
            //       onTap: () {
            //         persistentBottomSheetController1!.setState!(() {
            //           acceptStatus = true;
            //         });
            //         cancelStatus(widget.model.bookingId!, "5");
            //       },
            //       child: !acceptStatus
            //           ? Container(
            //               width: 35.w,
            //               height: 5.h,
            //               margin: EdgeInsets.all(getWidth(14)),
            //               decoration: boxDecoration(
            //                   radius: 5,
            //                   bgColor: Theme.of(context).primaryColor),
            //               child: Center(
            //                   child: text("Continue",
            //                       fontFamily: fontMedium,
            //                       fontSize: 16.sp,
            //                       isCentered: true,
            //                       textColor: Colors.white)),
            //             )
            //           : CircularProgressIndicator(),
            //     ),
            //   ],
            // ),
            Row(
              children: [
                InkWell(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 35.w,
                    height: 5.h,
                    margin: EdgeInsets.all(getWidth(14)),
                    decoration: boxDecoration(
                        radius: 5, bgColor: MyColorName.primaryLite),
                    child: Center(
                      child: text(
                        "Back",
                        fontFamily: fontMedium,
                        fontSize: 16.sp,
                        isCentered: true,
                        textColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                boxWidth(10),
                InkWell(
                  onTap: () {
                    persistentBottomSheetController1!.setState!(() {
                      isLoading = true; // sirf yaha change
                    });

                    cancelStatus(widget.model.bookingId!, "5");
                  },
                  child: isLoading
                      ? Container(
                          width: 35.w,
                          height: 5.h,
                          alignment: Alignment.center,
                          child: CircularProgressIndicator(
                            color: Theme.of(context).primaryColor,
                          ),
                        )
                      : Container(
                          width: 35.w,
                          height: 5.h,
                          margin: EdgeInsets.all(getWidth(14)),
                          decoration: boxDecoration(
                              radius: 5,
                              bgColor: Theme.of(context).primaryColor),
                          child: Center(
                            child: text(
                              "Continue",
                              fontFamily: fontMedium,
                              fontSize: 16.sp,
                              isCentered: true,
                              textColor: Colors.white,
                            ),
                          ),
                        ),
                ),
              ],
            ),
            boxHeight(40),
          ],
        ),
      );
    });
  }

  void openChatWithUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String contactKey = 'contact_id_${widget.model.uneaqueId.toString()}';
    String? savedContactId = prefs.getString(contactKey);

    print('Opening chat with contactKey: $contactKey');
    print('Retrieved contactId: $savedContactId');

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
            userId: curUserId.toString(),
            userType: 'driver',
            contactId: savedContactId ?? '',
            contactName: name.toString(),
            contactEmail: widget.model.userId.toString(),
            bookingId: widget.model.uneaqueId.toString()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print(
        "USEasffR IMAGE====== $imagePath${widget.model.userImage.toString().split("/").last}");
    print("USER IMAGE====== ${widget.model.hours}");
    getExtraTime();
    var theme = Theme.of(context);
    return SafeArea(
      child: WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: Scaffold(
          key: scaffoldKey,
          backgroundColor: Colors.transparent,
          body: saveStatus
              ? widget.check == null
                  ? Container(
                      child: widget.model.latitude != null
                          ? Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Container(
                                  color: Colors.white,
                                  padding: EdgeInsets.only(bottom: 40),
                                  child: !acceptStatus
                                      ? MapPage(
                                          true,
                                          pick: widget.model.pickupAddress
                                              .toString(),
                                          dest: widget.model.dropAddress
                                              .toString(),
                                          status1: widget.model.acceptReject,
                                          live: widget.model.acceptReject ==
                                                      "1" ||
                                                  widget.model.acceptReject ==
                                                      "6"
                                              ? true
                                              : false,
                                          SOURCE_LOCATION: LatLng(
                                            double.parse(widget.model.latitude
                                                .toString()),
                                            double.parse(
                                              widget.model.longitude.toString(),
                                            ),
                                          ),
                                          DEST_LOCATION: LatLng(
                                            double.parse(
                                                widget.model.dropLatitude ??
                                                    "0.0"),
                                            double.parse(
                                                widget.model.dropLongitude ??
                                                    "0.0"),
                                          ),
                                        )
                                      : Center(
                                          child: CircularProgressIndicator()),
                                ),
                                widget.model.acceptReject != "3"
                                    ? Align(
                                        alignment: Alignment.topRight,
                                        child: InkWell(
                                          onTap: () {
                                            if (widget.model.acceptReject ==
                                                "6") {
                                              String url =
                                                  "https://www.google.com/maps/dir/?api=1&origin=${latitude.toString()},${longitude.toString()}&destination=${widget.model.dropLatitude},${widget.model.dropLongitude}&travel_mode=driving&dir_action=navigate";
                                              print(url);
                                              launch(url);
                                            }
                                          },
                                          child: Container(
                                            width: 40.w,
                                            height: 5.h,
                                            margin: EdgeInsets.all(getWidth(5)),
                                            decoration: boxDecoration(
                                                radius: 5,
                                                bgColor:
                                                    MyColorName.primaryLite),
                                            child: Center(
                                                child: text("Track Location",
                                                    fontFamily: fontMedium,
                                                    fontSize: 15.sp,
                                                    isCentered: true,
                                                    textColor: Colors.white)),
                                          ),
                                        ),
                                      )
                                    : SizedBox(),
                                widget.model.acceptReject == "1" ||
                                        widget.model.acceptReject == "6"
                                    ? Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 5),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Flexible(
                                              child: InkWell(
                                                onTap: () {
                                                  launch(
                                                      "tel://${widget.model.mobile}");
                                                },
                                                child: Container(
                                                  width: 28.w,
                                                  height: 5.h,
                                                  decoration: boxDecoration(
                                                      radius: 5,
                                                      bgColor: MyColorName
                                                          .primaryLite),
                                                  child: Center(
                                                      child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Icon(
                                                        Icons.call,
                                                        color: Colors.white,
                                                      ),
                                                      boxWidth(5),
                                                      text("Call",
                                                          fontFamily:
                                                              fontMedium,
                                                          fontSize: 15.sp,
                                                          isCentered: true,
                                                          textColor:
                                                              Colors.white),
                                                    ],
                                                  )),
                                                ),
                                              ),
                                            ),
                                            boxWidth(6),
                                            if (widget.model?.status !=
                                                "complete")
                                              Flexible(
                                                child: InkWell(
                                                  onTap: openChatWithUser,
                                                  child: Container(
                                                    width: 22.w,
                                                    height: 5.h,
                                                    decoration: boxDecoration(
                                                        radius: 5,
                                                        bgColor: MyColorName
                                                            .primaryLite),
                                                    child: Center(
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Icon(
                                                              Icons
                                                                  .chat_bubble_outline,
                                                              color:
                                                                  Colors.white,
                                                              size: 16),
                                                          boxWidth(3),
                                                          text(
                                                            "Chat",
                                                            fontFamily:
                                                                fontMedium,
                                                            fontSize: 15.sp,
                                                            isCentered: true,
                                                            textColor:
                                                                Colors.white,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            boxWidth(6),
                                            widget.model.acceptReject == "1"
                                                ? Flexible(
                                                    child: InkWell(
                                                      onTap: () {
                                                        setState(() {
                                                          showMore = false;
                                                        });
                                                        showBottom1();
                                                      },
                                                      child: Container(
                                                        width: 28.w,
                                                        height: 5.h,
                                                        decoration: boxDecoration(
                                                            radius: 5,
                                                            bgColor: MyColorName
                                                                .primaryLite),
                                                        child: Center(
                                                            child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons.close,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            boxWidth(5),
                                                            text("Cancel",
                                                                fontFamily:
                                                                    fontMedium,
                                                                fontSize: 15.sp,
                                                                isCentered:
                                                                    true,
                                                                textColor:
                                                                    Colors
                                                                        .white),
                                                          ],
                                                        )),
                                                      ),
                                                    ),
                                                  )
                                                : SizedBox(),
                                            boxWidth(6),
                                            Flexible(
                                              child: InkWell(
                                                onTap: () {
                                                  if (widget
                                                          .model.acceptReject ==
                                                      "1") {
                                                    startRide(
                                                        widget.model.bookingId!,
                                                        "6");
                                                  } else {
                                                    print("complete");
                                                    completeRide(
                                                        widget.model.bookingId!,
                                                        "3");
                                                  }
                                                },
                                                child: !acceptStatus
                                                    ? Container(
                                                        width: 28.w,
                                                        height: 5.h,
                                                        decoration: boxDecoration(
                                                            radius: 5,
                                                            bgColor: MyColorName
                                                                .primaryLite),
                                                        child: Center(
                                                            child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Icon(
                                                              Icons.check,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                            boxWidth(5),
                                                            text(
                                                                widget.model.acceptReject ==
                                                                        "1"
                                                                    ? "Start"
                                                                    : "Complete",
                                                                fontFamily:
                                                                    fontMedium,
                                                                fontSize: 15.sp,
                                                                isCentered:
                                                                    true,
                                                                textColor:
                                                                    Colors
                                                                        .white),
                                                          ],
                                                        )),
                                                      )
                                                    : CircularProgressIndicator(),
                                              ),
                                            ),
                                          ],
                                        ),
                                      )
                                    : SizedBox(),
                              ],
                            )
                          : SizedBox(),
                    )
                  : Container(
                      color: Colors.white,
                      height: double.infinity,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: widget.check != null
                              ? MainAxisSize.max
                              : MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              height: 100,
                              padding: EdgeInsets.all(getWidth(10)),
                              decoration: BoxDecoration(
                                color: MyColorName.whiteTemp,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      decoration: boxDecoration(
                                          radius: 12, color: Colors.grey),
                                      child: _rideUserAvatar(
                                        widget.model.userImage ??
                                            widget.model.userImage1,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.model.username.toString(),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleLarge,
                                        ),
                                        Spacer(flex: 2),
                                        //anjali2 bbb
                                        Text(
                                          getTranslated(context, "BOOKED_ON")!,
                                          style: theme.textTheme.bodySmall,
                                        ),
                                        Spacer(),
                                        Text(
                                          '${formatPickupDateTime(widget.model.pickupDate, widget.model.pickupTime)}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            showMore
                                ? Column(
                                    children: [
                                      Container(
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(
                                            color: MyColorName.whiteTemp,
                                            borderRadius:
                                                BorderRadius.circular(16)),
                                        child: Column(
                                          children: [
                                            ListTile(
                                              title: Text(
                                                getTranslated(
                                                    context, "RIDE_INFO")!,
                                                style: theme
                                                    .textTheme.titleLarge!
                                                    .copyWith(
                                                        color: theme.hintColor,
                                                        fontSize: 18),
                                              ),
                                              trailing: Text(
                                                  '${widget.model.km} km',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleLarge!
                                                      .copyWith(fontSize: 18)),
                                            ),
                                            ListTile(
                                              leading: Icon(
                                                Icons.location_on,
                                                color: theme.primaryColor,
                                              ),
                                              title: Text(
                                                  '${widget.model.pickupAddress}',
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                            ),
                                            ListTile(
                                              leading: Icon(
                                                Icons.navigation,
                                                color: theme.primaryColor,
                                              ),
                                              title: Text(
                                                  '${widget.model.dropAddress}',
                                                  maxLines: 3,
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 12),
                                      Container(
                                        clipBehavior: Clip.antiAlias,
                                        padding: EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                            color: MyColorName.whiteTemp,
                                            borderRadius: BorderRadius.vertical(
                                                top: Radius.circular(16))),
                                        child: Row(
                                          children: [
                                            RowItem(
                                                getTranslated(
                                                    context, "PAYMENT_VIA"),
                                                '${widget.model.transaction}',
                                                Icons.account_balance_wallet),
                                            RowItem(
                                                getTranslated(
                                                    context, "RIDE_FARE"),
                                                '\u{20B9} ${widget.model.amount}',
                                                Icons.account_balance_wallet),
                                            RowItem(
                                                getTranslated(
                                                    context, "RIDE_TYPE"),
                                                '${widget.model.bookingType}',
                                                Icons.drive_eta),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.all(getWidth(15)),
                                        child: Column(
                                          children: [
                                            double.parse(widget.model.km
                                                            .toString()) >=
                                                        1 &&
                                                    double.parse(widget
                                                            .model.ratePerKm
                                                            .toString()) >
                                                        0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Kilometers : ",
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          widget.model.km
                                                              .toString(),
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            double.parse(widget.model.baseFare
                                                        .toString()) >
                                                    0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Base fare : ",
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹ ${double.parse(widget.model.baseFare.toString()).toStringAsFixed(2)}",
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontRegular,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            double.parse(widget.model.gstAmount
                                                        .toString()) >
                                                    0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Taxes : ",
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              widget.model
                                                                  .gstAmount
                                                                  .toString(),
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            double.parse(widget
                                                        .model.surgeAmount
                                                        .toString()) >
                                                    0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Surge Amount : ",
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              widget.model
                                                                  .surgeAmount
                                                                  .toString(),
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            double.parse(widget.model.amount
                                                        .toString()) >
                                                    0
                                                ? Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      text("Sub Total : ",
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                      text(
                                                          "₹" +
                                                              (widget.model
                                                                      .ratePerKm ??
                                                                  ''),
                                                          fontSize: 10.sp,
                                                          fontFamily:
                                                              fontMedium,
                                                          textColor:
                                                              Colors.black),
                                                    ],
                                                  )
                                                : SizedBox(),
                                            widget.model.promoDiscount
                                                            .toString() ==
                                                        null ||
                                                    widget.model.promoDiscount
                                                            .toString() ==
                                                        ''
                                                ? SizedBox.shrink()
                                                : double.parse(widget
                                                            .model.promoDiscount
                                                            .toString()) >
                                                        0
                                                    ? Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          text(
                                                              "Promo Discount : ",
                                                              fontSize: 10.sp,
                                                              fontFamily:
                                                                  fontRegular,
                                                              textColor:
                                                                  Colors.black),
                                                          text(
                                                              "-₹" +
                                                                  widget.model
                                                                      .promoDiscount
                                                                      .toString(),
                                                              fontSize: 10.sp,
                                                              fontFamily:
                                                                  fontRegular,
                                                              textColor:
                                                                  Colors.black),
                                                        ],
                                                      )
                                                    : SizedBox(),
                                            Divider(),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                text("Total : ",
                                                    fontSize: 10.sp,
                                                    fontFamily: fontMedium,
                                                    textColor: Colors.black),
                                                text(
                                                    "₹" +
                                                        "${widget.model.amount}",
                                                    fontSize: 10.sp,
                                                    fontFamily: fontMedium,
                                                    textColor: Colors.black),
                                              ],
                                            ),
                                            boxHeight(10),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                : SizedBox(),
                          ],
                        ),
                      ),
                    )
              : Center(
                  child: CircularProgressIndicator(),
                ),
          bottomNavigationBar: widget.check == null
              ? SingleChildScrollView(
                  child: Container(
                    color: Colors.white,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: 100,
                          padding: EdgeInsets.all(getWidth(10)),
                          decoration: BoxDecoration(
                            color: MyColorName.whiteTemp,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  height: getWidth(72),
                                  width: getWidth(72),
                                  decoration: boxDecoration(
                                      radius: 12, color: Colors.grey),
                                  child: _rideUserAvatar(
                                    widget.model.userImage1 ??
                                        widget.model.userImage,
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.model.username.toString(),
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    Spacer(flex: 2),
                                    Text(
                                      getTranslated(context, "BOOKED_ON")!,
                                      style: theme.textTheme.bodyLarge,
                                    ),
                                    Spacer(),
                                    Text(
                                      '${formatPickupDateTime(widget.model.pickupDate, widget.model.pickupTime)}',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                children: [
                                  Text(
                                    'Trip ID-${getString1(widget.model.uneaqueId.toString())}',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  boxHeight(10),
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        showMore = !showMore;
                                      });
                                    },
                                    child: Container(
                                      width: 20.w,
                                      height: 4.h,
                                      margin: EdgeInsets.all(getWidth(5)),
                                      decoration: boxDecoration(
                                          radius: 5,
                                          bgColor: MyColorName.primaryLite),
                                      child: Center(
                                          child: text(
                                              !showMore
                                                  ? "View More"
                                                  : "View Less",
                                              fontFamily: fontMedium,
                                              fontSize: 15.sp,
                                              isCentered: true,
                                              textColor: Colors.white)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                        showMore
                            ? Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        color: MyColorName.whiteTemp,
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    child: Column(
                                      children: [
                                        ListTile(
                                          title: Text(
                                            'Reporting Time',
                                            style: theme.textTheme.titleLarge!
                                                .copyWith(
                                                    color: theme.hintColor,
                                                    fontSize: 18),
                                          ),
                                          trailing: Text(
                                            formatDateTime(
                                                widget.model.reporting_time),
                                            style: theme.textTheme.titleLarge!
                                                .copyWith(fontSize: 18),
                                          ),
                                        ),
                                        ListTile(
                                          title: Text(
                                            getTranslated(
                                                context, "RIDE_INFO")!,
                                            style: theme.textTheme.titleLarge!
                                                .copyWith(
                                                    color: theme.hintColor,
                                                    fontSize: 18),
                                          ),
                                          trailing: Text(
                                              '${widget.model.duration}',
                                              style: theme.textTheme.titleLarge!
                                                  .copyWith(fontSize: 18)),
                                        ),
                                        ListTile(
                                          leading: Icon(
                                            Icons.location_on,
                                            color: MyColorName.blackTemp,
                                          ),
                                          title: Text(
                                              '${widget.model.pickupAddress}'),
                                        ),
                                        ListTile(
                                          leading: Icon(
                                            Icons.navigation,
                                            color: MyColorName.blackTemp,
                                          ),
                                          title: Text(
                                              '${widget.model.dropAddress}'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  Container(
                                    padding: EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                        color: MyColorName.whiteTemp,
                                        borderRadius: BorderRadius.vertical(
                                            top: Radius.circular(16))),
                                    child: Row(
                                      children: [
                                        RowItem(
                                          getTranslated(context, "PAYMENT_VIA"),
                                          '${widget.model.paymentMedia}',
                                          Icons.account_balance_wallet,
                                        ),
                                        SizedBox(width: 10),
                                        RowItem(
                                            getTranslated(context, "RIDE_FARE"),
                                            '\u{20B9} ${widget.model.amount}',
                                            Icons.account_balance_wallet),
                                        RowItem(
                                            getTranslated(context, "RIDE_TYPE"),
                                            '${widget.model.tripType}',
                                            Icons.drive_eta),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : SizedBox(),
                      ],
                    ),
                  ),
                )
              : SizedBox(),
        ),
      ),
    );
  }

  String formatDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) return '';

    final dateTime = DateTime.parse(dateTimeString);

    // Format: dd/MM/yyyy – hh:mm a
    return DateFormat('dd-MM-yyyy – hh:mm a').format(dateTime);
  }

  // Merge pickup date and time fields and format them for display.
  String _rideUserImageUrl(dynamic image) {
    if (image == null) return '';
    final value = image.toString().trim();
    if (value.isEmpty || value.toLowerCase() == 'null') return '';
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    final fileName = value.contains('/') ? value.split('/').last : value;
    return '$imagePath$fileName';
  }

  Widget _rideUserAvatar(dynamic image, {double size = 72}) {
    final url = _rideUserImageUrl(image);
    final dimension = getWidth(size);
    if (url.isEmpty) {
      return Container(
        height: dimension,
        width: dimension,
        color: Colors.grey[300],
        child: Icon(Icons.person, size: size * 0.45, color: Colors.grey[600]),
      );
    }
    return Image.network(
      url,
      height: dimension,
      width: dimension,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[300],
          child: Icon(Icons.person, size: size * 0.45, color: Colors.grey[600]),
        );
      },
    );
  }

  String formatPickupDateTime(String? dateStr, String? timeStr) {
    if ((dateStr == null || dateStr.isEmpty) &&
        (timeStr == null || timeStr.isEmpty)) return '';
    try {
      if (dateStr == null || dateStr.isEmpty) return timeStr ?? '';
      final date = DateTime.parse(dateStr);
      int hour = 0;
      int minute = 0;
      if (timeStr != null && timeStr.isNotEmpty) {
        final parts = timeStr.split(' ');
        final hm = parts[0];
        final hmParts = hm.split(':');
        hour = int.tryParse(hmParts[0]) ?? 0;
        minute = int.tryParse(hmParts.length > 1 ? hmParts[1] : '0') ?? 0;
        if (parts.length > 1) {
          final ampm = parts[1].toLowerCase();
          if (ampm == 'pm' && hour < 12) hour += 12;
          if (ampm == 'am' && hour == 12) hour = 0;
        }
      }
      final combined = DateTime(date.year, date.month, date.day, hour, minute);
      return DateFormat('dd-MM-yyyy – hh:mm a').format(combined);
    } catch (e) {
      // fallback
      return '${dateStr ?? ''} ${timeStr ?? ''}'.trim();
    }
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
