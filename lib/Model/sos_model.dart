class SosModel {
  String? status;
  SosData? data;

  SosModel({this.status, this.data});

  SosModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? new SosData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class SosData {
  String? id;
  String? policeNumber;
  String? ambulanceNumber;
  String? fireNumber;
  String? updatedAt;
  String? updatedBy;

  SosData(
      {this.id,
      this.policeNumber,
      this.ambulanceNumber,
      this.fireNumber,
      this.updatedAt,
      this.updatedBy});

  SosData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    policeNumber = json['police_number'];
    ambulanceNumber = json['ambulance_number'];
    fireNumber = json['fire_number'];
    updatedAt = json['updated_at'];
    updatedBy = json['updated_by'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['police_number'] = this.policeNumber;
    data['ambulance_number'] = this.ambulanceNumber;
    data['fire_number'] = this.fireNumber;
    data['updated_at'] = this.updatedAt;
    data['updated_by'] = this.updatedBy;
    return data;
  }
}
