import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as cordinatOption;

class OpenStreetMapView extends StatefulWidget {
  final String? iconAsset;
  final List<Marker> pointList;
  final Color? dialogColor;
  bool isOpenDialog = false;

  OpenStreetMapView({
    Key? key,
    this.iconAsset,
    this.dialogColor,
    this.pointList = const [],
    this.isOpenDialog = false,
  }) : super(key: key);

  @override
  _OpenStreetMapViewState createState() => _OpenStreetMapViewState();
}

class _OpenStreetMapViewState extends State<OpenStreetMapView> {
  bool isClick = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 400,
        child: FlutterMap(
          mapController: MapController(),
          options: MapOptions(
            maxZoom: 18,
            minZoom: 3.4,
            initialCenter: cordinatOption.LatLng(39.54286, -99.448240),
            initialZoom: 3.4,
          ),
          children: [
            TileLayer(
              urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
              subdomains: ['a', 'b', 'c'],
            ),
            MarkerLayer(
              markers: widget.pointList,
              rotate: false,
            ),
          ],
        ),
      ),
    );
  }
}

class DrawTriangleShape extends CustomPainter {
  Paint painter;

  DrawTriangleShape({required this.painter});

  @override
  void paint(Canvas canvas, Size size) {
    var path = Path();
    path.lineTo(size.width, 0.0);

    path.lineTo(size.width / 2, size.height);

    path.close();

    canvas.drawPath(path, painter);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false;
  }
}

Marker getMarker({
  required Image icon,
  required Function(bool) onTapLogo,
  bool isOpenDialog = false,
  Color? dialogColor = Colors.white,
  List<Widget> dialogContent = const [],
  required double lat,
  required double lng,
}) =>
    Marker(
      width: 500.0,
      height: 600.0,
      point: cordinatOption.LatLng(lat, lng),
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Positioned(
            child: GestureDetector(
              onTap: () => onTapLogo(!isOpenDialog),
              child: icon,
            ),
          ),
          Positioned(
            bottom: 310,
            width: 300,
            child: AnimatedOpacity(
              duration: Duration(milliseconds: 200),
              opacity: isOpenDialog ? 0 : 1,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    children: [
                      AnimatedContainer(
                        constraints: BoxConstraints(
                            minHeight: isOpenDialog ? 0 : 50,
                            maxHeight: isOpenDialog ? 0 : 245),
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black38,
                                spreadRadius: 0.5,
                                blurRadius: 2,
                              ),
                            ],
                            color: dialogColor,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              children: dialogContent,
                              mainAxisSize: MainAxisSize.min,
                            ),
                          ),
                        ),
                        duration: Duration(milliseconds: 200),
                        width: 300,
                      ),
                      Align(
                        alignment: Alignment.topRight,
                        child: IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () => onTapLogo(!isOpenDialog),
                        ),
                      ),
                    ],
                  ),
                  CustomPaint(
                    size: isOpenDialog ? Size(0, 0) : Size(25, 10),
                    painter: DrawTriangleShape(
                        painter: Paint()
                          ..style = PaintingStyle.fill
                          ..color = dialogColor!),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
