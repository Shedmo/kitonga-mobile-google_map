import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/models/eCommerce/order/delivery_details/delivery_method_model.dart';
import 'package:ready_ecommerce/models/eCommerce/order/delivery_details/shopDetails_model.dart';

class DeliveryProvider with ChangeNotifier {
  bool _isLoading = false;
  Delivery? _delivery;
   String _baseUrl = AppConstants.deliveries;

  bool get isLoading => _isLoading;
  Delivery? get delivery => _delivery;

  void setShopDetails(ShopDetails shopDetails) {
    notifyListeners();
  }

  void setProductDetails(ProductDetails product) {
    notifyListeners();
  }

  void setDeliveryDetails(Delivery delivery) {
    _delivery = delivery;
    notifyListeners();
  }

  Future<Delivery?> fetchDeliveryDetails(
      Map<String, dynamic> requestData) async {
    _isLoading = true;
    notifyListeners();

    Delivery? delivery;

    final Uri url = Uri.parse(AppConstants.delivery);

    try {
      print('Sending request to: $url');
      print('Request Data: $requestData');

      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: json.encode(requestData),
          )
          .timeout(const Duration(seconds: 10));

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        if (response.body.isEmpty) {
          print('Error: Empty response body.');
          return null;
        }

        final responseData = json.decode(response.body);

        if (responseData == null || responseData['data'] == null) {
          print('Error: No "data" in response.');
          return null;
        }

        final data = responseData['data'];

        if (data is! Map<String, dynamic>) {
          print('Error: Invalid "data" format.');
          return null;
        }

        delivery = Delivery.fromJson(data);
        _delivery = delivery;

        print('Delivery: Total Price: ${delivery.totalPrice}, '
            'Message: ${delivery.message}, '
            'Arrival Date: ${delivery.arrival_date}, '
            'Days: ${delivery.num_of_days}');
      } else {
        print('Server responded with status code: ${response.statusCode}');
      }
    } on SocketException catch (e) {
      print('Network error: ${e.message}');
    } on TimeoutException {
      print('Error: Request timed out. Please try again.');
    } catch (e) {
      print('Unexpected error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    return delivery;
  }

Future<List<Delivery>> fetchDeliveryOptions() async {
  final response = await http.get(Uri.parse('$_baseUrl/deliveries'));

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    if (data['status'] == 'success') {
      final List<dynamic> deliveryData = data['data'];
      return deliveryData.map((json) => Delivery.fromJson(json)).toList();
    } else {
      throw Exception(data['message'] ?? 'Failed to fetch delivery options');
    }
  } else {
    throw Exception('Failed to load delivery options');
  }
}

}

class Delivery {
  final double totalPrice;
  final String message;
  final String num_of_days;
  final String arrival_date;

  Delivery(
      {required this.totalPrice,
      required this.message,
      required this.arrival_date,
      required this.num_of_days});

  factory Delivery.fromJson(Map<String, dynamic> json) {
    return Delivery(
      totalPrice: double.tryParse(json['total_price'] ?? '0') ?? 0.0,
      message: json['message'] ?? '',
      arrival_date: json['arrival_date'] ?? '',
      num_of_days: json['num_of_days'] ?? '',
    );
  }
}



