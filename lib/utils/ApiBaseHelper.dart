import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:http/http.dart';

import 'constant.dart';

String token =
    """eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpYXQiOjE2NDQzMjQ4NzQsImlzcyI6ImVLYXJ0IiwiZXhwIjoxNjQ0MzI2Njc0LCJzdWIiOiJlS2FydCBBdXRoZW50aWNhdGlvbiJ9.nTlLPjNNJIQJaoCw8CSJKbC51AM-Qgm2mnlZAy1Dozc""";
Map<String, String> get headers => {
      'Cookie': 'ci_session=3a2ad9ed3b163b1b2873213952605317b83816b3',
    };

class ApiException implements Exception {
  ApiException(this.errorMessage);

  String errorMessage;

  @override
  String toString() {
    return errorMessage;
  }
}

class ApiBaseHelper {
  Future<dynamic> postAPICall(Uri url, var param) async {
    var responseJson;
    try {
      print("API : $url \n parameter : $param   \n ");
      final response = await post(url, body: param, headers: {
        'Accept': 'application/json',
      }).timeout(Duration(seconds: timeOut));
      print(
          "API : $url \n parameter : $param   \n response:  ${response.body.toString()}yuj ");
      responseJson = _response(response);
    } on SocketException {
      return {"status": false, "message": "No Internet Connection"};
      throw FetchDataException('getTranslated(context, "NO_INTERNET")!');
    } on TimeoutException {
      return {
        "status": false,
        "message": "Something went wrong, try again later"
      };
      throw FetchDataException('Something went wrong, try again later');
    } on Exception {
      return {"status": false, "message": "Something went wrong"};
    }
    return responseJson;
  }

  Future<dynamic> postMultipartAPICall(Uri url, Map<String, String> fields,
      List<Map<String, dynamic>> files) async {
    var responseJson;
    log('${url}');
    log('${fields}');

    try {
      var request = MultipartRequest('POST', url);

      // Add fields to the request
      request.fields.addAll(fields);
      if (files.isNotEmpty) {
        for (var i = 0; i < files.length; i++) {
          request.files.add(await MultipartFile.fromPath(
              files[i]['key'], files[i]['filePath']));
        }
      }
      request.headers.addAll(headers);
      // Send the request
      var response = await request.send().timeout(Duration(seconds: 50));
      // Read the response
      var responseString = await response.stream.bytesToString();
      log(responseString);

      responseJson = _response(Response(responseString, response.statusCode));
    } on SocketException catch (e) {
      throw ApiException('No Internet connection');
    } on TimeoutException {
      throw ApiException('Something went wrong, Server not Responding');
    } on Exception catch (e) {
      throw ApiException('Something Went wrong with ${e.toString()}');
    }

    return responseJson;
  }

  Future<dynamic> getAPICall(
    Uri url,
  ) async {
    var responseJson;
    try {
      print("API : $url \n    ");
      final response = await get(url, headers: {
        'Accept': 'application/json',
      }).timeout(Duration(seconds: timeOut));
      print("API : $url    \n response:  ${response.body.toString()}yuj ");
      responseJson = _response(response);
    } on SocketException {
      throw FetchDataException('getTranslated(context, "NO_INTERNET")!');
    } on TimeoutException {
      throw FetchDataException('Something went wrong, try again later');
    }
    return responseJson;
  }

  dynamic _response(Response response) {
    switch (response.statusCode) {
      case 200:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
      case 400:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
      case 401:
      case 403:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
      case 500:
      default:
        var responseJson = json.decode(response.body.toString());
        return responseJson;
    }
  }
}

class CustomException implements Exception {
  final _message;
  final _prefix;
  CustomException([this._message, this._prefix]);
  String toString() {
    return "$_prefix$_message";
  }
}

class FetchDataException extends CustomException {
  FetchDataException([message])
      : super(message, "Error During Communication: ");
}

class BadRequestException extends CustomException {
  BadRequestException([message]) : super(message, "Invalid Request: ");
}

class UnauthorisedException extends CustomException {
  UnauthorisedException([message]) : super(message, "Unauthorised: ");
}

class InvalidInputException extends CustomException {
  InvalidInputException([message]) : super(message, "Invalid Input: ");
}
