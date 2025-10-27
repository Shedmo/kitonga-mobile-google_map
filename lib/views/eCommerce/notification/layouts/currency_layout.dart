import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ready_ecommerce/components/ecommerce/custom_search_field.dart';
import 'package:ready_ecommerce/config/app_constants.dart';
import 'package:ready_ecommerce/config/app_text_style.dart';
import 'package:ready_ecommerce/config/theme.dart';
import 'package:ready_ecommerce/generated/l10n.dart';
import 'package:ready_ecommerce/services/common/hive_service_provider.dart';

class CurrencyLayout extends ConsumerStatefulWidget {
  const CurrencyLayout({super.key});
  static TextEditingController searchController = TextEditingController();
  @override
  ConsumerState<CurrencyLayout> createState() => _CurrencyLayoutState();
}

class _CurrencyLayoutState extends ConsumerState<CurrencyLayout> {
  List<Map<String, dynamic>> filteredCurrencyList = [];
  @override
  void initState() {
    filteredCurrencyList = currencyList;
    initCurrency();
    super.initState();
  }

  void initCurrency() async {
    ref.read(hiveServiceProvider).getAppLocal().then((appLocal) {
      if (appLocal == null) {
        ref.read(hiveServiceProvider).saveAppLocal(local: 'TZS').whenComplete(
            () => debugPrint('Initial currency is saved on local'));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors(context).accentColor,
      appBar: AppBar(
        toolbarHeight: 70.h,
        title: CustomSearchField(
          name: 'Search',
          hintText: S.of(context).searchCountryName,
          textInputType: TextInputType.text,
          controller: CurrencyLayout.searchController,
          widget: const SizedBox(),
          onChanged: (value) {
            filterCurrencies(value.toString());
          },
        ),
      ),
      body: Container(
        margin: EdgeInsets.only(top: 8.h),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ListView.builder(
          padding: EdgeInsets.symmetric(horizontal: 16.h, vertical: 16.h),
          itemCount: filteredCurrencyList.length,
          itemBuilder: ((context, index) => Padding(
                padding: EdgeInsets.only(bottom: 8.h),
                child: _buildCurrencyCard(
                  index,
                  context,
                  filteredCurrencyList[index]['currencyCode'],
                ),
              )),
        ),
      ),
    );
  }

  Widget _buildCurrencyCard(int index, BuildContext context, String currencyCode) {
    return ValueListenableBuilder(
        valueListenable: Hive.box(AppConstants.appSettingsBox).listenable(),
        builder: (context, box, _) {
          final savedCurrency = box.get(AppConstants.appLocal);
          return Material(
            color: colors(context).accentColor,
            borderRadius: BorderRadius.circular(5.r),
            child: Consumer(builder: (context, ref, _) {
              return InkWell(
                borderRadius: BorderRadius.circular(5.r),
                onTap: () {
                  ref.read(hiveServiceProvider).saveAppLocal(local: currencyCode);
                },
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3.r),
                              child: CachedNetworkImage(
                                imageUrl: filteredCurrencyList[index]['flag'],
                                width: 40.w,
                              ),
                            ),
                            Gap(20.w),
                            Text(
                              filteredCurrencyList[index]['name'],
                              style: AppTextStyle(context).bodyText,
                            )
                          ],
                        ),
                      ),
                      if (savedCurrency != null && savedCurrency == currencyCode) ...[
                        SizedBox(
                          height: 20.h,
                          width: 20.w,
                          child: Checkbox(
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              fillColor: WidgetStateProperty.all(
                                  colors(context).primaryColor),
                              visualDensity: VisualDensity.compact,
                              value: true,
                              onChanged: (value) {}),
                        )
                      ]
                    ],
                  ),
                ),
              );
            }),
          );
        });
  }

  void filterCurrencies(String query) {
    setState(() {
      filteredCurrencyList = currencyList
          .where((currency) =>
              currency['name'].toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  static List<Map<String, dynamic>> currencyList = [
    {
      "name": "US Dollar",
      "flag": "https://flagdownload.com/wp-content/uploads/Flag_of_United_States-1024x539.png",
      "currencyCode": "USD",
    },
    {
      "name": "Tanzanian Shilling",
      "flag": "https://flagdownload.com/wp-content/uploads/Flag_of_Tanzania-128x85.png",
      "currencyCode": "TZS",
    },
    {
      "name": "Euro",
      "flag": "https://flagdownload.com/wp-content/uploads/Flag_of_France_Flat_Wavy-1024x785.png",
      "currencyCode": "EUR",
    },
    {
      "name": "Saudi Riyal",
      "flag": "https://flagdownload.com/wp-content/uploads/Flag_of_Saudi_Arabia-1024x683.png",
      "currencyCode": "SAR",
    },
    {
      "name": "Bangladeshi Taka",
      "flag": "https://flagdownload.com/wp-content/uploads/Flag_of_Bangladesh-1024x613.png",
      "currencyCode": "BDT",
    },
  ];
}
