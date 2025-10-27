import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/components/ecommerce/custom_search_field.dart';
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/config/app_text_style.dart';

class DistrictModelBottomSheet extends StatefulWidget {
  final Function(Map<String, dynamic> district)
      onChangeDistrict; 
  final String region; 

  const DistrictModelBottomSheet({
    super.key,
    required this.onChangeDistrict,
    required this.region, required Null Function(dynamic region) onChangeRegion, 
  });

  @override
  State<DistrictModelBottomSheet> createState() =>
      _DistrictModelBottomSheetState();
}

class _DistrictModelBottomSheetState extends State<DistrictModelBottomSheet> {
  final TextEditingController controller =
      TextEditingController(); 
  List<Map<String, dynamic>> filteredList = []; 
  List<Map<String, dynamic>> districtList = []; 

  @override
  void initState() {
    super.initState();
    loadDistricts(); 
  }

  void loadDistricts() async {
    final String apiUrl =
        '${AppConstants.discrits}/${widget.region}'; 

    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      try {
        Map<String, dynamic> responseBody = jsonDecode(response.body);

        if (responseBody.containsKey('data') && responseBody['data'] is List) {
          List<Map<String, dynamic>> convertedList =
              List<Map<String, dynamic>>.from(responseBody['data']);

          setState(() {
            districtList = convertedList;
            filteredList =
                convertedList; 
          });
        } else {
          print('No districts found or data is not a list');
        }
      } catch (e) {
        print('Error decoding response: $e');
      }
    } else {
      print('Failed to load districts: ${response.statusCode}');
    }
  }

  void filterDistricts(String query) {
    setState(() {
      filteredList = districtList
          .where((district) => district['branch_name']
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView.builder(
          padding: EdgeInsets.only(
              top: 46.h), 
          itemCount: filteredList.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text(
                  filteredList[index]
                      ['branch_name'], 
                  style: AppTextStyle(context).bodyText,
                ),
              ),
              onTap: () {
               widget.onChangeDistrict({
    'district_name': filteredList[index]['branch_name']
  });
                Navigator.pop(context); 
              },
            );
          },
        ),

        Positioned(
          top: 8.h,
          left: 16.w,
          right: 16.w,
          child: CustomSearchField(
            name: 'District',
            hintText: 'Search District',
            textInputType: TextInputType.text,
            controller: controller,
            widget: null,
            onChanged: (value) {
              filterDistricts(value!); 
            },
          ),
        ),
      ],
    );
  }
}
