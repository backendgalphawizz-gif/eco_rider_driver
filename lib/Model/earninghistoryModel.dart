class earninghistoryModel {
  bool? status;
  String? message;
  List<EarninghistoryData>? data;

  earninghistoryModel({this.status, this.message, this.data});

  earninghistoryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <EarninghistoryData>[];
      json['data'].forEach((v) {
        data!.add(new EarninghistoryData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class EarninghistoryData {
  String? tripId;
  dynamic customerName; // Changed from Null? to dynamic
  String? pickupAddress;
  String? dropAddress;
  dynamic totalAmount; // Changed from int? to dynamic
  Breakdown? breakdown;
  dynamic vehicle; // Changed from Null? to dynamic
  String? tripType;
  String? bookingDate;
  String? bookingTime;

  EarninghistoryData(
      {this.tripId,
      this.customerName,
      this.pickupAddress,
      this.dropAddress,
      this.totalAmount,
      this.breakdown,
      this.vehicle,
      this.tripType,
      this.bookingDate,
      this.bookingTime});

  EarninghistoryData.fromJson(Map<String, dynamic> json) {
    tripId = json['trip_id'];
    customerName = json['customer_name'];
    pickupAddress = json['pickup_address'];
    dropAddress = json['drop_address'];
    totalAmount = json['total_amount']; // Will handle both int and double
    breakdown = json['breakdown'] != null
        ? new Breakdown.fromJson(json['breakdown'])
        : null;
    vehicle = json['vehicle'];
    tripType = json['trip_type'];
    bookingDate = json['booking_date'];
    bookingTime = json['booking_time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['trip_id'] = this.tripId;
    data['customer_name'] = this.customerName;
    data['pickup_address'] = this.pickupAddress;
    data['drop_address'] = this.dropAddress;
    data['total_amount'] = this.totalAmount;
    if (this.breakdown != null) {
      data['breakdown'] = this.breakdown!.toJson();
    }
    data['vehicle'] = this.vehicle;
    data['trip_type'] = this.tripType;
    data['booking_date'] = this.bookingDate;
    data['booking_time'] = this.bookingTime;
    return data;
  }
}

class Breakdown {
  dynamic baseFare; // Changed from int? to dynamic
  dynamic gst; // Already double?
  dynamic platformFee; // Changed from int? to dynamic
  dynamic nightCharge; // Changed from int? to dynamic

  Breakdown({this.baseFare, this.gst, this.platformFee, this.nightCharge});

  Breakdown.fromJson(Map<String, dynamic> json) {
    baseFare = json['base_fare'];
    gst = json['gst'];
    platformFee = json['platform_fee'];
    nightCharge = json['night_charge'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['base_fare'] = this.baseFare;
    data['gst'] = this.gst;
    data['platform_fee'] = this.platformFee;
    data['night_charge'] = this.nightCharge;
    return data;
  }
}

// class EarninghistoryData {
//   String? tripId;
//   dynamic? customerName;
//   String? pickupAddress;
//   String? dropAddress;
//   dynamic? totalAmount;
//   Breakdown? breakdown;
//   dynamic? vehicle;
//   String? tripType;
//   String? bookingDate;
//   String? bookingTime;
//
//   EarninghistoryData(
//       {this.tripId,
//       this.customerName,
//       this.pickupAddress,
//       this.dropAddress,
//       this.totalAmount,
//       this.breakdown,
//       this.vehicle,
//       this.tripType,
//       this.bookingDate,
//       this.bookingTime});
//
//   EarninghistoryData.fromJson(Map<String, dynamic> json) {
//     tripId = json['trip_id'];
//     customerName = json['customer_name'];
//     pickupAddress = json['pickup_address'];
//     dropAddress = json['drop_address'];
//     totalAmount = json['total_amount'];
//     breakdown = json['breakdown'] != null
//         ? new Breakdown.fromJson(json['breakdown'])
//         : null;
//     vehicle = json['vehicle'];
//     tripType = json['trip_type'];
//     bookingDate = json['booking_date'];
//     bookingTime = json['booking_time'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['trip_id'] = this.tripId;
//     data['customer_name'] = this.customerName;
//     data['pickup_address'] = this.pickupAddress;
//     data['drop_address'] = this.dropAddress;
//     data['total_amount'] = this.totalAmount;
//     if (this.breakdown != null) {
//       data['breakdown'] = this.breakdown!.toJson();
//     }
//     data['vehicle'] = this.vehicle;
//     data['trip_type'] = this.tripType;
//     data['booking_date'] = this.bookingDate;
//     data['booking_time'] = this.bookingTime;
//     return data;
//   }
// }
//
// class Breakdown {
//   int? baseFare;
//   double? gst;
//   int? platformFee;
//   int? nightCharge;
//
//   Breakdown({this.baseFare, this.gst, this.platformFee, this.nightCharge});
//
//   Breakdown.fromJson(Map<String, dynamic> json) {
//     baseFare = json['base_fare'];
//     gst = json['gst'];
//     platformFee = json['platform_fee'];
//     nightCharge = json['night_charge'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['base_fare'] = this.baseFare;
//     data['gst'] = this.gst;
//     data['platform_fee'] = this.platformFee;
//     data['night_charge'] = this.nightCharge;
//     return data;
//   }
// }
