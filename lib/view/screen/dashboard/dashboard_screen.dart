import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/back_press_handler.dart';
import 'package:flutter_sixvalley_ecommerce/helper/force_update_helper.dart';
import 'package:flutter_sixvalley_ecommerce/provider/plan_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/view/ServiceHistory/service_history_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/chat/inbox_screen.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_colors.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/home/home_screens.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/more/more_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/myplans/my_plans.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/notification/notification_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/order/order_screen.dart';
import 'package:provider/provider.dart';

import '../cart/cart_screen.dart';
import '../category/all_category_screen.dart';

class DashBoardScreen extends StatefulWidget {
  /// Bottom nav index: 0 Home, 1 Services (My Services list), 2 More.
  static const int servicesTabIndex = 1;

  final int initialPageIndex;

  const DashBoardScreen({Key? key, this.initialPageIndex = 0})
      : super(key: key);

  @override
  DashBoardScreenState createState() => DashBoardScreenState();
}

class DashBoardScreenState extends State<DashBoardScreen>
    with WidgetsBindingObserver {
  late final PageController _pageController;
  final GlobalKey<HomePageState> _homeKey = GlobalKey<HomePageState>();
  final DoubleBackExitHelper _backExit = DoubleBackExitHelper();
  late int _pageIndex;
  late List<Widget> _screens;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  Timer? _homeAutoRefreshTimer;
  static const Duration _homeAutoRefreshInterval = Duration(seconds: 30);

  bool singleVendor = false;

  void _refreshHomeIfNeeded() {
    _homeKey.currentState?.refreshHome();
  }

  void _startHomeAutoRefresh() {
    _homeAutoRefreshTimer?.cancel();
    _homeAutoRefreshTimer = Timer.periodic(_homeAutoRefreshInterval, (_) {
      if (mounted && _pageIndex == 0) {
        _refreshHomeIfNeeded();
      }
    });
  }

  void _stopHomeAutoRefresh() {
    _homeAutoRefreshTimer?.cancel();
    _homeAutoRefreshTimer = null;
  }

  void _onHomeTabActive() {
    _refreshHomeIfNeeded();
    _startHomeAutoRefresh();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageIndex = widget.initialPageIndex.clamp(0, 2);
    _pageController = PageController(initialPage: _pageIndex);
    singleVendor = Provider.of<SplashProvider>(context, listen: false)
            .configModel!
            .businessMode ==
        "single";

    _screens = [
      HomePage(key: _homeKey),
      //AllCategoryScreen(fromWhere: false),
      ServiceHistoryScreen(
        isBackButton: false,
      ),
      // const OrderScreen(isBacButtonExist: false),
      // CartScreen(fromWhere: false),
      MoreScreen(),
      // singleVendor
      //     ? const OrderScreen(isBacButtonExist: false)
      //     : const OrderScreen(isBackButtonExist: false),
      // : const InboxScreen(isBackButtonExist: false),
      // singleVendor
      //     ?
      // const CartScreen()
      // : const OrderScreen(isBacButtonExist: false)
      // ,
      //singleVendor? const NotificationScreen(isBacButtonExist: false): const OrderScreen(isBacButtonExist: false),
      // singleVendor ? const MoreScreen() : const CartScreen(),
      // singleVendor ? const SizedBox() : const MoreScreen(),
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ForceUpdateHelper.check(context);
      if (_pageIndex == 0) {
        _onHomeTabActive();
      } else {
        _stopHomeAutoRefresh();
        if (_pageIndex == DashBoardScreen.servicesTabIndex) {
          Provider.of<PlanProvider>(context, listen: false)
              .initServiceHistoryList(context);
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopHomeAutoRefresh();
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ForceUpdateHelper.check(context);
      if (_pageIndex == 0) {
        _refreshHomeIfNeeded();
        _startHomeAutoRefresh();
      } else if (_pageIndex == DashBoardScreen.servicesTabIndex) {
        Provider.of<PlanProvider>(context, listen: false)
            .initServiceHistoryList(context, showLoader: false);
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _stopHomeAutoRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _backExit.handle(context),
      child: Scaffold(
        key: _scaffoldKey,
        bottomNavigationBar: _buildBottomBar(context),
        body: PageView.builder(
          controller: _pageController,
          itemCount: _screens.length,
          physics: const NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            return _screens[index];
          },
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final items = _getBottomWidget(singleVendor);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        border: Border(top: BorderSide(color: AppColors.outline(context))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: List.generate(items.length, (index) {
              return Expanded(
                child: _NavItem(
                  item: items[index],
                  selected: index == _pageIndex,
                  onTap: () {
                    _backExit.reset();
                    _setPage(index);
                  },
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _barItem(String icon, String? label, int index) {
    return BottomNavigationBarItem(
      icon: Image.asset(
        icon,
        color: index == _pageIndex
            ? AppColors.brandPrimary
            : AppColors.textMuted(context),
        height: 22,
        width: 22,
      ),
      label: label,
    );
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageController.jumpToPage(pageIndex);
      _pageIndex = pageIndex;
    });
    if (pageIndex == 0) {
      _onHomeTabActive();
    } else {
      _stopHomeAutoRefresh();
      if (pageIndex == DashBoardScreen.servicesTabIndex) {
        final planProvider = Provider.of<PlanProvider>(context, listen: false);
        planProvider.initServiceHistoryList(
          context,
          showLoader: planProvider.serviceList.isEmpty,
        );
      }
    }
  }

  List<BottomNavigationBarItem> _getBottomWidget(bool isSingleVendor) {
    return [
      _barItem(Images.homeImage, getTranslated('home', context), 0),
      _barItem(Images.moreFilledImage, "Services", 1),
      _barItem(Images.moreImage, getTranslated('more', context), 2),
    ];
  }

// List<BottomNavigationBarItem> _getBottomWidget(bool isSingleVendor) {
  //   List<BottomNavigationBarItem> list = [];
  //
  //   if (!isSingleVendor) {
  //     list.add(_barItem(Images.homeImage, getTranslated('home', context), 0));
  //     list.add(_barItem(Images.moreFilledImage, "Services", 1));
  //
  //     // list.add(
  //     //     _barItem(Images.messageImage, getTranslated('inbox', context), 2));
  //     list.add(_barItem(
  //         Images.shoppingImage, getTranslated('My Orders', context), 2));
  //     list.add(_barItem(Images.cartImage, getTranslated('CART', context), 3));
  //     list.add(_barItem(Images.moreImage, getTranslated('more', context), 4));
  //   } else {
  //     list.add(_barItem(Images.homeImage, getTranslated('home', context), 0));
  //     list.add(_barItem(
  //         Images.moreFilledImage, getTranslated('Category', context), 1));
  //     list.add(_barItem(
  //         Images.shoppingImage, getTranslated('My Orders', context), 2));
  //     list.add(_barItem(Images.cartImage, getTranslated('CART', context), 3));
  //     list.add(_barItem(Images.moreImage, getTranslated('more', context), 4));
  //   }
  //
  //   return list;
  // }
}

class _NavItem extends StatelessWidget {
  final BottomNavigationBarItem item;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color =
        selected ? AppColors.brandPrimary : AppColors.textMuted(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primarySoft(context)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(Dimensions.radiusPill),
              ),
              child: item.icon,
            ),
            const SizedBox(height: 4),
            Text(
              item.label ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelMedium.copyWith(
                fontSize: 12,
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
