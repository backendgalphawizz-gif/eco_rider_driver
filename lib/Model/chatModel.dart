class ChatModel {
  bool? status;
  String? message;
  Chatdata? data;

  ChatModel({this.status, this.message, this.data});

  ChatModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new Chatdata.fromJson(json['data']) : null;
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

class Chatdata {
  Conversation? conversation;
  List<Messages>? messages;

  Chatdata({this.conversation, this.messages});

  Chatdata.fromJson(Map<String, dynamic> json) {
    conversation = json['conversation'] != null
        ? new Conversation.fromJson(json['conversation'])
        : null;
    if (json['messages'] != null) {
      messages = <Messages>[];
      json['messages'].forEach((v) {
        messages!.add(new Messages.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.conversation != null) {
      data['conversation'] = this.conversation!.toJson();
    }
    if (this.messages != null) {
      data['messages'] = this.messages!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Conversation {
  String? id;
  String? subject;
  String? status;
  String? createdAt;

  Conversation({this.id, this.subject, this.status, this.createdAt});

  Conversation.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    subject = json['subject'];
    status = json['status'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['subject'] = this.subject;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    return data;
  }
}

class Messages {
  String? id;
  String? message;
  String? senderType;
  String? senderId;
  String? timestamp;
  String? type;

  Messages(
      {this.id,
      this.message,
      this.senderType,
      this.senderId,
      this.timestamp,
      this.type});

  Messages.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    message = json['message'];
    senderType = json['sender_type'];
    senderId = json['sender_id'];
    timestamp = json['timestamp'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['message'] = this.message;
    data['sender_type'] = this.senderType;
    data['sender_id'] = this.senderId;
    data['timestamp'] = this.timestamp;
    data['type'] = this.type;
    return data;
  }
}
