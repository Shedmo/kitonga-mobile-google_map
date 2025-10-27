import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/models/eCommerce/order/delivery_details/shopDetails_model.dart';

class ShopProvider with ChangeNotifier {
  bool _isLoading = false;
  ShopDetails? _shop;

  bool get isLoading => _isLoading;
  ShopDetails? get shop => _shop;

  Future<void> fetchShopDetails(int shopId) async {
  _isLoading = true;
  notifyListeners();

  final url = '${AppConstants.shopDetails}/$shopId';
  print('Fetching shop details from URL: $url');

  try {
    final response = await http.get(Uri.parse(url));

    print('Response Status Code: ${response.statusCode}');
    print('Response Body Shop: ${response.body}');

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final data = responseData['data'];

      print('Extracted Data: $data');

      _shop = ShopDetails.fromJson(data);
      print('Parsed Shop Details: $_shop');
    } else {
      _shop = null;
      print('Failed to fetch shop details. Status Code: ${response.statusCode}');
    }
  } catch (e) {
    _shop = null;
    print('Error fetching shop details: $e');
  }

  _isLoading = false;
  notifyListeners();
}

}
