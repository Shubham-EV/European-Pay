import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'app/bindings/loyalty_binding.dart';
import 'app/theme/app_theme.dart';
import 'app/views/loyalty_wallet_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(AppTheme.systemOverlayStyle);
  runApp(const EuropeanPayApp());
}

class EuropeanPayApp extends StatelessWidget {
  const EuropeanPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'European Pay — Loyalty Wallet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: LoyaltyBinding(),
      defaultTransition: Transition.cupertino,
      home: const LoyaltyWalletView(),
    );
  }
}
