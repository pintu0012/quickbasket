import 'package:material_ui/material_ui.dart';

import 'package:quickbasket/app/config/app_config.dart';

class QuickBasketApp extends StatefulWidget {
  const new({super.key});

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
              child: child,
            ),
      home: const Scaffold(
        body: Center(child: Text('QuickBasket (${AppConfig.flavor})')),
      ),
    );
  }
}
