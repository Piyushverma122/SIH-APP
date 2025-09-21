import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NearbyEssentialsScreen extends StatefulWidget {
  const NearbyEssentialsScreen({super.key});

  @override
  State<NearbyEssentialsScreen> createState() => _NearbyEssentialsScreenState();
}

class _NearbyEssentialsScreenState extends State<NearbyEssentialsScreen> {
  String _selectedCategory = 'All';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Hospitals',
    'Police Stations',
    'Hotels',
    'Restaurants',
    'ATMs',
    'Gas Stations',
    'Tourist Info',
  ];

  final List<Map<String, dynamic>> _nearbyPlaces = [
    {
      'name': 'Central Hospital',
      'category': 'Hospitals',
      'distance': '0.5 km',
      'rating': 4.5,
      'address': '123 Main St, Downtown',
      'phone': '+1 (555) 123-4567',
      'icon': Icons.local_hospital,
      'color': Colors.red,
      'isOpen': true,
      'hours': '24/7',
    },
    {
      'name': '1st Police Station',
      'category': 'Police Stations',
      'distance': '0.8 km',
      'rating': 4.2,
      'address': '456 Safety Ave, Central',
      'phone': '+1 (555) 987-6543',
      'icon': Icons.local_police,
      'color': Colors.blue,
      'isOpen': true,
      'hours': '24/7',
    },
    {
      'name': 'Grand Hotel',
      'category': 'Hotels',
      'distance': '1.2 km',
      'rating': 4.8,
      'address': '789 Luxury Blvd, Center',
      'phone': '+1 (555) 456-7890',
      'icon': Icons.hotel,
      'color': Colors.purple,
      'isOpen': true,
      'hours': '24/7',
    },
    {
      'name': 'Local Bistro',
      'category': 'Restaurants',
      'distance': '0.3 km',
      'rating': 4.6,
      'address': '321 Food St, Downtown',
      'phone': '+1 (555) 234-5678',
      'icon': Icons.restaurant,
      'color': Colors.orange,
      'isOpen': true,
      'hours': '11 AM - 10 PM',
    },
    {
      'name': 'City Bank ATM',
      'category': 'ATMs',
      'distance': '0.2 km',
      'rating': 4.0,
      'address': '654 Bank Plaza, Center',
      'phone': 'N/A',
      'icon': Icons.atm,
      'color': const Color(0xFFE53E3E),
      'isOpen': true,
      'hours': '24/7',
    },
    {
      'name': 'Shell Gas Station',
      'category': 'Gas Stations',
      'distance': '1.5 km',
      'rating': 4.1,
      'address': '987 Highway Rd, Outskirts',
      'phone': '+1 (555) 345-6789',
      'icon': Icons.local_gas_station,
      'color': Colors.amber,
      'isOpen': true,
      'hours': '6 AM - 11 PM',
    },
    {
      'name': 'Tourist Information Center',
      'category': 'Tourist Info',
      'distance': '0.7 km',
      'rating': 4.4,
      'address': '147 Welcome St, Downtown',
      'phone': '+1 (555) 567-8901',
      'icon': Icons.info,
      'color': Colors.cyan,
      'isOpen': true,
      'hours': '9 AM - 6 PM',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Nearby Services',
          style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFE53E3E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchAndFilter(),
          _buildCategoryTabs(),
          Expanded(child: _buildPlacesList()),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                Icon(Icons.search, color: Colors.grey[600], size: 20.w),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search nearby places...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16.sp,
                      ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  onPressed: _showFilterDialog,
                  icon: Icon(Icons.tune, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 50.h,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 12.w, top: 8.h, bottom: 8.h),
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFE53E3E) : Colors.grey[100],
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFE53E3E)
                      : Colors.grey[300]!,
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlacesList() {
    final filteredPlaces = _getFilteredPlaces();

    if (filteredPlaces.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64.w, color: Colors.grey[400]),
            SizedBox(height: 16.h),
            Text(
              'No places found',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(fontSize: 14.sp, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: filteredPlaces.length,
      itemBuilder: (context, index) {
        return _buildPlaceCard(filteredPlaces[index]);
      },
    );
  }

  Widget _buildPlaceCard(Map<String, dynamic> place) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: place['color'].withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: place['color'].withValues(alpha: 0.3),
                    ),
                  ),
                  child: Icon(place['icon'], color: place['color'], size: 24.w),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              place['name'],
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: place['isOpen']
                                  ? const Color(0xFFE53E3E).withOpacity(0.1)
                                  : Colors.red[50],
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: place['isOpen']
                                    ? const Color(0xFFE53E3E).withOpacity(0.3)
                                    : Colors.red[200]!,
                              ),
                            ),
                            child: Text(
                              place['isOpen'] ? 'Open' : 'Closed',
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w600,
                                color: place['isOpen']
                                    ? const Color(0xFFE53E3E)
                                    : Colors.red[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Row(
                            children: List.generate(5, (starIndex) {
                              return Icon(
                                starIndex < place['rating'].floor()
                                    ? Icons.star
                                    : starIndex < place['rating']
                                    ? Icons.star_half
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 14.w,
                              );
                            }),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            '${place['rating']}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Icon(
                            Icons.access_time,
                            color: Colors.grey[500],
                            size: 14.w,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            place['hours'],
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: Colors.grey[500],
                            size: 16.w,
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              place['address'],
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(
                            Icons.navigation,
                            color: Colors.grey[500],
                            size: 16.w,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            place['distance'],
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action buttons
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16.r),
                bottomRight: Radius.circular(16.r),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.directions,
                    label: 'Directions',
                    color: Colors.blue,
                    onTap: () => _getDirections(place),
                  ),
                ),
                SizedBox(width: 12.w),
                if (place['phone'] != 'N/A') ...[
                  Expanded(
                    child: _buildActionButton(
                      icon: Icons.phone,
                      label: 'Call',
                      color: const Color(0xFFE53E3E),
                      onTap: () => _callPlace(place),
                    ),
                  ),
                  SizedBox(width: 12.w),
                ],
                Expanded(
                  child: _buildActionButton(
                    icon: Icons.info_outline,
                    label: 'Details',
                    color: Colors.grey,
                    onTap: () => _showPlaceDetails(place),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16.w),
            SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredPlaces() {
    var filtered = _nearbyPlaces;

    // Filter by category
    if (_selectedCategory != 'All') {
      filtered = filtered
          .where((place) => place['category'] == _selectedCategory)
          .toList();
    }

    // Filter by search query
    if (_searchController.text.isNotEmpty) {
      final query = _searchController.text.toLowerCase();
      filtered = filtered.where((place) {
        return place['name'].toLowerCase().contains(query) ||
            place['category'].toLowerCase().contains(query) ||
            place['address'].toLowerCase().contains(query);
      }).toList();
    }

    return filtered;
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Options'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Additional filters coming soon!'),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 8),
                const Text('Rating filter'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.blue, size: 20),
                const SizedBox(width: 8),
                const Text('Open now filter'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _getDirections(Map<String, dynamic> place) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Getting directions to ${place['name']}...'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _callPlace(Map<String, dynamic> place) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling ${place['name']}...'),
        backgroundColor: const Color(0xFFE53E3E),
      ),
    );
  }

  void _showPlaceDetails(Map<String, dynamic> place) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(place['name']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${place['category']}'),
            Text('Rating: ${place['rating']}/5'),
            Text('Distance: ${place['distance']}'),
            Text('Hours: ${place['hours']}'),
            Text('Address: ${place['address']}'),
            if (place['phone'] != 'N/A') Text('Phone: ${place['phone']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
