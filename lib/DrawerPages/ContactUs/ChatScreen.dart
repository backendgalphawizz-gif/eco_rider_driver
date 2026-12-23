// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../Model/chatModel.dart';
// import '../../Model/my_ride_model.dart';
// import '../../utils/constant.dart';
//
// class ChatScreen extends StatefulWidget {
//   final String userId;
//   final String userType;
//   final String? contactId;
//   final String contactName;
//   final String contactEmail;
//   final String bookingId;
//
//   const ChatScreen({
//     Key? key,
//     required this.userId,
//     required this.userType,
//     this.contactId,
//     required this.bookingId,
//     required this.contactName,
//     required this.contactEmail,
//   }) : super(key: key);
//
//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }
//
// class _ChatScreenState extends State<ChatScreen> {
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   List<Messages> messages = [];
//   bool isLoading = true;
//   bool isSending = false;
//   String? conversationId;
//   String? currentContactId;
//   Timer? _refreshTimer;
//   late MyRideModel model;
//
//   @override
//   void initState() {
//     super.initState();
//     currentContactId = widget.contactId;
//     _loadConversation();
//     _startAutoRefresh();
//   }
//
//   void _startAutoRefresh() {
//     _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
//       if (mounted && currentContactId != null) {
//         _loadConversation(showLoader: false);
//       }
//     });
//   }
//
//   Future<void> _saveContactId(String contactId) async {
//     try {
//       final SharedPreferences prefs = await SharedPreferences.getInstance();
//       String contactKey = 'contact_id_${widget.bookingId}';
//       await prefs.setString(contactKey, contactId);
//       print('Saved contactId: $contactId for key: $contactKey');
//     } catch (e) {
//       print('Error saving contactId: $e');
//     }
//   }
//
//   Future<void> _loadConversation({bool showLoader = true}) async {
//     if (currentContactId == null) {
//       if (showLoader && mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//       return;
//     }
//
//     if (showLoader && mounted) {
//       setState(() {
//         isLoading = true;
//       });
//     }
//
//     try {
//       var headers = {
//         'Cookie': 'ci_session=59b771d0f7d87a20ab4d0222b47fbe1dc0195f59'
//       };
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse(
//             'https://developmentalphawizz.com/eco_rider/api/Authentication/getConversation'),
//       );
//       request.fields.addAll({
//         'user_id': widget.userId,
//         'user_type': widget.userType,
//         'contact_id': currentContactId!,
//         'booking_id': widget.bookingId,
//       });
//       print('getconverstaion____________ ${request.fields}');
//       request.headers.addAll(headers);
//
//       http.StreamedResponse response = await request.send();
//
//       if (response.statusCode == 200) {
//         String responseBody = await response.stream.bytesToString();
//         print('Conversation response: $responseBody');
//         Map<String, dynamic> jsonResponse = json.decode(responseBody);
//
//         ChatModel chatModel = ChatModel.fromJson(jsonResponse);
//
//         if (mounted) {
//           setState(() {
//             if (chatModel.data?.messages != null) {
//               messages = chatModel.data!.messages!;
//             }
//             if (chatModel.data?.conversation?.id != null) {
//               conversationId = chatModel.data!.conversation!.id;
//             }
//             if (showLoader) {
//               isLoading = false;
//             }
//           });
//
//           // Har baar scroll to bottom (chahe showLoader true ho ya false)
//           _scrollToBottom();
//         }
//       } else {
//         if (mounted && showLoader) {
//           setState(() {
//             isLoading = false;
//           });
//           _showError('Failed to load conversation: ${response.reasonPhrase}');
//         }
//       }
//     } catch (e) {
//       print('Error loading conversation: $e');
//       if (mounted && showLoader) {
//         setState(() {
//           isLoading = false;
//         });
//         _showError('Error loading conversation: $e');
//       }
//     }
//   }
//
//   Future<void> _sendMessage() async {
//     if (_messageController.text.trim().isEmpty) return;
//
//     String messageText = _messageController.text.trim();
//     _messageController.clear();
//
//     // Sirf send button ko loading state mein dalo
//     if (mounted) {
//       setState(() {
//         isSending = true;
//       });
//     }
//
//     try {
//       var headers = {
//         'Cookie': 'ci_session=90a9cba4ff143f0c012fecf2393ca9e394f36bf9'
//       };
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse(
//             'https://developmentalphawizz.com/eco_rider/api/Authentication/create_conversation'),
//       );
//       Map<String, String> fields = {
//         'user_id': curUserId.toString(),
//         'user_type': widget.userType,
//         'message': messageText,
//         'name': widget.contactName,
//         'email': widget.contactEmail,
//         'booking_id': widget.bookingId,
//       };
//       print('createconversation_________________${fields}______');
//
//       if (currentContactId != null) {
//         fields['contact_id'] = currentContactId!;
//       }
//
//       request.fields.addAll(fields);
//       print('Sending message: ${request.fields}');
//       request.headers.addAll(headers);
//
//       http.StreamedResponse response = await request.send();
//
//       if (response.statusCode == 200) {
//         String responseBody = await response.stream.bytesToString();
//         print('Message sent response: $responseBody');
//
//         Map<String, dynamic> jsonResponse = json.decode(responseBody);
//
//         if (jsonResponse['data'] != null &&
//             jsonResponse['data']['contact_id'] != null) {
//           String newContactId = jsonResponse['data']['contact_id'].toString();
//
//           // Save the contactId for future use
//           await _saveContactId(newContactId);
//
//           if (mounted) {
//             setState(() {
//               currentContactId = newContactId;
//             });
//           }
//         }
//
//         // Background mein conversation load karo without loader
//         await _loadConversation(showLoader: false);
//       } else {
//         _showError('Failed to send message: ${response.reasonPhrase}');
//       }
//     } catch (e) {
//       print('Error sending message: $e');
//       _showError('Error sending message: $e');
//     } finally {
//       // Sirf send button ki loading state band karo
//       if (mounted) {
//         setState(() {
//           isSending = false;
//         });
//       }
//     }
//   }
//
//   void _scrollToBottom() {
//     // Thoda delay deke scroll karo taaki list properly build ho jaye
//     Future.delayed(const Duration(milliseconds: 100), () {
//       if (mounted && _scrollController.hasClients) {
//         _scrollController.animateTo(
//           _scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         );
//       }
//     });
//   }
//
//   void _showError(String message) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(message),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }
//
//   String _formatTimestamp(String? timestamp) {
//     if (timestamp == null) return '';
//     try {
//       DateTime dateTime = DateTime.parse(timestamp);
//       return '${dateTime.day} ${_getMonthName(dateTime.month)}, ${_formatTime(dateTime)}';
//     } catch (e) {
//       return timestamp;
//     }
//   }
//
//   String _getMonthName(int month) {
//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'May',
//       'Jun',
//       'Jul',
//       'Aug',
//       'Sep',
//       'Oct',
//       'Nov',
//       'Dec'
//     ];
//     return months[month - 1];
//   }
//
//   String _formatTime(DateTime dateTime) {
//     int hour = dateTime.hour;
//     String period = hour >= 12 ? 'PM' : 'AM';
//     hour = hour % 12;
//     if (hour == 0) hour = 12;
//     String minute = dateTime.minute.toString().padLeft(2, '0');
//     return '$hour:$minute $period';
//   }
//
//   bool _isMyMessage(Messages message) {
//     return message.senderType?.toLowerCase() == widget.userType.toLowerCase() &&
//         message.senderId == widget.userId;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           leading: InkWell(
//             onTap: () => Navigator.pop(context),
//             child: Icon(
//               Icons.arrow_back_ios,
//               size: 20,
//               color: Colors.white,
//             ),
//           ),
//           backgroundColor: Color(0xFFF25019),
//           title: Text(
//             'CHAT',
//             style: TextStyle(color: Colors.white),
//           ),
//           centerTitle: true,
//         ),
//         body: Stack(
//           children: [
//             Padding(
//               padding: const EdgeInsets.only(top: 20),
//               child: Column(
//                 children: [
//                   Expanded(
//                     child: isLoading
//                         ? const Center(
//                             child: CircularProgressIndicator(
//                               color: Color(0xFFF25019),
//                             ),
//                           )
//                         : messages.isEmpty
//                             ? Center(
//                                 child: Text(
//                                   'No messages yet. Start the conversation!',
//                                   style: TextStyle(
//                                     color: Colors.grey,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                               )
//                             : ListView.builder(
//                                 controller: _scrollController,
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 16,
//                                   vertical: 12,
//                                 ),
//                                 itemCount: messages.length,
//                                 itemBuilder: (context, index) {
//                                   final msg = messages[index];
//                                   final isMe = _isMyMessage(msg);
//
//                                   return Align(
//                                     alignment: isMe
//                                         ? Alignment.centerRight
//                                         : Alignment.centerLeft,
//                                     child: Container(
//                                       margin: const EdgeInsets.symmetric(
//                                           vertical: 6),
//                                       padding: const EdgeInsets.symmetric(
//                                         vertical: 12,
//                                         horizontal: 16,
//                                       ),
//                                       constraints: BoxConstraints(
//                                         maxWidth:
//                                             MediaQuery.of(context).size.width *
//                                                 0.75,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: isMe
//                                             ? const Color(0xFFFF5733)
//                                             : Colors.grey[100],
//                                         borderRadius: BorderRadius.only(
//                                           topLeft: const Radius.circular(20),
//                                           topRight: const Radius.circular(20),
//                                           bottomLeft: isMe
//                                               ? const Radius.circular(20)
//                                               : const Radius.circular(4),
//                                           bottomRight: isMe
//                                               ? const Radius.circular(4)
//                                               : const Radius.circular(20),
//                                         ),
//                                       ),
//                                       child: Column(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.start,
//                                         children: [
//                                           if (!isMe) const SizedBox(height: 4),
//                                           Text(
//                                             msg.message ?? '',
//                                             style: TextStyle(
//                                               color: isMe
//                                                   ? Colors.white
//                                                   : Colors.black,
//                                               fontSize: 15,
//                                             ),
//                                           ),
//                                           const SizedBox(height: 6),
//                                           Text(
//                                             _formatTimestamp(msg.timestamp),
//                                             style: TextStyle(
//                                               fontSize: 11,
//                                               color: isMe
//                                                   ? Colors.white70
//                                                   : Colors.grey,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               ),
//                   ),
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 12,
//                     ),
//                     color: Colors.white,
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: TextField(
//                             controller: _messageController,
//                             enabled: !isSending,
//                             decoration: InputDecoration(
//                               hintText: "Type your reply...",
//                               filled: true,
//                               fillColor: Colors.grey[100],
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(25),
//                                 borderSide: BorderSide.none,
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(
//                                 horizontal: 20,
//                                 vertical: 12,
//                               ),
//                             ),
//                             onSubmitted: (_) => _sendMessage(),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Container(
//                           width: 48,
//                           height: 48,
//                           decoration: const BoxDecoration(
//                             color: Color(0xFFFF5733),
//                             shape: BoxShape.circle,
//                           ),
//                           child: isSending
//                               ? const Padding(
//                                   padding: EdgeInsets.all(12.0),
//                                   child: CircularProgressIndicator(
//                                     color: Colors.white,
//                                     strokeWidth: 2,
//                                   ),
//                                 )
//                               : IconButton(
//                                   onPressed: _sendMessage,
//                                   icon: const Icon(
//                                     Icons.send,
//                                     color: Colors.white,
//                                     size: 20,
//                                   ),
//                                 ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   void dispose() {
//     _refreshTimer?.cancel();
//     _messageController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../Model/chatModel.dart';
import '../../Model/my_ride_model.dart';
import '../../utils/constant.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  final String userType;
  final String? contactId;
  final String contactName;
  final String contactEmail;
  final String bookingId;

  const ChatScreen({
    Key? key,
    required this.userId,
    required this.userType,
    this.contactId,
    required this.bookingId,
    required this.contactName,
    required this.contactEmail,
  }) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<Messages> messages = [];
  bool isLoading = true;
  bool isSending = false;
  String? conversationId;
  String? currentContactId;
  Timer? _refreshTimer;
  late MyRideModel model;

  @override
  void initState() {
    super.initState();
    currentContactId = widget.contactId;
    _loadConversation();
    _startAutoRefresh();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted && currentContactId != null) {
        _loadConversation(showLoader: false);
      }
    });
  }

  Future<void> _saveContactId(String contactId) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String contactKey = 'contact_id_${widget.bookingId}';
      await prefs.setString(contactKey, contactId);
      print('Saved contactId: $contactId for key: $contactKey');
    } catch (e) {
      print('Error saving contactId: $e');
    }
  }

  Future<void> _loadConversation({bool showLoader = true}) async {
    if (currentContactId == null) {
      if (showLoader && mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    if (showLoader && mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      var headers = {
        'Cookie': 'ci_session=59b771d0f7d87a20ab4d0222b47fbe1dc0195f59'
      };
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://developmentalphawizz.com/eco_rider/api/Authentication/getConversation'),
      );
      request.fields.addAll({
        'user_id': widget.userId,
        'user_type': widget.userType,
        'contact_id': currentContactId!,
        'booking_id': widget.bookingId,
      });
      print('getconverstaion____________ ${request.fields}');
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print('Conversation response: $responseBody');
        Map<String, dynamic> jsonResponse = json.decode(responseBody);

        ChatModel chatModel = ChatModel.fromJson(jsonResponse);

        if (mounted) {
          setState(() {
            if (chatModel.data?.messages != null) {
              messages = chatModel.data!.messages!;
            }
            if (chatModel.data?.conversation?.id != null) {
              conversationId = chatModel.data!.conversation!.id;
            }
            if (showLoader) {
              isLoading = false;
            }
          });

          // Har baar scroll to bottom (chahe showLoader true ho ya false)
          _scrollToBottom();
        }
      } else {
        if (mounted && showLoader) {
          setState(() {
            isLoading = false;
          });
          _showError('Failed to load conversation: ${response.reasonPhrase}');
        }
      }
    } catch (e) {
      print('Error loading conversation: $e');
      if (mounted && showLoader) {
        setState(() {
          isLoading = false;
        });
        _showError('Error loading conversation: $e');
      }
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    String messageText = _messageController.text.trim();
    _messageController.clear();

    // Sirf send button ko loading state mein dalo
    if (mounted) {
      setState(() {
        isSending = true;
      });
    }

    try {
      var headers = {
        'Cookie': 'ci_session=90a9cba4ff143f0c012fecf2393ca9e394f36bf9'
      };
      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://developmentalphawizz.com/eco_rider/api/Authentication/create_conversation'),
      );
      Map<String, String> fields = {
        'user_id': curUserId.toString(),
        'user_type': widget.userType,
        'message': messageText,
        'name': widget.contactName,
        'email': widget.contactEmail,
        'booking_id': widget.bookingId,
      };
      print('createconversation_________________${fields}______');

      if (currentContactId != null) {
        fields['contact_id'] = currentContactId!;
      }

      request.fields.addAll(fields);
      print('Sending message: ${request.fields}');
      request.headers.addAll(headers);

      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        String responseBody = await response.stream.bytesToString();
        print('Message sent response: $responseBody');

        Map<String, dynamic> jsonResponse = json.decode(responseBody);

        if (jsonResponse['data'] != null &&
            jsonResponse['data']['contact_id'] != null) {
          String newContactId = jsonResponse['data']['contact_id'].toString();

          // Save the contactId for future use
          await _saveContactId(newContactId);

          if (mounted) {
            setState(() {
              currentContactId = newContactId;
            });
          }
        }

        // Background mein conversation load karo without loader
        await _loadConversation(showLoader: false);
      } else {
        _showError('Failed to send message: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Error sending message: $e');
      _showError('Error sending message: $e');
    } finally {
      // Sirf send button ki loading state band karo
      if (mounted) {
        setState(() {
          isSending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            _scrollController.hasClients &&
            _scrollController.position.hasContentDimensions) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatTimestamp(String? timestamp) {
    if (timestamp == null) return '';
    try {
      DateTime dateTime = DateTime.parse(timestamp);
      return '${dateTime.day} ${_getMonthName(dateTime.month)}, ${_formatTime(dateTime)}';
    } catch (e) {
      return timestamp;
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  String _formatTime(DateTime dateTime) {
    int hour = dateTime.hour;
    String period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    String minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute $period';
  }

  bool _isMyMessage(Messages message) {
    return message.senderType?.toLowerCase() == widget.userType.toLowerCase() &&
        message.senderId == widget.userId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF25019),
      body: Column(
        children: [
          // ── HEADER ───────────────────────────────────────────────────
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(20),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(Icons.arrow_back_ios,
                          color: Colors.white, size: 20),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Chat',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 28),
                ],
              ),
            ),
          ),
          // ── CHAT BODY ─────────────────────────────────────────────────
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF2F2F7),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
              ),
              child: Column(
                children: [
                  // ── MESSAGES LIST ──────────────────────────────────────
                  Expanded(
                    child: isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFF25019),
                            ),
                          )
                        : messages.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.chat_bubble_outline,
                                        size: 48, color: Colors.grey[400]),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No messages yet.\nSay hello! 👋',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.only(
                                  left: 16,
                                  right: 16,
                                  top: 12,
                                  bottom: 8,
                                ),
                                itemCount: messages.length,
                                itemBuilder: (context, index) {
                                  final msg = messages[index];
                                  final isMe = _isMyMessage(msg);
                                  final bool showSenderName = !isMe &&
                                      (index == 0 ||
                                          _isMyMessage(messages[index - 1]));

                                  return Column(
                                    crossAxisAlignment: isMe
                                        ? CrossAxisAlignment.end
                                        : CrossAxisAlignment.start,
                                    children: [
                                      if (showSenderName)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: 12, bottom: 2, top: 6),
                                          child: Text(
                                            widget.contactName,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey[600],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      Align(
                                        alignment: isMe
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft,
                                        child: Container(
                                          margin: EdgeInsets.only(
                                            top: 2,
                                            bottom: 2,
                                            left: isMe ? 60 : 0,
                                            right: isMe ? 0 : 60,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 10,
                                            horizontal: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isMe
                                                ? const Color(0xFFF25019)
                                                : Colors.white,
                                            borderRadius: BorderRadius.only(
                                              topLeft:
                                                  const Radius.circular(18),
                                              topRight:
                                                  const Radius.circular(18),
                                              bottomLeft: isMe
                                                  ? const Radius.circular(18)
                                                  : const Radius.circular(4),
                                              bottomRight: isMe
                                                  ? const Radius.circular(4)
                                                  : const Radius.circular(18),
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.07),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment: isMe
                                                ? CrossAxisAlignment.end
                                                : CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                msg.message ?? '',
                                                style: TextStyle(
                                                  color: isMe
                                                      ? Colors.white
                                                      : Colors.black87,
                                                  fontSize: 15,
                                                  height: 1.3,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    _formatTimestamp(
                                                        msg.timestamp),
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: isMe
                                                          ? Colors.white70
                                                          : Colors.grey[400],
                                                    ),
                                                  ),
                                                  if (isMe) ...[
                                                    const SizedBox(width: 4),
                                                    const Icon(
                                                      Icons.done_all,
                                                      size: 14,
                                                      color: Colors.white70,
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                  ),
                  // ── INPUT BAR ──────────────────────────────────────────
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              enabled: !isSending,
                              maxLines: null,
                              keyboardType: TextInputType.multiline,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: "Type a message...",
                                hintStyle: TextStyle(color: Colors.grey[400]),
                                filled: true,
                                fillColor: const Color(0xFFF2F2F7),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 10,
                                ),
                              ),
                              onSubmitted: (_) => _sendMessage(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: isSending ? null : _sendMessage,
                            child: Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: isSending
                                    ? Colors.grey[400]
                                    : const Color(0xFFF25019),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFF25019)
                                        .withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: isSending
                                  ? const Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.send_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
