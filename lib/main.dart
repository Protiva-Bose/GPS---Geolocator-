import 'package:flutter/material.dart';

import 'cors/routes/app_routes.dart';
import 'cors/routes/routes_name.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return
      // MultiProvider(
      // providers: AppProviders.getProviders(),
      // child:
    MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        ),
        initialRoute: RouteName.trackingMapPage,
      routes: AppRoutes.routes,
      );
  }
}

