import 'package:flutter/cupertino.dart';
import 'package:practice_one/cors/routes/routes_name.dart';
import '../../views/map/map.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    RouteName.trackingMapPage: (context) =>  TrackingMapPage(),

  };
}