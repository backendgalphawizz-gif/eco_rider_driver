// class earningSummaryModel {
//   bool? status;
//   String? message;
//   EarningData? data;
//
//   earningSummaryModel({this.status, this.message, this.data});
//
//   earningSummaryModel.fromJson(Map<String, dynamic> json) {
//     status = json['status'];
//     message = json['message'];
//     data = json['data'] != null ? new EarningData.fromJson(json['data']) : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['status'] = this.status;
//     data['message'] = this.message;
//     if (this.data != null) {
//       data['data'] = this.data!.toJson();
//     }
//     return data;
//   }
// }
//
// class EarningData {
//   DriverInfo? driverInfo;
//   Summary? summary;
//   Breakdown? breakdown;
//
//   EarningData({this.driverInfo, this.summary, this.breakdown});
//
//   EarningData.fromJson(Map<String, dynamic> json) {
//     driverInfo = json['driver_info'] != null
//         ? new DriverInfo.fromJson(json['driver_info'])
//         : null;
//     summary =
//         json['summary'] != null ? new Summary.fromJson(json['summary']) : null;
//     breakdown = json['breakdown'] != null
//         ? new Breakdown.fromJson(json['breakdown'])
//         : null;
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     if (this.driverInfo != null) {
//       data['driver_info'] = this.driverInfo!.toJson();
//     }
//     if (this.summary != null) {
//       data['summary'] = this.summary!.toJson();
//     }
//     if (this.breakdown != null) {
//       data['breakdown'] = this.breakdown!.toJson();
//     }
//     return data;
//   }
// }
//
// class DriverInfo {
//   String? driverName;
//   String? period;
//   String? date;
//
//   DriverInfo({this.driverName, this.period, this.date});
//
//   DriverInfo.fromJson(Map<String, dynamic> json) {
//     driverName = json['driver_name'];
//     period = json['period'];
//     date = json['date'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['driver_name'] = this.driverName;
//     data['period'] = this.period;
//     data['date'] = this.date;
//     return data;
//   }
// }
//
// class Summary {
//   int? totalRides;
//   int? totalFareCollected;
//   AdminCommission? adminCommission;
//   AdminCommission? gst;
//   int? netEarnings;
//
//   Summary(
//       {this.totalRides,
//       this.totalFareCollected,
//       this.adminCommission,
//       this.gst,
//       this.netEarnings});
//
//   Summary.fromJson(Map<String, dynamic> json) {
//     totalRides = json['total_rides'];
//     totalFareCollected = json['total_fare_collected'];
//     adminCommission = json['admin_commission'] != null
//         ? new AdminCommission.fromJson(json['admin_commission'])
//         : null;
//     gst =
//         json['gst'] != null ? new AdminCommission.fromJson(json['gst']) : null;
//     netEarnings = json['net_earnings'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['total_rides'] = this.totalRides;
//     data['total_fare_collected'] = this.totalFareCollected;
//     if (this.adminCommission != null) {
//       data['admin_commission'] = this.adminCommission!.toJson();
//     }
//     if (this.gst != null) {
//       data['gst'] = this.gst!.toJson();
//     }
//     data['net_earnings'] = this.netEarnings;
//     return data;
//   }
// }
//
// class AdminCommission {
//   int? defaultRate;
//   int? amount;
//
//   AdminCommission({this.defaultRate, this.amount});
//
//   AdminCommission.fromJson(Map<String, dynamic> json) {
//     defaultRate = json['default_rate'];
//     amount = json['amount'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['default_rate'] = this.defaultRate;
//     data['amount'] = this.amount;
//     return data;
//   }
// }
//
// class Breakdown {
//   int? baseFare;
//   int? gstAmount;
//   int? platformFee;
//   int? nightCharge;
//
//   Breakdown(
//       {this.baseFare, this.gstAmount, this.platformFee, this.nightCharge});
//
//   Breakdown.fromJson(Map<String, dynamic> json) {
//     baseFare = json['base_fare'];
//     gstAmount = json['gst_amount'];
//     platformFee = json['platform_fee'];
//     nightCharge = json['night_charge'];
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = new Map<String, dynamic>();
//     data['base_fare'] = this.baseFare;
//     data['gst_amount'] = this.gstAmount;
//     data['platform_fee'] = this.platformFee;
//     data['night_charge'] = this.nightCharge;
//     return data;
//   }
// }
class earningSummaryModel {
  bool? status;
  String? message;
  EarningData? data;

  earningSummaryModel({this.status, this.message, this.data});

  earningSummaryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new EarningData.fromJson(json['data']) : null;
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

class EarningData {
  DriverInfo? driverInfo;
  Summary? summary;
  Breakdown? breakdown;

  EarningData({this.driverInfo, this.summary, this.breakdown});

  EarningData.fromJson(Map<String, dynamic> json) {
    driverInfo = json['driver_info'] != null
        ? new DriverInfo.fromJson(json['driver_info'])
        : null;
    summary =
        json['summary'] != null ? new Summary.fromJson(json['summary']) : null;
    breakdown = json['breakdown'] != null
        ? new Breakdown.fromJson(json['breakdown'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.driverInfo != null) {
      data['driver_info'] = this.driverInfo!.toJson();
    }
    if (this.summary != null) {
      data['summary'] = this.summary!.toJson();
    }
    if (this.breakdown != null) {
      data['breakdown'] = this.breakdown!.toJson();
    }
    return data;
  }
}

class DriverInfo {
  String? driverName;
  String? period;
  String? date;

  DriverInfo({this.driverName, this.period, this.date});

  DriverInfo.fromJson(Map<String, dynamic> json) {
    driverName = json['driver_name'];
    period = json['period'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['driver_name'] = this.driverName;
    data['period'] = this.period;
    data['date'] = this.date;
    return data;
  }
}

class Summary {
  int? totalRides;
  String? totalFareCollected;
  AdminCommission? adminCommission;
  AdminCommission? gst;
  String? netEarnings;

  Summary(
      {this.totalRides,
      this.totalFareCollected,
      this.adminCommission,
      this.gst,
      this.netEarnings});

  Summary.fromJson(Map<String, dynamic> json) {
    totalRides = json['total_rides'];
    totalFareCollected = json['total_fare_collected'];
    adminCommission = json['admin_commission'] != null
        ? new AdminCommission.fromJson(json['admin_commission'])
        : null;
    gst =
        json['gst'] != null ? new AdminCommission.fromJson(json['gst']) : null;
    netEarnings = json['net_earnings'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['total_rides'] = this.totalRides;
    data['total_fare_collected'] = this.totalFareCollected;
    if (this.adminCommission != null) {
      data['admin_commission'] = this.adminCommission!.toJson();
    }
    if (this.gst != null) {
      data['gst'] = this.gst!.toJson();
    }
    data['net_earnings'] = this.netEarnings;
    return data;
  }
}

class AdminCommission {
  String? defaultRate;
  String? amount;

  AdminCommission({this.defaultRate, this.amount});

  AdminCommission.fromJson(Map<String, dynamic> json) {
    defaultRate = json['default_rate'];
    amount = json['amount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['default_rate'] = this.defaultRate;
    data['amount'] = this.amount;
    return data;
  }
}

class Breakdown {
  String? baseFare;
  String? gstAmount;
  String? platformFee;
  String? nightCharge;

  Breakdown(
      {this.baseFare, this.gstAmount, this.platformFee, this.nightCharge});

  Breakdown.fromJson(Map<String, dynamic> json) {
    baseFare = json['base_fare'];
    gstAmount = json['gst_amount'];
    platformFee = json['platform_fee'];
    nightCharge = json['night_charge'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['base_fare'] = this.baseFare;
    data['gst_amount'] = this.gstAmount;
    data['platform_fee'] = this.platformFee;
    data['night_charge'] = this.nightCharge;
    return data;
  }
}
