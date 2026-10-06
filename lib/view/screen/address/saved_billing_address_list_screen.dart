import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/order_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/app_state_views.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/address/widget/address_list_screen.dart';
import 'package:provider/provider.dart';

import 'add_new_address_screen.dart';

class SavedBillingAddressListScreen extends StatelessWidget {
  const SavedBillingAddressListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Provider.of<ProfileProvider>(context, listen: false).initAddressList();
    Provider.of<ProfileProvider>(context, listen: false)
        .initAddressTypeList(context);
    return Scaffold(
      backgroundColor: AppColors.background(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (BuildContext context) =>
                const AddNewAddressScreen(isBilling: true))),
        backgroundColor: ColorResources.getPrimary(context),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      appBar:
          AppBar(title: Text(getTranslated('BILLING_ADDRESS_LIST', context)!)),
      body: SafeArea(child: Consumer<ProfileProvider>(
        builder: (context, profile, child) {
          return SingleChildScrollView(
            child: Column(
              children: [
                profile.billingAddressList.isNotEmpty
                    ? SizedBox(
                        child: ListView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: profile.billingAddressList.length,
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return InkWell(
                              onTap: () {
                                // Provider.of<AuthProvider>(context, listen: false).getAuthID();
                                Provider.of<AuthProvider>(context,
                                        listen: false)
                                    .saveIndex(index.toString());
                                print("object On Tap $index");
                                Provider.of<OrderProvider>(context,
                                        listen: false)
                                    .setAddressIndex(index);
                                Provider.of<OrderProvider>(context,
                                        listen: false)
                                    .setBillingAddressIndex(index);
                                Provider.of<OrderProvider>(context,
                                        listen: false)
                                    .setBillingAddressIndex(index);
                                Navigator.pop(context);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: Dimensions.paddingSizeDefault),
                                child: Container(
                                  margin: const EdgeInsets.only(
                                      top: Dimensions.paddingSizeSmall),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusLarge),
                                    color: AppColors.surface(context),
                                    boxShadow: AppColors.cardShadow(context),
                                    border: index ==
                                            Provider.of<OrderProvider>(context)
                                                .billingAddressIndex
                                        ? Border.all(
                                            width: 2,
                                            color:
                                                Theme.of(context).primaryColor)
                                        : Border.all(
                                            color: AppColors.outline(context)),
                                  ),
                                  child: AddressListPage(
                                      address:
                                          profile.billingAddressList[index]),
                                ),
                              ),
                            );
                          },
                        ),
                      )
                    : Container(
                        alignment: Alignment.center,
                        margin: const EdgeInsets.only(
                            bottom: Dimensions.paddingSizeLarge),
                        child: const AppEmptyView(
                            icon: Icons.location_off_outlined),
                      )
              ],
            ),
          );
        },
      )),
    );
  }
}
