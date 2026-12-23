import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/provider/category_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/category/service_card_view.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/widget/category_widget.dart';
import 'package:provider/provider.dart';

import '../home/widget/category_shimmer.dart';

class ServiceViewScreen extends StatelessWidget {
  final bool isHomePage;
  static const int homeCategoryLimit = 6;

  const ServiceViewScreen({Key? key, required this.isHomePage}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, child) {
        final list = categoryProvider.serviceCategoryList;
        if (list.isEmpty) {
          return const CategoryShimmer();
        }

        if (isHomePage) {
          final count = list.length > homeCategoryLimit
              ? homeCategoryLimit
              : list.length;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: count,
            itemBuilder: (context, index) {
              return InkWell(
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ServiceCardView(
                        isBrand: false,
                        id: list[index].id.toString(),
                        name: list[index].name,
                      ),
                    ),
                  );
                },
                child: CategoryWidget(category: list[index]),
              );
            },
          );
        }

        return SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ServiceCardView(
                        isBrand: false,
                        id: list[index].id.toString(),
                        name: list[index].name,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: CategoryWidget(category: list[index]),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
