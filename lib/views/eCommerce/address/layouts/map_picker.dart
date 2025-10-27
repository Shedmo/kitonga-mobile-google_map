// // map_picker.dart
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
//
// class MapPicker extends StatefulWidget {
//   @override
//   _MapPickerState createState() => _MapPickerState();
// }
//
// class _MapPickerState extends State<MapPicker> {
//   LatLng? selectedLocation;
//   GoogleMapController? mapController;
//
//   void _onTap(LatLng location) {
//     setState(() {
//       selectedLocation = location;
//     });
//   }
//
//   void _onConfirm() {
//     if (selectedLocation != null) {
//       Navigator.pop(context, selectedLocation);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Pick Location')),
//       body: GoogleMap(
//         onMapCreated: (controller) => mapController = controller,
//         onTap: _onTap,
//         initialCameraPosition: CameraPosition(
//           target: LatLng(0.0, 0.0),
//           zoom: 2,
//         ),
//         markers: selectedLocation != null
//             ? {
//                 Marker(
//                   markerId: MarkerId('selected'),
//                   position: selectedLocation!,
//                 )
//               }
//             : {},
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _onConfirm,
//         child: Icon(Icons.check),
//       ),
//     );
//   }
// }
