
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


class MapTestWidget extends StatefulWidget {
  const MapTestWidget({Key? key}) : super(key: key);

  @override
  State<MapTestWidget> createState() => _AsyncCityPickerState();
}

class _AsyncCityPickerState extends State<MapTestWidget> {
  

  @override
  void initState() {
    super.initState();
    
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(39.9042, 116.4074),  // 北京天安门坐标
          zoom: 12.0,
        ),
      ),
    );
  }
}


