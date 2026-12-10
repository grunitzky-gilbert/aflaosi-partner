import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:geolocator/geolocator.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get/get.dart';


class InspectionTrackingPage extends StatefulWidget {
  final String role;
  final String bookingId;
  final String agentCode;
  final Map<String, dynamic> business;
  final LatLng meetupLocation;

  const InspectionTrackingPage({
    super.key,
    required this.role,
    required this.bookingId,
    required this.agentCode,
    required this.business,
    required this.meetupLocation,
  });

  @override
  State<InspectionTrackingPage> createState() => _InspectionTrackingPageState();
}

class _InspectionTrackingPageState extends State<InspectionTrackingPage> {
  late IO.Socket socket;
  GoogleMapController? mapController;
  Map<MarkerId, Marker> markers = {};
  Set<Polyline> polylines = {};
  String bookingStatus = "ENGAGED";
  bool isHandshakeComplete = false;

  @override
  void initState() {
    super.initState();
    _initMarkers();
    _connectSocket();
    if (widget.role == 'agent') _startSharingLocation();
  }

  void _initMarkers() {
    const mId = MarkerId("meetup");
    markers[mId] = Marker(
      markerId: mId,
      position: widget.meetupLocation,
      infoWindow: const InfoWindow(title: "Meetup Point"),
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    );
  }

  void _connectSocket() {
    // Replace with your actual Server IP
    socket = IO.io(
      'httpS://aflaosi.com/api',
      IO.OptionBuilder().setTransports(['websocket']).build(),
    );

    socket.onConnect((_) => socket.emit('join_booking', widget.bookingId));

    socket.on('location_received', (data) {
      _updateMovingMarker(LatLng(data['lat'], data['lng']), "Agent");
    });

    socket.on('mission_completed', (_) {
      _unlockBusinessDestination();
    });
  }

  void _unlockBusinessDestination() {
    if (mounted) {
      LatLng businessPos = LatLng(
        double.parse(widget.business['latitude'].toString()),
        double.parse(widget.business['longitude'].toString()),
      );

      setState(() {
        isHandshakeComplete = true;
        bookingStatus = "IN_PROGRESS";

        const bId = MarkerId("business");
        markers[bId] = Marker(
          markerId: bId,
          position: businessPos,
          infoWindow: const InfoWindow(title: "Inspection Site (Business)"),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
        );

        _updateInAppRoute(
          markers[const MarkerId("Me")]?.position ?? widget.meetupLocation,
        );
      });
      _fitMapToMarkers();
      _showSuccessDialog();
    }
  }

  void _startSharingLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((pos) {
      LatLng currentPos = LatLng(pos.latitude, pos.longitude);
      socket.emit('update_location', {
        'bookId': widget.bookingId,
        'lat': pos.latitude,
        'lng': pos.longitude,
      });
      _updateMovingMarker(currentPos, "Me");

      if (isHandshakeComplete) {
        _updateInAppRoute(currentPos);
      }
    });
  }

  void _updateInAppRoute(LatLng agentPos) {
    LatLng businessPos = LatLng(
      double.parse(widget.business['latitude'].toString()),
      double.parse(widget.business['longitude'].toString()),
    );
    setState(() {
      polylines.removeWhere((p) => p.polylineId.value == "route_to_store");
      polylines.add(
        Polyline(
          polylineId: const PolylineId("route_to_store"),
          points: [agentPos, businessPos],
          color: Colors.blue,
          width: 5,
        ),
      );
    });
  }

  void _updateMovingMarker(LatLng pos, String id) {
    if (mounted) {
      setState(() {
        final mId = MarkerId(id);
        markers[mId] = Marker(
          markerId: mId,
          position: pos,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        );
      });
      // Camera follows the marker to provide the "Navigation" feel
      mapController?.animateCamera(CameraUpdate.newLatLng(pos));
    }
  }

  void _fitMapToMarkers() {
    if (mapController == null) return;
    LatLng businessPos = LatLng(
      double.parse(widget.business['latitude'].toString()),
      double.parse(widget.business['longitude'].toString()),
    );

    LatLngBounds bounds = widget.meetupLocation.latitude > businessPos.latitude
        ? LatLngBounds(southwest: businessPos, northeast: widget.meetupLocation)
        : LatLngBounds(
            southwest: widget.meetupLocation,
            northeast: businessPos,
          );

    mapController!.animateCamera(CameraUpdate.newLatLngBounds(bounds, 70));
  }

  // Internal Navigation View Focus
  void _focusOnBusiness() {
    if (mapController == null) return;
    _fitMapToMarkers();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Re-centering on route...")));
  }

  // --- UI HELPER METHODS ---

  void _showQRCode(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (c) => Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Agent scans this to verify arrival",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 20),
            QrImageView(
              data: widget.agentCode,
              size: 200,
              version: QrVersions.auto,
            ),
            const SizedBox(height: 10),
            Text(
              "Booking ID: ${widget.bookingId}",
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  void _openScanner(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (c) => Scaffold(
              backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("Scan Buyer's QR", style: TextStyle(color: Colors.black))
      
      ), 
          
          body: MobileScanner(
            onDetect: (capture) async {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                final String code = barcodes.first.rawValue!;
                Navigator.pop(context);
                _verifyHandshakeWithServer(code);
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> _verifyHandshakeWithServer(String scannedCode) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (c) => const Center(child: CircularProgressIndicator()),
      );
      final response = await http.post(
        Uri.parse('http://aflaosi.com/api/booking/verify-handshake'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"bookId": widget.bookingId, "token": scannedCode}),
      );
      if (mounted) Navigator.pop(context);

      if (response.statusCode != 200) {
        _showError("Invalid Code. Please scan the Buyer's QR.");
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showError("Connection Error.");
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: const Text(
          "Handshake Complete!\nRoute to store is now active.",
          textAlign: TextAlign.center,
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("OK"),
            ),
          ),
        ],
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text("Tracking Buyer: ${widget.bookingId}", style: TextStyle(color: Colors.black)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ), 
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: widget.meetupLocation,
              zoom: 14,
            ),
            markers: Set<Marker>.of(markers.values),
            polylines: polylines,
            onMapCreated: (c) => mapController = c,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
          ),
          Positioned(
            bottom: 20,
            left: 15,
            right: 15,
            child: _buildActionPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPanel() {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "MISSION STATUS: $bookingStatus",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 15),
            if (!isHandshakeComplete) ...[
              if (widget.role == 'buyer')
                ElevatedButton.icon(
                  onPressed: () => _showQRCode(context),
                  icon: const Icon(Icons.qr_code),
                  label: const Text("Show Meetup QR"),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: () => _openScanner(context),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text("Scan Buyer QR"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
            ] else ...[
              const Text(
                "✅ Meetup Verified. Proceed to Store.",
                style: TextStyle(color: Colors.green),
              ),
              const SizedBox(height: 10),
              if (widget.role == 'agent')
                ElevatedButton.icon(
                  onPressed: _focusOnBusiness,
                  icon: const Icon(Icons.center_focus_strong),
                  label: const Text("Center on Destination"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
