import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/models/eCommerce/currency/currency_model.dart';
import 'package:ready_ecommerce/utils/global_function.dart';

class ForexService {
  Future<List<CurrencyExchange>> fetchExchangeRates(BuildContext context) async {
    try {
      final response = await http.get(Uri.parse(AppConstants.bureau));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Fetched data: $data');

        if (data is Map && data['data'] is List) {
          return (data['data'] as List)
              .map((item) => CurrencyExchange.fromJson(item))
              .toList();
        } else {
          _showErrorSnackbar(context, 'Failed to fetch exchange rates: Unexpected response format');
          return [];  // Return an empty list instead of throwing an exception
        }
      } else {
        _showErrorSnackbar(context, 'Failed to fetch exchange rates');
        return [];  // Return an empty list instead of throwing an exception
      }
    } catch (e) {
      _showErrorSnackbar(context, 'Failed to fetch exchange rates');
      return [];  // Return an empty list instead of throwing an exception
    }
  }

  void _showErrorSnackbar(BuildContext context, String message) async {
    for (int i = 0; i < 3; i++) {
      GlobalFunction.showCustomSnackbar(
        message: message,
        isSuccess: false,
      );

      // Wait for 2 seconds before showing the next toast
      await Future.delayed(Duration(seconds: 2));
    }
  }
}
