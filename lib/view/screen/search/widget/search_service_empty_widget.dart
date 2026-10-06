import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';

class SearchServiceEmptyWidget extends StatelessWidget {
  const SearchServiceEmptyWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppEmptyView(
      icon: Icons.search_off_rounded,
      title: getTranslated('sorry', context),
      message: getTranslated('no_service_found', context) ?? 'No service found',
    );
  }
}
