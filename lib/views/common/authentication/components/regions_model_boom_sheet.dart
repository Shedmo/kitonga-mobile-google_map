import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:ready_ecommerce/components/ecommerce/custom_search_field.dart';
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/config/app_text_style.dart';

class RegionModelBottomSheet extends StatefulWidget {
  final Function(Map<String, dynamic> region) onChangeRegion;

  const RegionModelBottomSheet({
    super.key,
    required this.onChangeRegion,
  });

  @override
  State<RegionModelBottomSheet> createState() => _RegionModelBottomSheetState();
}

class _RegionModelBottomSheetState extends State<RegionModelBottomSheet> {
  final controller = TextEditingController();
  List<Map<String, dynamic>> filteredList = [];
  List<Map<String, dynamic>> regionList = [];

  @override
  void initState() {
    super.initState();
    loadRegions();
  }

  void loadRegions() async {
    final response = await http.get(Uri.parse(AppConstants.regions));

    if (response.statusCode == 200) {
      try {
        Map<String, dynamic> responseBody = jsonDecode(response.body);
        if (responseBody.containsKey('data') && responseBody['data'] is List) {
          List<Map<String, dynamic>> convertedList =
              List<Map<String, dynamic>>.from(responseBody['data']);

          setState(() {
            regionList = convertedList;
            filteredList = convertedList;
          });
        } else {
          print('No regions found or data is not a list');
        }
      } catch (e) {
        print('Error decoding response: $e');
      }
    } else {
      print('Failed to load regions: ${response.statusCode}');
    }
  }

  void filterRegions(String query) {
    setState(() {
      filteredList = regionList
          .where((region) =>
              region['region_name'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ListView.builder(
          padding: EdgeInsets.only(top: 46.h),
          itemCount: filteredList.length,
          itemBuilder: (context, index) {
            return ListTile(
              title: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text(filteredList[index]['region_name'],
                    style: AppTextStyle(context).bodyText),
              ),
              onTap: () {
                widget.onChangeRegion(filteredList[index]);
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
            name: 'Region',
            hintText: 'Search Region',
            textInputType: TextInputType.text,
            controller: controller,
            widget: null,
            onChanged: (value) {
              filterRegions(value!);
            },
          ),
        ),
      ],
    );
  }
}
