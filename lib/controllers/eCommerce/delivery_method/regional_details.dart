import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/config/app_constants.dart';

import '../../../models/eCommerce/order/delivery_details/regionDetails.dart';

class RegionController with ChangeNotifier {
  RegionDetails? _region;

  RegionDetails? get region => _region;

 Future<void> fetchRegionDetails(int regionId) async {
  final url = '${AppConstants.regions}/$regionId';
  print('Fetching region details from URL: $url');

  try {
    final response = await http.get(Uri.parse(url));

    print('Response Status Code: ${response.statusCode}');
    print('Response Body Region: ${response.body}');

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final data = responseData['data'];

      print('Extracted Data: $data');

      _region = RegionDetails.fromJson(data);
      print('Parsed Region Details: $_region');

      notifyListeners();
    } else {
      print('Failed to fetch region details. Status Code: ${response.statusCode}');
    }
  } catch (e) {
    print("Error fetching region details: $e");
  }
}

}
