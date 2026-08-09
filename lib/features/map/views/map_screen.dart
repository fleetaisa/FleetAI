import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import 'map_drawer.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  // A standard dark map style to match the inspiration image
  final String _darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#212121"}]
    },
    {
      "elementType": "labels.icon",
      "stylers": [{"visibility": "off"}]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#757575"}]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [{"color": "#212121"}]
    },
    {
      "featureType": "administrative",
      "elementType": "geometry",
      "stylers": [{"color": "#757575"}]
    },
    {
      "featureType": "administrative.country",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#9e9e9e"}]
    },
    {
      "featureType": "landscape",
      "elementType": "geometry",
      "stylers": [{"color": "#181818"}]
    },
    {
      "featureType": "poi",
      "elementType": "geometry",
      "stylers": [{"color": "#181818"}]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#757575"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry",
      "stylers": [{"color": "#2c2c2c"}]
    },
    {
      "featureType": "road.highway",
      "elementType": "geometry",
      "stylers": [{"color": "#3c3c3c"}]
    },
    {
      "featureType": "road.highway.controlled_access",
      "elementType": "geometry",
      "stylers": [{"color": "#4e4e4e"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#000000"}]
    },
    {
      "featureType": "water",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#3d3d3d"}]
    }
  ]
  ''';

  GoogleMapController? _mapController;

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(24.7136, 46.6753), // Riyadh coordinates
    zoom: 15.0,
  );

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  Widget _buildTopNavBar() {
    return Positioned(
      top: 50,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder: (context) => GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.panelNavy.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.menu, color: AppColors.textWhite, size: 20),
              ),
            ),
          ),
          Text(
            'Your Order',
            style: AppTypography.titleMedium.copyWith(color: AppColors.textWhite),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.panelNavy.withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.my_location, color: AppColors.textWhite, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.40, // Reduced to approx 40% of screen
        width: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.panelNavy,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0), // Reduced horizontal padding
          child: SingleChildScrollView( // Added scroll view to prevent vertical overflow
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.mutedGray.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Profile Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.amber,
                    child: Icon(Icons.person, color: AppColors.deepNavy),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rahim Hasan', style: AppTypography.titleMedium.copyWith(color: AppColors.textWhite)),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 14),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '(4.8) • ID: RD5721BD', 
                                style: AppTypography.bodySmall, 
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _buildIconButton(Icons.phone_outlined),
                  const SizedBox(width: 12),
                  _buildIconButton(Icons.message_outlined),
                ],
              ),
              const SizedBox(height: 24),

              // Order Status Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Current Delivery', style: AppTypography.bodyMedium),
                  Text('Order ID: 8451937', style: AppTypography.bodyMedium),
                ],
              ),
              const SizedBox(height: 16),

              // Progress Timeline Placeholder
              Row(
                children: [
                  Icon(Icons.local_pizza_outlined, color: AppColors.electricPurple, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 3, color: AppColors.electricPurple)),
                  const SizedBox(width: 8),
                  Icon(Icons.pedal_bike, color: AppColors.electricPurple, size: 16),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 3, color: AppColors.mutedGray.withValues(alpha: 0.3))),
                  const SizedBox(width: 8),
                  Icon(Icons.home_outlined, color: AppColors.mutedGray, size: 16),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.electricPurple, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('On the Way', style: AppTypography.bodyMedium.copyWith(fontWeight: FontWeight.bold, color: AppColors.textWhite)),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              Divider(color: AppColors.mutedGray.withValues(alpha: 0.2)),
              const SizedBox(height: 16),

              // Items List
              Text('Items', style: AppTypography.titleMedium.copyWith(color: AppColors.textWhite)),
              const SizedBox(height: 8),
              _buildOrderItem('1x', 'Beef Burger', '\$8.00'),
              _buildOrderItem('1x', 'Crispy Fries', '\$4.50'),
              _buildOrderItem('1x', 'Chocolate Shake', '\$5.50'),
              
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total:', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.textWhite)),
                  Text('\$18.00', style: AppTypography.bodyLarge.copyWith(fontWeight: FontWeight.bold, color: AppColors.textWhite)),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.deepNavy,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.mutedGray.withValues(alpha: 0.2)),
      ),
      child: Icon(icon, color: AppColors.electricPurple, size: 20),
    );
  }

  Widget _buildOrderItem(String qty, String name, String price) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Text(qty, style: AppTypography.bodyMedium),
          const SizedBox(width: 16),
          Expanded(child: Text(name, style: AppTypography.bodyMedium.copyWith(color: AppColors.textWhite))),
          Text(price, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepNavy,
      drawer: const MapDrawer(),
      body: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: _initialPosition,
              onMapCreated: _onMapCreated,
              style: _darkMapStyle,
              myLocationEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
            ),
          ),
          _buildTopNavBar(),
          _buildBottomSheet(context),
        ],
      ),
    );
  }
}
