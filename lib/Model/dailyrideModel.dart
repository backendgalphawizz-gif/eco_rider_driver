class dailyrideModel {
  bool? status;
  String? message;
  DailyData? data;

  dailyrideModel({this.status, this.message, this.data});

  dailyrideModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new DailyData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class DailyData {
  ReportPeriod? reportPeriod;
  Totals? totals;
  List<Rides>? rides;

  DailyData({this.reportPeriod, this.totals, this.rides});

  DailyData.fromJson(Map<String, dynamic> json) {
    reportPeriod = json['report_period'] != null
        ? new ReportPeriod.fromJson(json['report_period'])
        : null;
    totals =
        json['totals'] != null ? new Totals.fromJson(json['totals']) : null;
    if (json['rides'] != null) {
      rides = <Rides>[];
      json['rides'].forEach((v) {
        rides!.add(new Rides.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.reportPeriod != null) {
      data['report_period'] = this.reportPeriod!.toJson();
    }
    if (this.totals != null) {
      data['totals'] = this.totals!.toJson();
    }
    if (this.rides != null) {
      data['rides'] = this.rides!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ReportPeriod {
  String? startDate;
  String? endDate;

  ReportPeriod({this.startDate, this.endDate});

  ReportPeriod.fromJson(Map<String, dynamic> json) {
    startDate = json['start_date'];
    endDate = json['end_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['start_date'] = this.startDate;
    data['end_date'] = this.endDate;
    return data;
  }
}

class Totals {
  int? totalRides;
  int? totalEarnings;
  double? totalBaseFare;
  double? totalGst;
  int? totalPlatformFee;
  int? totalNightCharge;

  Totals(
      {this.totalRides,
      this.totalEarnings,
      this.totalBaseFare,
      this.totalGst,
      this.totalPlatformFee,
      this.totalNightCharge});

  Totals.fromJson(Map<String, dynamic> json) {
    totalRides = json['total_rides'];
    totalEarnings = json['total_earnings'];
    totalBaseFare = json['total_base_fare'];
    totalGst = json['total_gst'];
    totalPlatformFee = json['total_platform_fee'];
    totalNightCharge = json['total_night_charge'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_rides'] = this.totalRides;
    data['total_earnings'] = this.totalEarnings;
    data['total_base_fare'] = this.totalBaseFare;
    data['total_gst'] = this.totalGst;
    data['total_platform_fee'] = this.totalPlatformFee;
    data['total_night_charge'] = this.totalNightCharge;
    return data;
  }
}

class Rides {
  String? uneaqueId;
  String? pickupAddress;
  String? dropAddress;
  String? amount;
  String? baseFare;
  String? gstAmount;
  String? platfarmCharge;
  String? nightCharge;
  String? createdDate;
  String? customerName;
  String? carModel;

  Rides(
      {this.uneaqueId,
      this.pickupAddress,
      this.dropAddress,
      this.amount,
      this.baseFare,
      this.gstAmount,
      this.platfarmCharge,
      this.nightCharge,
      this.createdDate,
      this.customerName,
      this.carModel});

  Rides.fromJson(Map<String, dynamic> json) {
    uneaqueId = json['uneaque_id'];
    pickupAddress = json['pickup_address'];
    dropAddress = json['drop_address'];
    amount = json['amount'];
    baseFare = json['base_fare'];
    gstAmount = json['gst_amount'];
    platfarmCharge = json['platfarm_charge'];
    nightCharge = json['night_charge'];
    createdDate = json['created_date'];
    customerName = json['customer_name'];
    carModel = json['car_model'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['uneaque_id'] = this.uneaqueId;
    data['pickup_address'] = this.pickupAddress;
    data['drop_address'] = this.dropAddress;
    data['amount'] = this.amount;
    data['base_fare'] = this.baseFare;
    data['gst_amount'] = this.gstAmount;
    data['platfarm_charge'] = this.platfarmCharge;
    data['night_charge'] = this.nightCharge;
    data['created_date'] = this.createdDate;
    data['customer_name'] = this.customerName;
    data['car_model'] = this.carModel;
    return data;
  }
}
