class ReferralModel {
  bool? status;
  String? message;
  List<ReferralData>? data;

  ReferralModel({this.status, this.message, this.data});

  ReferralModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] != null) {
      data = <ReferralData>[];
      json['data'].forEach((v) {
        data!.add(new ReferralData.fromJson(v));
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

class ReferralData {
  String? id;
  String? referralId;
  String? type;
  String? friendId;
  String? rideId;
  String? referralBonus;
  String? friendBonus;
  String? status;
  String? createdAt;
  String? referrerName;
  String? referrerMobile;
  String? friendName;
  String? friendMobile;

  ReferralData(
      {this.id,
      this.referralId,
      this.type,
      this.friendId,
      this.rideId,
      this.referralBonus,
      this.friendBonus,
      this.status,
      this.createdAt,
      this.referrerName,
      this.referrerMobile,
      this.friendName,
      this.friendMobile});

  ReferralData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    referralId = json['referral_id'];
    type = json['type'];
    friendId = json['friend_id'];
    rideId = json['ride_id'];
    referralBonus = json['referral_bonus'];
    friendBonus = json['friend_bonus'];
    status = json['status'];
    createdAt = json['created_at'];
    referrerName = json['referrer_name'];
    referrerMobile = json['referrer_mobile'];
    friendName = json['friend_name'];
    friendMobile = json['friend_mobile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['referral_id'] = this.referralId;
    data['type'] = this.type;
    data['friend_id'] = this.friendId;
    data['ride_id'] = this.rideId;
    data['referral_bonus'] = this.referralBonus;
    data['friend_bonus'] = this.friendBonus;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['referrer_name'] = this.referrerName;
    data['referrer_mobile'] = this.referrerMobile;
    data['friend_name'] = this.friendName;
    data['friend_mobile'] = this.friendMobile;
    return data;
  }
}
