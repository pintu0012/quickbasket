import 'package:flutter/material.dart';

import 'config/app_config.dart';

class QuickBasketApp extends StatefulWidget {
  const QuickBasketApp({super.key});

  @override
  State<QuickBasketApp> createState() => _QuickBasketAppState();
}

class _QuickBasketAppState extends State<QuickBasketApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuickBasket',
      debugShowCheckedModeBanner: false,
      builder: (context, child) => AppConfig.isProd
          ? child!
          : Banner(
              message: AppConfig.flavor.toUpperCase(),
              location: BannerLocation.topEnd,
              child: child!,
            ),
      home: const Scaffold(
        body: Center(child: Text('QuickBasket (${AppConfig.flavor})')),
      ),
    );
  }
}
