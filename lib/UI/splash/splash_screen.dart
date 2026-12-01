import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movies/core/resources/assets_manager.dart';
import 'package:movies/core/resources/colors_manager.dart';
import 'package:movies/core/resources/routes_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateNext();
  }

  Future<void> _navigateNext() async {
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final seenOnBoarding = prefs.getBool('seenOnBoarding') ?? false;

    if (!mounted) return;
    Navigator.pushReplacementNamed(
      context,
      seenOnBoarding
          ? RoutesManager.loginRoute
          : RoutesManager.onboardingRoute,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsManager.primaryDark,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: Image.asset(
                  AssetsManager.appLogo,
                  width: 121.w,
                  height: 118.w,
                  fit: BoxFit.contain,
                ),
              ),
              const Spacer(),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    AssetsManager.routeLogo,
                    width: 180.w,
                    fit: BoxFit.contain,
                  ),

                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}