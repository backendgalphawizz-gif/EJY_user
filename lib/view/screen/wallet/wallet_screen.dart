// import 'package:flutter/material.dart';
// import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
// import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
// import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
// import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
// import 'package:flutter_sixvalley_ecommerce/provider/theme_provider.dart';
// import 'package:flutter_sixvalley_ecommerce/provider/wallet_transaction_provider.dart';
// import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
// import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
// import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
// import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
// import 'package:flutter_sixvalley_ecommerce/view/basewidget/not_loggedin_widget.dart';
// import 'package:flutter_sixvalley_ecommerce/view/screen/wallet/widget/send_money_screen.dart';
// import 'package:flutter_sixvalley_ecommerce/view/screen/wallet/widget/transaction_list_view.dart';
// import 'package:provider/provider.dart';
// import 'package:shimmer/shimmer.dart';
//
// import '../withdraw_request/withdrawscreen.dart';
//
// class WalletScreen extends StatelessWidget {
//   final bool isBacButtonExist;
//   const WalletScreen({Key? key, this.isBacButtonExist = true})
//       : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final ScrollController scrollController = ScrollController();
//     bool darkMode =
//         Provider.of<ThemeProvider>(context, listen: false).darkTheme;
//     bool isFirstTime = true;
//     bool isGuestMode =
//         !Provider.of<AuthProvider>(context, listen: false).isLoggedIn();
//     if (isFirstTime) {
//       if (!isGuestMode) {
//         Provider.of<ProfileProvider>(context, listen: false)
//             .getUserInfo(context);
//         Provider.of<WalletTransactionProvider>(context, listen: false)
//             .getTransactionList(context, 1);
//       }
//
//       isFirstTime = false;
//     }
//
//     return Scaffold(
//         backgroundColor: ColorResources.getIconBg(context),
//         body: RefreshIndicator(
//           color: Theme.of(context).cardColor,
//           backgroundColor: Theme.of(context).primaryColor,
//           onRefresh: () async {
//             Provider.of<WalletTransactionProvider>(context, listen: false)
//                 .getTransactionList(context, 1, reload: true);
//           },
//           child: CustomScrollView(
//             controller: scrollController,
//             slivers: [
//               SliverAppBar(
//                 floating: true,
//                 pinned: true,
//                 iconTheme:
//                     IconThemeData(color: ColorResources.getTextTitle(context)),
//                 backgroundColor: Theme.of(context).cardColor,
//                 title: Text(
//                   getTranslated('wallet', context)! + "",
//                   style: TextStyle(color: ColorResources.getTextTitle(context)),
//                 ),
//               ),
//               SliverToBoxAdapter(
//                 child: Column(
//                   children: [
//                     isGuestMode
//                         ? const NotLoggedInWidget()
//                         : Column(
//                             children: [
//                               Consumer<WalletTransactionProvider>(
//                                   builder: (context, profile, _) {
//                                 return Column(
//                                   children: [
//                                     // Row(
//                                     //   mainAxisAlignment:
//                                     //       MainAxisAlignment.spaceBetween,
//                                     //   children: [
//                                     //     Container(
//                                     //       height: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.85,
//                                     //       width: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.28,
//                                     //       padding: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       margin: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       decoration: BoxDecoration(
//                                     //         color:
//                                     //             Theme.of(context).primaryColor,
//                                     //         borderRadius: BorderRadius.circular(
//                                     //             Dimensions.paddingSizeSmall),
//                                     //         boxShadow: [
//                                     //           BoxShadow(
//                                     //               color: Colors.grey[
//                                     //                   darkMode ? 900 : 200]!,
//                                     //               spreadRadius: 0.5,
//                                     //               blurRadius: 0.3)
//                                     //         ],
//                                     //       ),
//                                     //       child: Center(
//                                     //         child: Row(
//                                     //           mainAxisAlignment:
//                                     //               MainAxisAlignment.center,
//                                     //           children: [
//                                     //             const SizedBox(
//                                     //               height: 10,
//                                     //             ),
//                                     //             Column(
//                                     //               mainAxisAlignment:
//                                     //                   MainAxisAlignment.center,
//                                     //               crossAxisAlignment:
//                                     //                   CrossAxisAlignment.center,
//                                     //               children: [
//                                     //                 SizedBox(
//                                     //                     width: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     height: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     child: Image.asset(
//                                     //                         Images.wallet)),
//                                     //                 const SizedBox(
//                                     //                   height: 10,
//                                     //                 ),
//                                     //                 Text("Fund Wallet",
//                                     //                     style: const TextStyle(
//                                     //                         fontWeight:
//                                     //                             FontWeight.w400,
//                                     //                         color: Colors.white,
//                                     //                         fontSize: Dimensions
//                                     //                             .fontSizeSmall)),
//                                     //                 const SizedBox(
//                                     //                   height: Dimensions
//                                     //                       .paddingSizeSmall,
//                                     //                 ),
//                                     //                 Text(
//                                     //                     PriceConverter.convertPrice(
//                                     //                         context,
//                                     //                         (profile.walletBalance!
//                                     //                                         .total_fund_wallet !=
//                                     //                                     null &&
//                                     //                                 profile.walletBalance!
//                                     //                                         .total_fund_wallet !=
//                                     //                                     null)
//                                     //                             ? profile
//                                     //                                     .walletBalance!
//                                     //                                     .total_fund_wallet ??
//                                     //                                 0
//                                     //                             : 0),
//                                     //                     style: const TextStyle(
//                                     //                         fontWeight:
//                                     //                             FontWeight.w700,
//                                     //                         color: Colors.white,
//                                     //                         fontSize: Dimensions
//                                     //                             .fontSizeDefault)),
//                                     //               ],
//                                     //             ),
//                                     //             const SizedBox(
//                                     //               width: Dimensions
//                                     //                   .iconSizeDefault,
//                                     //             ),
//                                     //           ],
//                                     //         ),
//                                     //       ),
//                                     //     ),
//                                     //     Container(
//                                     //       height: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.85,
//                                     //       width: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.28,
//                                     //       padding: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       margin: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       decoration: BoxDecoration(
//                                     //         color:
//                                     //             Theme.of(context).primaryColor,
//                                     //         borderRadius: BorderRadius.circular(
//                                     //             Dimensions.paddingSizeSmall),
//                                     //         boxShadow: [
//                                     //           BoxShadow(
//                                     //               color: Colors.grey[
//                                     //                   darkMode ? 900 : 200]!,
//                                     //               spreadRadius: 0.5,
//                                     //               blurRadius: 0.3)
//                                     //         ],
//                                     //       ),
//                                     //       child: Center(
//                                     //         child: Row(
//                                     //           mainAxisAlignment:
//                                     //               MainAxisAlignment.center,
//                                     //           children: [
//                                     //             const SizedBox(
//                                     //               height: 10,
//                                     //             ),
//                                     //             Column(
//                                     //               mainAxisAlignment:
//                                     //                   MainAxisAlignment.center,
//                                     //               crossAxisAlignment:
//                                     //                   CrossAxisAlignment.center,
//                                     //               children: [
//                                     //                 SizedBox(
//                                     //                     width: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     height: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     child: Icon(
//                                     //                       Icons.currency_rupee,
//                                     //                       color: Colors.white,
//                                     //                     )
//                                     //                     // Image.asset(
//                                     //                     //     Images.wallet)
//                                     //                     ),
//                                     //                 const SizedBox(
//                                     //                   height: 10,
//                                     //                 ),
//                                     //                 Container(
//                                     //                   height: 35,
//                                     //                   width: 100,
//                                     //                   decoration: BoxDecoration(
//                                     //                       color: const Color(
//                                     //                           0xFFEEF6FF),
//                                     //                       borderRadius: BorderRadius
//                                     //                           .circular(Dimensions
//                                     //                               .paddingSizeSmall)),
//                                     //                   child: Row(
//                                     //                     mainAxisAlignment:
//                                     //                         MainAxisAlignment
//                                     //                             .center,
//                                     //                     children: [
//                                     //                       InkWell(
//                                     //                         onTap: () {
//                                     //                           Navigator.push(
//                                     //                               context,
//                                     //                               MaterialPageRoute(
//                                     //                                   builder: (context) =>
//                                     //                                       SendMoneyScreen(
//                                     //                                         amount:
//                                     //                                             profile.walletBalance!.total_fund_wallet,
//                                     //                                       )));
//                                     //                         },
//                                     //                         // onTap: () => showModalBottomSheet(
//                                     //                         //     backgroundColor:
//                                     //                         //     Colors
//                                     //                         //         .transparent,
//                                     //                         //     isScrollControlled:
//                                     //                         //     true,
//                                     //                         //     context:
//                                     //                         //     context,
//                                     //                         //     builder: (_) => CustomEditDialog(
//                                     //                         //         "daily",
//                                     //                         //         profile
//                                     //                         //             .walletBalance!
//                                     //                         //             .total_daily_bonus)),
//                                     //                         child: Text(
//                                     //                             "Send Money",
//                                     //                             style: titilliumRegular.copyWith(
//                                     //                                 color: Theme.of(
//                                     //                                         context)
//                                     //                                     .primaryColor,
//                                     //                                 fontSize:
//                                     //                                     Dimensions
//                                     //                                         .fontSizeDefault)),
//                                     //                       ),
//                                     //                     ],
//                                     //                   ),
//                                     //                 ),
//                                     //                 const SizedBox(
//                                     //                   height: Dimensions
//                                     //                       .paddingSizeSmall,
//                                     //                 ),
//                                     //                 // Text(
//                                     //                 //     PriceConverter.convertPrice(
//                                     //                 //         context,
//                                     //                 //         (profile.walletBalance!
//                                     //                 //                         .total_fund_wallet !=
//                                     //                 //                     null &&
//                                     //                 //                 profile.walletBalance!
//                                     //                 //                         .total_fund_wallet !=
//                                     //                 //                     null)
//                                     //                 //             ? profile
//                                     //                 //                     .walletBalance!
//                                     //                 //                     .total_fund_wallet ??
//                                     //                 //                 0
//                                     //                 //             : 0),
//                                     //                 //     style: const TextStyle(
//                                     //                 //         fontWeight:
//                                     //                 //             FontWeight.w700,
//                                     //                 //         color: Colors.white,
//                                     //                 //         fontSize: Dimensions
//                                     //                 //             .fontSizeDefault)),
//                                     //               ],
//                                     //             ),
//                                     //             const SizedBox(
//                                     //               width: Dimensions
//                                     //                   .iconSizeDefault,
//                                     //             ),
//                                     //           ],
//                                     //         ),
//                                     //       ),
//                                     //     ),
//                                     //   ],
//                                     // ),
//                                     //
//                                     // SizedBox(
//                                     //   height: Dimensions.paddingSizeDefault,
//                                     // ),
//                                     Row(
//                                       mainAxisAlignment:
//                                           MainAxisAlignment.spaceBetween,
//                                       children: [
//                                         Container(
//                                           height: MediaQuery.of(context)
//                                                   .size
//                                                   .width /
//                                               2.85,
//                                           width: MediaQuery.of(context)
//                                                   .size
//                                                   .width /
//                                               2.28,
//                                           padding: const EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Dimensions.paddingSizeSmall),
//                                           margin: const EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Dimensions.paddingSizeSmall),
//                                           decoration: BoxDecoration(
//                                             color:
//                                                 Theme.of(context).primaryColor,
//                                             borderRadius: BorderRadius.circular(
//                                                 Dimensions.paddingSizeSmall),
//                                             boxShadow: [
//                                               BoxShadow(
//                                                   color: Colors.grey[
//                                                       darkMode ? 900 : 200]!,
//                                                   spreadRadius: 0.5,
//                                                   blurRadius: 0.3)
//                                             ],
//                                           ),
//                                           child: Center(
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.center,
//                                               children: [
//                                                 const SizedBox(
//                                                   height: 10,
//                                                 ),
//                                                 Column(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment.center,
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.center,
//                                                   children: [
//                                                     SizedBox(
//                                                         width: Dimensions
//                                                             .iconSizeDefault,
//                                                         height: Dimensions
//                                                             .iconSizeDefault,
//                                                         child: Image.asset(
//                                                             Images.wallet)),
//                                                     const SizedBox(
//                                                       height: 10,
//                                                     ),
//                                                     Text(
//                                                         getTranslated(
//                                                             'wallet_amount',
//                                                             context)!,
//                                                         style: const TextStyle(
//                                                             fontWeight:
//                                                                 FontWeight.w400,
//                                                             color: Colors.white,
//                                                             fontSize: Dimensions
//                                                                 .fontSizeSmall)),
//                                                     const SizedBox(
//                                                       height: Dimensions
//                                                           .paddingSizeSmall,
//                                                     ),
//                                                     Text(
//                                                         PriceConverter.convertPrice(
//                                                             context,
//                                                             (profile.walletBalance !=
//                                                                         null &&
//                                                                     profile.walletBalance!
//                                                                             .totalWalletBalance !=
//                                                                         null)
//                                                                 ? profile
//                                                                         .walletBalance!
//                                                                         .totalWalletBalance ??
//                                                                     0
//                                                                 : 0),
//                                                         style: const TextStyle(
//                                                             fontWeight:
//                                                                 FontWeight.w700,
//                                                             color: Colors.white,
//                                                             fontSize: Dimensions
//                                                                 .fontSizeDefault)),
//                                                   ],
//                                                 ),
//                                                 const SizedBox(
//                                                   width: Dimensions
//                                                       .iconSizeDefault,
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                         SizedBox(
//                                           height: Dimensions.paddingSizeSmall,
//                                         ),
//                                         Container(
//                                           height: MediaQuery.of(context)
//                                                   .size
//                                                   .width /
//                                               2.85,
//                                           width: MediaQuery.of(context)
//                                                   .size
//                                                   .width /
//                                               2.28,
//                                           padding: const EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Dimensions.paddingSizeSmall),
//                                           margin: const EdgeInsets.symmetric(
//                                               horizontal:
//                                                   Dimensions.paddingSizeSmall),
//                                           decoration: BoxDecoration(
//                                             color:
//                                                 Theme.of(context).primaryColor,
//                                             borderRadius: BorderRadius.circular(
//                                                 Dimensions.paddingSizeSmall),
//                                             boxShadow: [
//                                               BoxShadow(
//                                                   color: Colors.grey[
//                                                       darkMode ? 900 : 200]!,
//                                                   spreadRadius: 0.5,
//                                                   blurRadius: 0.3)
//                                             ],
//                                           ),
//                                           child: Center(
//                                             child: Row(
//                                               mainAxisAlignment:
//                                                   MainAxisAlignment.center,
//                                               children: [
//                                                 Column(
//                                                   mainAxisAlignment:
//                                                       MainAxisAlignment.center,
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.center,
//                                                   children: [
//                                                     SizedBox(
//                                                         width: Dimensions
//                                                             .iconSizeDefault,
//                                                         height: Dimensions
//                                                             .iconSizeDefault,
//                                                         child: Image.asset(
//                                                             Images
//                                                                 .loyaltyPoint)),
//                                                     const SizedBox(
//                                                       height: 10,
//                                                     ),
//                                                     Text('Add Wallet',
//                                                         // getTranslated(
//                                                         //     'total_daily_bonus',
//                                                         //     context)!,
//                                                         style: const TextStyle(
//                                                             fontWeight:
//                                                                 FontWeight.w400,
//                                                             color: Colors.white,
//                                                             fontSize: Dimensions
//                                                                 .fontSizeSmall)),
//                                                     const SizedBox(
//                                                       height: Dimensions
//                                                           .paddingSizeSmall,
//                                                     ),
//                                                     Text(
//                                                         PriceConverter.convertPrice(
//                                                             context,
//                                                             (profile.walletBalance !=
//                                                                         null &&
//                                                                     profile.walletBalance!
//                                                                             .totalWalletBalance !=
//                                                                         null)
//                                                                 ? profile
//                                                                         .walletBalance!
//                                                                         .total_daily_bonus ??
//                                                                     0
//                                                                 : 0),
//                                                         style: const TextStyle(
//                                                             fontWeight:
//                                                                 FontWeight.w700,
//                                                             color: Colors.white,
//                                                             fontSize: Dimensions
//                                                                 .fontSizeDefault)),
//                                                     InkWell(
//                                                       onTap: () => showModalBottomSheet(
//                                                           backgroundColor:
//                                                               Colors
//                                                                   .transparent,
//                                                           isScrollControlled:
//                                                               true,
//                                                           context: context,
//                                                           builder: (_) =>
//                                                               CustomEditDialog(
//                                                                   "daily",
//                                                                   profile
//                                                                       .walletBalance!
//                                                                       .total_daily_bonus)),
//                                                       child: Container(
//                                                         height: 35,
//                                                         width: 100,
//                                                         decoration: BoxDecoration(
//                                                             color: const Color(
//                                                                 0xFFEEF6FF),
//                                                             borderRadius:
//                                                                 BorderRadius.circular(
//                                                                     Dimensions
//                                                                         .paddingSizeSmall)),
//                                                         child: Row(
//                                                           mainAxisAlignment:
//                                                               MainAxisAlignment
//                                                                   .center,
//                                                           children: [
//                                                             InkWell(
//                                                               onTap: () => showModalBottomSheet(
//                                                                   backgroundColor:
//                                                                       Colors
//                                                                           .transparent,
//                                                                   isScrollControlled:
//                                                                       true,
//                                                                   context:
//                                                                       context,
//                                                                   builder: (_) => CustomEditDialog(
//                                                                       "daily",
//                                                                       profile
//                                                                           .walletBalance!
//                                                                           .total_daily_bonus)),
//                                                               child: Text(
//                                                                   "Withdraw",
//                                                                   style: titilliumRegular.copyWith(
//                                                                       color: Theme.of(
//                                                                               context)
//                                                                           .primaryColor,
//                                                                       fontSize:
//                                                                           Dimensions
//                                                                               .fontSizeDefault)),
//                                                             ),
//                                                           ],
//                                                         ),
//                                                       ),
//                                                     )
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//
//                                         // Container(
//                                         //   height: MediaQuery.of(context)
//                                         //           .size
//                                         //           .width /
//                                         //       2.85,
//                                         //   width: MediaQuery.of(context)
//                                         //           .size
//                                         //           .width /
//                                         //       2.28,
//                                         //   padding: const EdgeInsets.symmetric(
//                                         //       horizontal:
//                                         //           Dimensions.paddingSizeSmall),
//                                         //   margin: const EdgeInsets.symmetric(
//                                         //       horizontal:
//                                         //           Dimensions.paddingSizeSmall),
//                                         //   decoration: BoxDecoration(
//                                         //     color:
//                                         //         Theme.of(context).primaryColor,
//                                         //     borderRadius: BorderRadius.circular(
//                                         //         Dimensions.paddingSizeSmall),
//                                         //     boxShadow: [
//                                         //       BoxShadow(
//                                         //           color: Colors.grey[
//                                         //               darkMode ? 900 : 200]!,
//                                         //           spreadRadius: 0.5,
//                                         //           blurRadius: 0.3)
//                                         //     ],
//                                         //   ),
//                                         //   child: Center(
//                                         //     child: Row(
//                                         //       mainAxisAlignment:
//                                         //           MainAxisAlignment.center,
//                                         //       children: [
//                                         //         Column(
//                                         //           mainAxisAlignment:
//                                         //               MainAxisAlignment.center,
//                                         //           crossAxisAlignment:
//                                         //               CrossAxisAlignment.center,
//                                         //           children: [
//                                         //             SizedBox(
//                                         //                 width: Dimensions
//                                         //                     .iconSizeDefault,
//                                         //                 height: Dimensions
//                                         //                     .iconSizeDefault,
//                                         //                 child: Image.asset(
//                                         //                     Images
//                                         //                         .loyaltyPoint)),
//                                         //             const SizedBox(
//                                         //               height: 10,
//                                         //             ),
//                                         //             Text(
//                                         //                 getTranslated(
//                                         //                     'total_daily_bonus',
//                                         //                     context)!,
//                                         //                 style: const TextStyle(
//                                         //                     fontWeight:
//                                         //                         FontWeight.w400,
//                                         //                     color: Colors.white,
//                                         //                     fontSize: Dimensions
//                                         //                         .fontSizeSmall)),
//                                         //             const SizedBox(
//                                         //               height: Dimensions
//                                         //                   .paddingSizeSmall,
//                                         //             ),
//                                         //             Text(
//                                         //                 PriceConverter.convertPrice(
//                                         //                     context,
//                                         //                     (profile.walletBalance !=
//                                         //                                 null &&
//                                         //                             profile.walletBalance!
//                                         //                                     .totalWalletBalance !=
//                                         //                                 null)
//                                         //                         ? profile
//                                         //                                 .walletBalance!
//                                         //                                 .total_daily_bonus ??
//                                         //                             0
//                                         //                         : 0),
//                                         //                 style: const TextStyle(
//                                         //                     fontWeight:
//                                         //                         FontWeight.w700,
//                                         //                     color: Colors.white,
//                                         //                     fontSize: Dimensions
//                                         //                         .fontSizeDefault)),
//                                         //             InkWell(
//                                         //               onTap: () => showModalBottomSheet(
//                                         //                   backgroundColor:
//                                         //                       Colors
//                                         //                           .transparent,
//                                         //                   isScrollControlled:
//                                         //                       true,
//                                         //                   context: context,
//                                         //                   builder: (_) =>
//                                         //                       CustomEditDialog(
//                                         //                           "daily",
//                                         //                           profile
//                                         //                               .walletBalance!
//                                         //                               .total_daily_bonus)),
//                                         //               child: Container(
//                                         //                 height: 35,
//                                         //                 width: 100,
//                                         //                 decoration: BoxDecoration(
//                                         //                     color: const Color(
//                                         //                         0xFFEEF6FF),
//                                         //                     borderRadius:
//                                         //                         BorderRadius.circular(
//                                         //                             Dimensions
//                                         //                                 .paddingSizeSmall)),
//                                         //                 child: Row(
//                                         //                   mainAxisAlignment:
//                                         //                       MainAxisAlignment
//                                         //                           .center,
//                                         //                   children: [
//                                         //                     InkWell(
//                                         //                       onTap: () => showModalBottomSheet(
//                                         //                           backgroundColor:
//                                         //                               Colors
//                                         //                                   .transparent,
//                                         //                           isScrollControlled:
//                                         //                               true,
//                                         //                           context:
//                                         //                               context,
//                                         //                           builder: (_) => CustomEditDialog(
//                                         //                               "daily",
//                                         //                               profile
//                                         //                                   .walletBalance!
//                                         //                                   .total_daily_bonus)),
//                                         //                       child: Text(
//                                         //                           "Withdraw",
//                                         //                           style: titilliumRegular.copyWith(
//                                         //                               color: Theme.of(
//                                         //                                       context)
//                                         //                                   .primaryColor,
//                                         //                               fontSize:
//                                         //                                   Dimensions
//                                         //                                       .fontSizeDefault)),
//                                         //                     ),
//                                         //                   ],
//                                         //                 ),
//                                         //               ),
//                                         //             )
//                                         //           ],
//                                         //         ),
//                                         //       ],
//                                         //     ),
//                                         //   ),
//                                         // ),
//                                       ],
//                                     ),
//                                     SizedBox(
//                                       height: Dimensions.paddingSizeDefault,
//                                     ),
//
//                                     // Container(
//                                     //   height:
//                                     //       MediaQuery.of(context).size.width /
//                                     //           2.5,
//                                     //   width: MediaQuery.of(context).size.width,
//                                     //   padding: const EdgeInsets.symmetric(
//                                     //       horizontal:
//                                     //           Dimensions.paddingSizeSmall),
//                                     //   margin: const EdgeInsets.symmetric(
//                                     //       horizontal:
//                                     //           Dimensions.paddingSizeSmall),
//                                     //   decoration: BoxDecoration(
//                                     //     color: Theme.of(context).primaryColor,
//                                     //     borderRadius: BorderRadius.circular(
//                                     //         Dimensions.paddingSizeSmall),
//                                     //     boxShadow: [
//                                     //       BoxShadow(
//                                     //           color: Colors
//                                     //               .grey[darkMode ? 900 : 200]!,
//                                     //           spreadRadius: 0.5,
//                                     //           blurRadius: 0.3)
//                                     //     ],
//                                     //   ),
//                                     //   child: Column(
//                                     //     mainAxisAlignment:
//                                     //         MainAxisAlignment.center,
//                                     //     crossAxisAlignment:
//                                     //         CrossAxisAlignment.center,
//                                     //     children: [
//                                     //       Row(
//                                     //         mainAxisAlignment:
//                                     //             MainAxisAlignment.spaceBetween,
//                                     //         crossAxisAlignment:
//                                     //             CrossAxisAlignment.center,
//                                     //         children: [
//                                     //           SizedBox(
//                                     //               width: Dimensions.logoHeight,
//                                     //               height: Dimensions.logoHeight,
//                                     //               child: Image.asset(
//                                     //                   Images.loyaltyTrophy)),
//                                     //           Column(
//                                     //             mainAxisAlignment:
//                                     //                 MainAxisAlignment.center,
//                                     //             crossAxisAlignment:
//                                     //                 CrossAxisAlignment.center,
//                                     //             children: [
//                                     //               Text(
//                                     //                   getTranslated(
//                                     //                       'total_referral_bonus',
//                                     //                       context)!,
//                                     //                   style: const TextStyle(
//                                     //                       fontWeight:
//                                     //                           FontWeight.w400,
//                                     //                       color: Colors.white,
//                                     //                       fontSize: Dimensions
//                                     //                           .fontSizeLarge)),
//                                     //               const SizedBox(
//                                     //                 height: Dimensions
//                                     //                     .paddingSizeSmall,
//                                     //               ),
//                                     //               Text(
//                                     //                   PriceConverter.convertPrice(
//                                     //                       context,
//                                     //                       (profile.walletBalance !=
//                                     //                                   null &&
//                                     //                               profile.walletBalance!
//                                     //                                       .totalWalletBalance !=
//                                     //                                   null)
//                                     //                           ? profile
//                                     //                                   .walletBalance!
//                                     //                                   .total_referral_bonus ??
//                                     //                               0
//                                     //                           : 0),
//                                     //                   style: const TextStyle(
//                                     //                       fontWeight:
//                                     //                           FontWeight.w700,
//                                     //                       color: Colors.white,
//                                     //                       fontSize: Dimensions
//                                     //                           .fontSizeOverLarge)),
//                                     //               InkWell(
//                                     //                 onTap: () => showModalBottomSheet(
//                                     //                     backgroundColor:
//                                     //                         Colors.transparent,
//                                     //                     isScrollControlled:
//                                     //                         true,
//                                     //                     context: context,
//                                     //                     builder: (_) =>
//                                     //                         CustomEditDialog(
//                                     //                             "referral",
//                                     //                             profile
//                                     //                                 .walletBalance!
//                                     //                                 .total_referral_bonus)),
//                                     //                 child: Container(
//                                     //                   height: 40,
//                                     //                   width: 150,
//                                     //                   decoration: BoxDecoration(
//                                     //                       color: const Color(
//                                     //                           0xFFEEF6FF),
//                                     //                       borderRadius: BorderRadius
//                                     //                           .circular(Dimensions
//                                     //                               .paddingSizeSmall)),
//                                     //                   child: Row(
//                                     //                     mainAxisAlignment:
//                                     //                         MainAxisAlignment
//                                     //                             .center,
//                                     //                     children: [
//                                     //                       Padding(
//                                     //                         padding:
//                                     //                             const EdgeInsets
//                                     //                                 .symmetric(
//                                     //                                 horizontal:
//                                     //                                     8.0),
//                                     //                         child: InkWell(
//                                     //                           onTap: () => showModalBottomSheet(
//                                     //                               backgroundColor:
//                                     //                                   Colors
//                                     //                                       .transparent,
//                                     //                               isScrollControlled:
//                                     //                                   true,
//                                     //                               context:
//                                     //                                   context,
//                                     //                               builder: (_) =>
//                                     //                                   CustomEditDialog(
//                                     //                                       "referral",
//                                     //                                       profile
//                                     //                                           .walletBalance!
//                                     //                                           .total_referral_bonus)),
//                                     //                           child: Text(
//                                     //                               "Withdraw ",
//                                     //                               style: titilliumRegular.copyWith(
//                                     //                                   color: Theme.of(
//                                     //                                           context)
//                                     //                                       .primaryColor,
//                                     //                                   fontSize:
//                                     //                                       Dimensions
//                                     //                                           .fontSizeDefault)),
//                                     //                         ),
//                                     //                       ),
//                                     //                     ],
//                                     //                   ),
//                                     //                 ),
//                                     //               )
//                                     //             ],
//                                     //           ),
//                                     //           const SizedBox(
//                                     //             width: Dimensions.logoHeight,
//                                     //           ),
//                                     //         ],
//                                     //       ),
//                                     //     ],
//                                     //   ),
//                                     // ),
//                                     // SizedBox(
//                                     //   height: Dimensions.paddingSizeDefault,
//                                     // ),
//
//                                     ///
//                                     /// Wallet and Repurchase
//                                     // Row(
//                                     //   mainAxisAlignment:
//                                     //       MainAxisAlignment.spaceBetween,
//                                     //   children: [
//                                     //     Container(
//                                     //       height: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.85,
//                                     //       width: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.28,
//                                     //       padding: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       margin: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       decoration: BoxDecoration(
//                                     //         color:
//                                     //             Theme.of(context).primaryColor,
//                                     //         borderRadius: BorderRadius.circular(
//                                     //             Dimensions.paddingSizeSmall),
//                                     //         boxShadow: [
//                                     //           BoxShadow(
//                                     //               color: Colors.grey[
//                                     //                   darkMode ? 900 : 200]!,
//                                     //               spreadRadius: 0.5,
//                                     //               blurRadius: 0.3)
//                                     //         ],
//                                     //       ),
//                                     //       child: Center(
//                                     //         child: Row(
//                                     //           mainAxisAlignment:
//                                     //               MainAxisAlignment.center,
//                                     //           children: [
//                                     //             const SizedBox(
//                                     //               height: 10,
//                                     //             ),
//                                     //             Column(
//                                     //               mainAxisAlignment:
//                                     //                   MainAxisAlignment.center,
//                                     //               crossAxisAlignment:
//                                     //                   CrossAxisAlignment.center,
//                                     //               children: [
//                                     //                 SizedBox(
//                                     //                     width: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     height: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     child: Image.asset(
//                                     //                       Images.offers,
//                                     //                       color: Colors.white,
//                                     //                     )),
//                                     //                 const SizedBox(
//                                     //                   height: 10,
//                                     //                 ),
//                                     //                 Text("Repurchase ",
//                                     //                     style: const TextStyle(
//                                     //                         fontWeight:
//                                     //                             FontWeight.w400,
//                                     //                         color: Colors.white,
//                                     //                         fontSize: Dimensions
//                                     //                             .fontSizeSmall)),
//                                     //                 const SizedBox(
//                                     //                   height: Dimensions
//                                     //                       .paddingSizeSmall,
//                                     //                 ),
//                                     //                 Text(
//                                     //                     PriceConverter.convertPrice(
//                                     //                         context,
//                                     //                         (profile.walletBalance !=
//                                     //                                     null &&
//                                     //                                 profile.walletBalance!
//                                     //                                         .totalWalletBalance !=
//                                     //                                     null)
//                                     //                             ? profile
//                                     //                                     .walletBalance!
//                                     //                                     .total_repurchase_wallet ??
//                                     //                                 0
//                                     //                             : 0),
//                                     //                     style: const TextStyle(
//                                     //                         fontWeight:
//                                     //                             FontWeight.w700,
//                                     //                         color: Colors.white,
//                                     //                         fontSize: Dimensions
//                                     //                             .fontSizeDefault)),
//                                     //               ],
//                                     //             ),
//                                     //             const SizedBox(
//                                     //               width: Dimensions
//                                     //                   .iconSizeDefault,
//                                     //             ),
//                                     //           ],
//                                     //         ),
//                                     //       ),
//                                     //     ),
//                                     //     SizedBox(
//                                     //       height: Dimensions.paddingSizeSmall,
//                                     //     ),
//                                     //     Container(
//                                     //       height: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.85,
//                                     //       width: MediaQuery.of(context)
//                                     //               .size
//                                     //               .width /
//                                     //           2.28,
//                                     //       padding: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       margin: const EdgeInsets.symmetric(
//                                     //           horizontal:
//                                     //               Dimensions.paddingSizeSmall),
//                                     //       decoration: BoxDecoration(
//                                     //         color:
//                                     //             Theme.of(context).primaryColor,
//                                     //         borderRadius: BorderRadius.circular(
//                                     //             Dimensions.paddingSizeSmall),
//                                     //         boxShadow: [
//                                     //           BoxShadow(
//                                     //               color: Colors.grey[
//                                     //                   darkMode ? 900 : 200]!,
//                                     //               spreadRadius: 0.5,
//                                     //               blurRadius: 0.3)
//                                     //         ],
//                                     //       ),
//                                     //       child: Center(
//                                     //         child: Row(
//                                     //           mainAxisAlignment:
//                                     //               MainAxisAlignment.center,
//                                     //           children: [
//                                     //             Column(
//                                     //               mainAxisAlignment:
//                                     //                   MainAxisAlignment.center,
//                                     //               crossAxisAlignment:
//                                     //                   CrossAxisAlignment.center,
//                                     //               children: [
//                                     //                 SizedBox(
//                                     //                     width: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     height: Dimensions
//                                     //                         .iconSizeDefault,
//                                     //                     child: Image.asset(
//                                     //                       Images.earning,
//                                     //                       color: Colors.white,
//                                     //                     )),
//                                     //                 const SizedBox(
//                                     //                   height: 10,
//                                     //                 ),
//                                     //                 const Text("Withdraw ",
//                                     //                     style: TextStyle(
//                                     //                         fontWeight:
//                                     //                             FontWeight.w400,
//                                     //                         color: Colors.white,
//                                     //                         fontSize: Dimensions
//                                     //                             .fontSizeSmall)),
//                                     //                 const SizedBox(
//                                     //                   height: Dimensions
//                                     //                       .paddingSizeSmall,
//                                     //                 ),
//                                     //                 Text(
//                                     //                     PriceConverter.convertPrice(
//                                     //                         context,
//                                     //                         (profile.walletBalance !=
//                                     //                                     null &&
//                                     //                                 profile.walletBalance!
//                                     //                                         .totalWalletBalance !=
//                                     //                                     null)
//                                     //                             ? profile
//                                     //                                     .walletBalance!
//                                     //                                     .total_withdrawal_wallet ??
//                                     //                                 0
//                                     //                             : 0),
//                                     //                     style: const TextStyle(
//                                     //                         fontWeight:
//                                     //                             FontWeight.w700,
//                                     //                         color: Colors.white,
//                                     //                         fontSize: Dimensions
//                                     //                             .fontSizeDefault)),
//                                     //                 InkWell(
//                                     //                   onTap: () => showModalBottomSheet(
//                                     //                       backgroundColor:
//                                     //                           Colors
//                                     //                               .transparent,
//                                     //                       isScrollControlled:
//                                     //                           true,
//                                     //                       context: context,
//                                     //                       builder: (_) =>
//                                     //                           CustomEditDialog(
//                                     //                               "withdrawal",
//                                     //                               profile
//                                     //                                   .walletBalance!
//                                     //                                   .total_withdrawal_wallet)),
//                                     //                   child: Container(
//                                     //                     height: 35,
//                                     //                     width: 100,
//                                     //                     decoration: BoxDecoration(
//                                     //                         color: const Color(
//                                     //                             0xFFEEF6FF),
//                                     //                         borderRadius:
//                                     //                             BorderRadius.circular(
//                                     //                                 Dimensions
//                                     //                                     .paddingSizeSmall)),
//                                     //                     child: Row(
//                                     //                       mainAxisAlignment:
//                                     //                           MainAxisAlignment
//                                     //                               .center,
//                                     //                       children: [
//                                     //                         InkWell(
//                                     //                           onTap: () => showModalBottomSheet(
//                                     //                               backgroundColor:
//                                     //                                   Colors
//                                     //                                       .transparent,
//                                     //                               isScrollControlled:
//                                     //                                   true,
//                                     //                               context:
//                                     //                                   context,
//                                     //                               builder: (_) =>
//                                     //                                   CustomEditDialog(
//                                     //                                       "withdrawal",
//                                     //                                       profile
//                                     //                                           .walletBalance!
//                                     //                                           .total_withdrawal_wallet)),
//                                     //                           child: Text(
//                                     //                               "Withdrawl",
//                                     //                               style: titilliumRegular.copyWith(
//                                     //                                   color: Theme.of(
//                                     //                                           context)
//                                     //                                       .primaryColor,
//                                     //                                   fontSize:
//                                     //                                       Dimensions
//                                     //                                           .fontSizeDefault)),
//                                     //                         ),
//                                     //                       ],
//                                     //                     ),
//                                     //                   ),
//                                     //                 )
//                                     //               ],
//                                     //             ),
//                                     //           ],
//                                     //         ),
//                                     //       ),
//                                     //     ),
//                                     //   ],
//                                     // ),
//                                   ],
//                                 );
//                               }),
//                               TransactionListView(
//                                 scrollController: scrollController,
//                               )
//                             ],
//                           ),
//                   ],
//                 ),
//               )
//             ],
//           ),
//         ));
//   }
// }
//
// class OrderShimmer extends StatelessWidget {
//   const OrderShimmer({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return ListView.builder(
//       itemCount: 10,
//       padding: const EdgeInsets.all(0),
//       itemBuilder: (context, index) {
//         return Container(
//           margin: const EdgeInsets.only(bottom: Dimensions.marginSizeDefault),
//           padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
//           color: Theme.of(context).highlightColor,
//           child: Shimmer.fromColors(
//             baseColor: Colors.grey[300]!,
//             highlightColor: Colors.grey[100]!,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Container(height: 10, width: 150, color: ColorResources.white),
//                 const SizedBox(height: 10),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Expanded(child: Container(height: 45, color: Colors.white)),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       flex: 3,
//                       child: Column(
//                         children: [
//                           Container(height: 20, color: ColorResources.white),
//                           const SizedBox(height: 10),
//                           Row(
//                             children: [
//                               Container(
//                                   height: 10, width: 70, color: Colors.white),
//                               const SizedBox(width: 10),
//                               Container(
//                                   height: 10, width: 20, color: Colors.white),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//
// class SliverDelegate extends SliverPersistentHeaderDelegate {
//   Widget child;
//   SliverDelegate({required this.child});
//
//   @override
//   Widget build(
//       BuildContext context, double shrinkOffset, bool overlapsContent) {
//     return child;
//   }
//
//   @override
//   double get maxExtent => 70;
//
//   @override
//   double get minExtent => 70;
//
//   @override
//   bool shouldRebuild(SliverDelegate oldDelegate) {
//     return oldDelegate.maxExtent != 70 ||
//         oldDelegate.minExtent != 70 ||
//         child != oldDelegate.child;
//   }
// }

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_sixvalley_ecommerce/helper/payment_getways.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/theme_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/wallet_transaction_provider.dart';
// import 'package:flutter_sixvalley_ecommerce/services/payment_service/razor_pay.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/animated_custom_dialog.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/product_shimmer.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/textfield/custom_textfield.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/button/custom_button.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/not_loggedin_widget.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/show_custom_snakbar.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/tracking/tracking_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/wallet/widget/razor_pay.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/wallet/widget/transaction_list_view.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class WalletScreen extends StatefulWidget {
  final bool isBacButtonExist;
  WalletScreen({Key? key, this.isBacButtonExist = true}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with WidgetsBindingObserver {
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  TextEditingController amtC = TextEditingController();

  TextEditingController msgC = TextEditingController();

  int selectedPayment = 0;
  bool _isRefreshingWallet = false;
  bool _isAddingWallet = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshWalletData();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.dispose();
    amtC.dispose();
    msgC.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _refreshWalletData();
    }
  }

  Future<void> _refreshWalletData() async {
    if (!mounted || _isRefreshingWallet) return;
    final isLoggedIn =
        Provider.of<AuthProvider>(context, listen: false).isLoggedIn();
    if (!isLoggedIn) return;
    _isRefreshingWallet = true;
    try {
      Provider.of<ProfileProvider>(context, listen: false).getUserInfo(context);
      await Provider.of<WalletTransactionProvider>(context, listen: false)
          .getTransactionList(context, 1, reload: true);
    } finally {
      _isRefreshingWallet = false;
    }
  }

  List<PaymentGateways> paymentList = [
    // PaymentGateways(
    //     image: 'assets/images/phonepe.svg', isCheck: false, title: 'PhonePe'),
    PaymentGateways(
        image: Images.razorpay, isCheck: true, title: 'RazorPay')
  ];

  Function? dialogState;

  @override
  Widget build(BuildContext context) {
    bool isGuestMode =
        !Provider.of<AuthProvider>(context, listen: false).isLoggedIn();

    return Scaffold(
        backgroundColor: AppColors.background(context),
        body: RefreshIndicator(
          color: Theme.of(context).primaryColor,
          backgroundColor: AppColors.surface(context),
          onRefresh: _refreshWalletData,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverAppBar(
                floating: true,
                pinned: true,
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                iconTheme: const IconThemeData(color: Colors.white),
                title: Text(
                  getTranslated('wallet', context)!,
                  style: AppTextStyles.titleLarge.copyWith(color: Colors.white),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    isGuestMode
                        ? const NotLoggedInWidget()
                        : Column(
                            children: [
                              Consumer<WalletTransactionProvider>(
                                  builder: (context, walletTransaction, _) {
                                return Container(
                                  height:
                                      MediaQuery.of(context).size.width / 2.8,
                                  width: MediaQuery.of(context).size.width,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal:
                                          Dimensions.paddingSizeExtraLarge),
                                  margin: const EdgeInsets.fromLTRB(
                                      Dimensions.paddingSizeDefault,
                                      Dimensions.paddingSizeDefault,
                                      Dimensions.paddingSizeDefault,
                                      Dimensions.paddingSizeSmall),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Theme.of(context).primaryColor,
                                        AppColors.brandPrimaryDark,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(
                                        Dimensions.radiusLarge),
                                    boxShadow: AppColors.cardShadow(context),
                                  ),
                                  child: Stack(
                                    children: [
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        //mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              const SizedBox(
                                                height: 10,
                                              ),
                                              Text(
                                                  getTranslated('wallet_amount',
                                                      context)!,
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: Colors.white,
                                                      fontSize: Dimensions
                                                          .fontSizeLarge)),
                                              const SizedBox(
                                                height: Dimensions
                                                    .paddingSizeExtraSmall,
                                              ),
                                              Text(
                                                  PriceConverter.convertPrice(
                                                      context,
                                                      walletTransaction
                                                          .displayWalletBalance),
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                      fontSize: Dimensions
                                                          .fontSizeOverLarge)),
                                              const SizedBox(
                                                height:
                                                    Dimensions.paddingSizeSmall,
                                              ),
                                              addBalanceButton(context)
                                            ],
                                          ),
                                          /* Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                  width: Dimensions.logoHeight,
                                                  height: Dimensions.logoHeight,
                                                  child: Image.asset(
                                                      Images.wallet)),
                                              Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                      getTranslated(
                                                          'wallet_amount',
                                                          context)!,
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w400,
                                                          color: Colors.white,
                                                          fontSize: Dimensions
                                                              .fontSizeLarge)),
                                                  const SizedBox(
                                                    height: Dimensions
                                                        .paddingSizeSmall,
                                                  ),
                                                  Text(
                                                      PriceConverter.convertPrice(
                                                          context,
                                                          (profile.walletBalance !=
                                                                      null &&
                                                                  profile.walletBalance!
                                                                          .totalWalletBalance !=
                                                                      null)
                                                              ? profile
                                                                      .walletBalance!
                                                                      .totalWalletBalance ??
                                                                  0
                                                              : 0),
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: Colors.white,
                                                          fontSize: Dimensions
                                                              .fontSizeOverLarge)),
                                                ],
                                              ),
                                              const SizedBox(
                                                width: Dimensions.logoHeight,
                                              ),
                                            ],
                                          ),*/
                                        ],
                                      ),
                                      /*Positioned(
                                          bottom: 0,
                                          right: 0,
                                          child: addBalanceButton(context)),*/
                                      Positioned(
                                          right: 0,
                                          top: 10,
                                          child: SizedBox(
                                              width: Dimensions
                                                  .marginSizeExtraLarge,
                                              height: Dimensions
                                                  .marginSizeAuthSmall,
                                              child:
                                                  Image.asset(Images.wallet)))
                                    ],
                                  ),
                                );
                              }),
                              TransactionListView(
                                scrollController: _scrollController,
                              )
                            ],
                          ),
                  ],
                ),
              )
            ],
          ),
        ));
  }

  Widget addBalanceButton(BuildContext context) {
    return TextButton(
      onPressed: () {
        amtC.text = '';
        msgC.text = '';
        showdialog(context);
      },
      style: TextButton.styleFrom(padding: const EdgeInsets.all(0)),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(Dimensions.radiusPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.add_rounded, size: 18, color: Theme.of(context).primaryColor),
          const SizedBox(width: 6),
          Text('Add Balance',
              style: AppTextStyles.labelLarge.copyWith(
                color: Theme.of(context).primaryColor,
              )),
        ]),
      ),
    );
  }

  showdialog(BuildContext context) {
    return showAnimatedDialog(context, StatefulBuilder(
      builder: (context, setState) {
        dialogState = setState;
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: 0,
                right: 0,
                top: -55,
                child: Container(
                  height: 80,
                  width: 80,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: false
                          ? ColorResources.getRed(context)
                          : Theme.of(context).primaryColor,
                      shape: BoxShape.circle),
                  child: Transform.rotate(
                      angle: 0,
                      child: const Icon(Icons.money,
                          size: 40, color: Colors.white)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  /*Text('Do you want to cancel this order ?',
                      style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge)),*/
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20.0, 20.0, 0, 2.0),
                    child: Text(
                      'Add Money',
                      // getTranslated('ADD_MONEY', context)!,
                      style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.textPrimary(context)),
                    ),
                  ),
                  /*const SizedBox(height: Dimensions.paddingSizeSmall),
                  Text('Click on yes or cancel this dialog',
                      textAlign: TextAlign.center, style: titilliumRegular),*/
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                  Form(
                    key: _formkey,
                    // Do not use Flexible/Expanded here: Dialog Column uses
                    // mainAxisSize.min, which made the form collapse into a
                    // blank grey region when the payment asset failed to load.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.45,
                      ),
                      child: SingleChildScrollView(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                            Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(20.0, 0, 20.0, 0),
                                child: TextFormField(
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  validator: _validateAmount,
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  /*style: TextStyle(
                                    color:
                                        Theme.of(context).colorScheme.fontColor,
                                  ),*/
                                  decoration: appInputDecoration(context,
                                      hintText: 'Amount',
                                      prefixIcon: const Icon(
                                          Icons.currency_rupee_rounded)),
                                  controller: amtC,
                                )),
                            // Padding(
                            //     padding:
                            //         const EdgeInsets.fromLTRB(20.0, 0, 20.0, 0),
                            //     child: TextFormField(
                            //       autovalidateMode:
                            //           AutovalidateMode.onUserInteraction,
                            //       decoration: InputDecoration(
                            //         hintText: 'Msg',
                            //         // getTranslated('MSG', context),
                            //       ),
                            //       controller: msgC,
                            //     )),
                            //Divider(),
                            const Divider(),
                            Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Column(
                                    children: paymentList.map((e) {
                                      return InkWell(
                                          onTap: () {
                                            paymentList.forEach((element) {
                                              element.isCheck = false;
                                            });
                                            e.isCheck = true;
                                            dialogState!(() {});
                                          },
                                          child: radioItem(e));
                                    }).toList(),
                                  )
                                ])
                          ])),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeLarge),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: CustomButton(
                              buttonText: 'Yes',
                              onTap: () {
                                if (_formkey.currentState!.validate()) {
                                  int index = paymentList.indexWhere(
                                      (element) => element.isCheck == true);

                                  if (index != -1) {
                                    _startAddMoney(context,
                                        double.parse(amtC.text.trim()));
                                  } else {
                                    showCustomSnackBar(
                                        'Please select payment method',
                                        context,
                                        isToaster: true);
                                  }
                                }

                                // if (_formkey.currentState!.validate()) {
                                //   int index = paymentList.indexWhere(
                                //       (element) => element.isCheck == true);
                                //
                                //   if (index != -1) {
                                //     RazorPayHelper razorPay = RazorPayHelper(
                                //         amtC.text, context, (result) async {
                                //       if (result != "error") {
                                //         Provider.of<WalletTransactionProvider>(
                                //                 context,
                                //                 listen: false)
                                //             .addWalletBalance(
                                //                 amtC.text, result);
                                //         Provider.of<WalletTransactionProvider>(
                                //                 context,
                                //                 listen: false)
                                //             .getTransactionList(context, 1,
                                //                 reload: true);
                                //         Navigator.pop(context);
                                //       }
                                //     });
                                //     razorPay.init();
                                //   } else {
                                //     showCustomSnackBar(
                                //         'Please select payment method',
                                //         context);
                                //   }
                                // }

                                // if (_formkey.currentState!.validate()) {
                                //   int index = paymentList.indexWhere(
                                //       (element) => element.isCheck == true);
                                //   if (index == 0) {
                                //     PhonePeHelper razorPay = PhonePeHelper(
                                //         amtC.text, (result) async {
                                //       if (result != "error") {
                                //         Provider.of<WalletTransactionProvider>(
                                //                 context,
                                //                 listen: false)
                                //             .addWalletBalance(
                                //                 amtC.text, result);
                                //         Provider.of<WalletTransactionProvider>(
                                //                 context,
                                //                 listen: false)
                                //             .getTransactionList(context, 1,
                                //                 reload: true);
                                //         Navigator.pop(context);
                                //         setState(() {});
                                //       } else {}
                                //     });
                                //
                                //     razorPay.initPhonePeSdk();
                                //   } else if (index == 1) {
                                //     RazorPayHelper razorPay = RazorPayHelper(
                                //         amtC.text, context, (result) async {
                                //       if (result != "error") {
                                //         //payOrder(widget.model.bookingId, result);
                                //         // buySubscription(index, result.toString());
                                //         Provider.of<WalletTransactionProvider>(
                                //                 context,
                                //                 listen: false)
                                //             .addWalletBalance(
                                //                 amtC.text, result);
                                //         Provider.of<WalletTransactionProvider>(
                                //                 context,
                                //                 listen: false)
                                //             .getTransactionList(context, 1,
                                //                 reload: true);
                                //
                                //         Navigator.pop(context);
                                //       } else {}
                                //     });
                                //
                                //     razorPay.init();
                                //   } else {
                                //     showCustomSnackBar(
                                //         'please select payment method',
                                //         context);
                                //   }
                                // }
                              }),
                        ),
                        const SizedBox(
                          width: 10,
                        ),
                        Expanded(
                          flex: 1,
                          child: CustomButton(
                              isOutlined: true,
                              buttonText: 'No',
                              // getTranslated('No', context),
                              onTap: () => Navigator.pop(context)),
                        )
                      ],
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        );
      },
    ), dismissible: false, isFlip: true);
  }

  String? _validateAmount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Field Required';
    final amount = double.tryParse(text);
    if (amount == null || !amount.isFinite || amount < 1) {
      return 'Please enter a valid amount (minimum ₹1)';
    }
    if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(text)) {
      return 'Only 2 decimal places are allowed';
    }
    return null;
  }

  /// [amount] is fixed when checkout opens: editing the field later can't change what is credited.
  void _startAddMoney(BuildContext dialogContext, double amount) {
    if (_isAddingWallet) return;
    _isAddingWallet = true;
    RazorPayHelper(amount, (paymentId) async {
      try {
        if (!mounted) return;
        if (paymentId == null || paymentId.isEmpty) {
          // The dialog is still open and would hide a snackbar.
          showCustomSnackBar('Payment was not completed', context,
              isToaster: true);
          return;
        }
        final wallet =
            Provider.of<WalletTransactionProvider>(context, listen: false);
        final token =
            Provider.of<AuthProvider>(context, listen: false).getUserToken();
        final ok = await wallet.addWalletBalance(
            amount.toStringAsFixed(2), paymentId, token);
        if (!mounted) return;
        if (dialogContext.mounted) Navigator.pop(dialogContext);
        if (ok) {
          showCustomSnackBar('Wallet balance added successfully', context,
              isError: false);
        } else {
          final message =
              wallet.addWalletError ?? 'Could not add wallet balance.';
          showCustomSnackBar(
              message.contains(paymentId)
                  ? message
                  : '$message (Payment ID: $paymentId)',
              context);
        }
        // Not _refreshWalletData(): it skips while the refresh started on app resume
        // is still running, and that one may have read the balance before the credit.
        Provider.of<ProfileProvider>(context, listen: false)
            .getUserInfo(context);
        await wallet.getTransactionList(context, 1);
      } finally {
        _isAddingWallet = false;
      }
    }).init();
  }

  String? validateField(String value, String? msg) {
    if (value.isEmpty) {
      return msg;
    } else {
      return null;
    }
  }

  Widget radioItem(PaymentGateways paymentGateway) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 15, top: 15, bottom: 15),
      child: Row(
        children: <Widget>[
          Container(
            height: 20.0,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: paymentGateway.isCheck
                    ? ColorResources.primaryMaterial
                    : Colors.transparent,
                border: Border.all(color: ColorResources.primaryMaterial)),
            child: Padding(
              padding: const EdgeInsets.all(2.0),
              child: Icon(
                Icons.check,
                size: 15.0,
                color: paymentGateway.isCheck
                    ? ColorResources.white
                    : Colors.transparent,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(start: 15.0),
            child: Text(
              paymentGateway.title,
            ),
          ),
          const Spacer(),
          Image.asset(
            paymentGateway.image,
            height: 28,
            width: 72,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Icon(
              Icons.payment,
              size: 28,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentGateways {
  String title;
  String image;
  bool isCheck;
  PaymentGateways(
      {required this.title, required this.image, required this.isCheck});
}

class OrderShimmer extends StatelessWidget {
  const OrderShimmer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 10,
      padding: const EdgeInsets.all(0),
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: Dimensions.marginSizeDefault),
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          color: AppColors.surface(context),
          child: Shimmer.fromColors(
            baseColor: shimmerBase(context),
            highlightColor: shimmerHighlight(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 10, width: 150, color: ColorResources.white),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Expanded(child: Container(height: 45, color: Colors.white)),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: Column(
                        children: [
                          Container(height: 20, color: ColorResources.white),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                  height: 10, width: 70, color: Colors.white),
                              const SizedBox(width: 10),
                              Container(
                                  height: 10, width: 20, color: Colors.white),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SliverDelegate extends SliverPersistentHeaderDelegate {
  Widget child;
  SliverDelegate({required this.child});

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  double get maxExtent => 70;

  @override
  double get minExtent => 70;

  @override
  bool shouldRebuild(SliverDelegate oldDelegate) {
    return oldDelegate.maxExtent != 70 ||
        oldDelegate.minExtent != 70 ||
        child != oldDelegate.child;
  }
}
