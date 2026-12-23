import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/provider/auth_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/profile_provider.dart';
import 'package:flutter_sixvalley_ecommerce/provider/splash_provider.dart';
import 'package:flutter_sixvalley_ecommerce/utill/color_resources.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/view/basewidget/no_internet_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/auth/auth_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/dashboard/dashboard_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/maintenance/maintenance_screen.dart';
import 'package:flutter_sixvalley_ecommerce/view/screen/onboarding/onboarding_screen.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  final GlobalKey<ScaffoldMessengerState> _globalKey = GlobalKey();
  late StreamSubscription<ConnectivityResult> _onConnectivityChanged;
  bool _routeInProgress = false;

  @override
  void initState() {
    super.initState();

    bool firstTime = true;
    _onConnectivityChanged =
        Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      if (!firstTime) {
        final isNotConnected = result != ConnectivityResult.wifi &&
            result != ConnectivityResult.mobile;
        if (!isNotConnected) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        }
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: isNotConnected ? Colors.red : Colors.green,
          duration: Duration(seconds: isNotConnected ? 6000 : 3),
          content: Text(
            isNotConnected
                ? getTranslated('no_connection', context)!
                : getTranslated('connected', context)!,
            textAlign: TextAlign.center,
          ),
        ));
        if (!isNotConnected) {
          _route();
        }
      }
      firstTime = false;
    });

    _route();
  }

  @override
  void dispose() {
    _onConnectivityChanged.cancel();
    super.dispose();
  }

  void _route() {
    if (_routeInProgress) return;
    _routeInProgress = true;

    Provider.of<SplashProvider>(context, listen: false)
        .initConfig(context)
        .then((bool isSuccess) {
      if (!mounted) return;
      if (!isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'Could not load app settings. Check your connection and retry.',
            ),
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () {
                _routeInProgress = false;
                _route();
              },
            ),
          ),
        );
        _routeInProgress = false;
        return;
      }
      _openNextScreen();
    }).catchError((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Startup error. Please check your connection and retry.'),
          duration: const Duration(seconds: 6),
          action: SnackBarAction(
            label: 'Retry',
            onPressed: () {
              _routeInProgress = false;
              _route();
            },
          ),
        ),
      );
      _routeInProgress = false;
    }).whenComplete(() {
      // Keep _routeInProgress true until next screen opens on success;
      // failure paths reset it above.
    });
  }

  void _openNextScreen() {
    Provider.of<SplashProvider>(context, listen: false).initSharedPrefData();
    Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      _routeInProgress = false;
      if (false) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const MaintenanceScreen(),
          ),
        );
      } else {
        if (Provider.of<AuthProvider>(context, listen: false).isLoggedIn()) {
          Provider.of<AuthProvider>(context, listen: false)
              .updateToken(context);
          Provider.of<ProfileProvider>(context, listen: false)
              .getUserInfo(context);
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const DashBoardScreen()),
          );
        } else {
          final showIntro =
              Provider.of<SplashProvider>(context, listen: false).showIntro();
          if (showIntro == true) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => OnBoardingScreen(
                  indicatorColor: ColorResources.grey,
                  selectedIndicatorColor: Theme.of(context).primaryColor,
                ),
              ),
            );
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const AuthScreen()),
            );
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;

    return Scaffold(
      key: _globalKey,
      body: Provider.of<SplashProvider>(context).hasConnection
          ? Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [primary, Color.lerp(primary, Colors.black, 0.18)!],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    const Spacer(),
                    Image.asset(
                      Images.ejyHeader,
                      height: 120,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Image.asset(
                        Images.logoWithNameWhite,
                        height: 120,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const Spacer(),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 48),
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : const NoInternetOrDataScreen(
              isNoInternet: true,
              child: SplashScreen(),
            ),
    );
  }
}
