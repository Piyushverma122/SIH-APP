import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../services/map_service.dart';
import '../services/modern_map_service.dart';
import '../services/notification_service.dart';
import 'emergency_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  late MapController _mapController;
  late AnimationController _pulseController;

  // London coordinates (similar to your Leaflet example)
  static const LatLng _initialCenter = LatLng(51.505, -0.09);
  static const double _initialZoom = 13.0;

  List<Marker> _markers = [];

  // Location tracking variables
  LatLng? _currentLocation;
  bool _isLoadingLocation = false;
  bool _locationPermissionGranted = false;

  // Search functionality variables
  bool _isSearching = false;
  List<SearchResult> _searchResults = [];
  final FocusNode _searchFocusNode = FocusNode();
  Timer? _searchDebounceTimer;
  String _lastSearchQuery = '';
  bool _hasSearchError = false;
  final Map<String, List<SearchResult>> _searchCache = {};
  static const int _maxCacheSize = 50;

  // Filter functionality variables
  String _selectedFilter = 'all';
  bool _showFilters = false;
  final List<Map<String, dynamic>> _searchFilters = [
    {'key': 'all', 'label': 'All Places', 'icon': Icons.explore},
    {'key': 'hospital', 'label': 'Hospitals', 'icon': Icons.local_hospital},
    {'key': 'restaurant', 'label': 'Restaurants', 'icon': Icons.restaurant},
    {'key': 'shop', 'label': 'Shops', 'icon': Icons.shopping_cart},
    {'key': 'hotel', 'label': 'Hotels', 'icon': Icons.hotel},
    {
      'key': 'gas_station',
      'label': 'Gas Stations',
      'icon': Icons.local_gas_station,
    },
    {'key': 'bank', 'label': 'Banks', 'icon': Icons.account_balance},
    {'key': 'pharmacy', 'label': 'Pharmacy', 'icon': Icons.local_pharmacy},
  ];

  // Compass and rotation variables
  double _mapRotation = 0.0;

  // Map type variables
  bool _isDefaultMapType =
      true; // true = Default/OpenStreetMap, false = Satellite

  // Crime data and danger zones variables
  List<DangerZone> _dangerZones = [];
  bool _showDangerZones = true;
  bool _isLoadingCrimeData = false;

  // Zone notification variables
  ZoneDetectionResult? _currentZoneStatus;
  String? _lastNotifiedZone;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 3), // Slower for better performance
      vsync: this,
    )..repeat(reverse: true);

    // Add listener to search controller for UI updates
    _searchController.addListener(() {
      setState(() {});
    });

    _initializeMarkers();
    _checkLocationPermission();
    _loadCrimeData();
    _initializeNotifications();
  }

  // Initialize notification service
  Future<void> _initializeNotifications() async {
    try {
      await NotificationService.initialize();
      await NotificationService.requestPermissions();
      print('Notifications initialized successfully');
    } catch (e) {
      print('Error initializing notifications: $e');
    }
  }

  void _initializeMarkers() {
    // Initialize with empty list for better performance
    // Markers will be added dynamically as needed
    _markers = [];
  }

  // Location permission and tracking methods using MapService
  Future<void> _checkLocationPermission() async {
    bool hasPermission = await MapService.requestLocationPermission();
    setState(() {
      _locationPermissionGranted = hasPermission;
    });

    if (hasPermission) {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    if (!_locationPermissionGranted) return;

    setState(() {
      _isLoadingLocation = true;
    });

    try {
      LatLng? location = await MapService.getCurrentLocation();

      setState(() {
        _currentLocation = location;
        _isLoadingLocation = false;
      });

      if (location != null) {
        // Add current location marker and center map
        _updateMarkersWithCurrentLocation();
        _mapController.move(location, 15.0);

        // Check for zone detection and show notification
        _checkZoneAndNotify(location);
      }
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

  // Zone detection and notification method
  Future<void> _checkZoneAndNotify(LatLng location) async {
    try {
      ZoneDetectionResult zoneStatus = await MapService.detectZoneAtLocation(
        location,
      );

      setState(() {
        _currentZoneStatus = zoneStatus;
      });

      if (zoneStatus.isInsideZone && zoneStatus.zone != null) {
        String zoneId =
            '${zoneStatus.zone!.center.latitude}-${zoneStatus.zone!.center.longitude}';

        // Only show notification if this is a new zone
        if (_lastNotifiedZone != zoneId) {
          _showSystemZoneNotification(zoneStatus);
          setState(() {
            _lastNotifiedZone = zoneId;
          });
        }
      } else {
        // Reset when not in any zone
        setState(() {
          _lastNotifiedZone = null;
        });
      }
    } catch (e) {
      print('Error checking zone: $e');
    }
  }

  // Show zone notification popup
  // Show system push notification for zone alerts
  Future<void> _showSystemZoneNotification(
    ZoneDetectionResult zoneStatus,
  ) async {
    if (zoneStatus.zone == null) return;

    try {
      // Show system notification
      await NotificationService.showZoneAlert(
        dangerLevel: zoneStatus.zone!.dangerLevel,
        locationName: zoneStatus.zone!.crimeData.location,
        distanceToCenter: zoneStatus.distanceToCenter ?? 0.0,
      );

      // For extreme danger, also show emergency alert
      if (zoneStatus.zone!.dangerLevel == DangerLevel.extreme) {
        await NotificationService.showEmergencyAlert(
          title: 'EXTREME DANGER ZONE',
          message:
              'You have entered an extremely dangerous area in ${zoneStatus.zone!.crimeData.location}. Consider leaving immediately for your safety!',
        );
      }

      print(
        'Zone notification sent: ${zoneStatus.zone!.dangerLevel.name} in ${zoneStatus.zone!.crimeData.location}',
      );
    } catch (e) {
      print('Error showing zone notification: $e');
    }
  }

  // Crime data loading method
  Future<void> _loadCrimeData() async {
    setState(() {
      _isLoadingCrimeData = true;
    });

    try {
      List<DangerZone> zones = await MapService.getDangerZones();
      setState(() {
        _dangerZones = zones;
        _isLoadingCrimeData = false;
      });
    } catch (e) {
      debugPrint('Error loading crime data: $e');
      setState(() {
        _isLoadingCrimeData = false;
      });
    }
  }

  // Optimized search functionality with debouncing and caching
  void _onSearchChanged(String query) {
    // Cancel previous timer
    _searchDebounceTimer?.cancel();

    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
        _hasSearchError = false;
        _lastSearchQuery = '';
      });
      return;
    }

    // Set loading state immediately for better UX
    setState(() {
      _isSearching = true;
      _hasSearchError = false;
    });

    // Debounce search requests
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    final trimmedQuery = query.trim().toLowerCase();

    // Avoid duplicate searches
    if (trimmedQuery == _lastSearchQuery) {
      setState(() {
        _isSearching = false;
      });
      return;
    }

    _lastSearchQuery = trimmedQuery;

    // Check cache first
    final cacheKey = '$trimmedQuery|$_selectedFilter';
    if (_searchCache.containsKey(cacheKey)) {
      setState(() {
        _searchResults = _searchCache[cacheKey]!;
        _isSearching = false;
        _hasSearchError = false;
      });
      return;
    }

    try {
      String searchQuery = query;

      // Add filter to the search query if not 'all'
      if (_selectedFilter != 'all') {
        final filterLabel = _searchFilters.firstWhere(
          (f) => f['key'] == _selectedFilter,
        )['label'];
        searchQuery = '$filterLabel near $query';
      }

      List<SearchResult> results = await MapService.searchLocation(searchQuery);

      // Filter results based on selected category
      List<SearchResult> filteredResults = results;
      if (_selectedFilter != 'all') {
        filteredResults = results.where((result) {
          return _matchesFilter(result, _selectedFilter);
        }).toList();
      }

      // Cache results with size management
      _cacheSearchResults(cacheKey, filteredResults);

      if (mounted) {
        setState(() {
          _searchResults = filteredResults;
          _isSearching = false;
          _hasSearchError = false;
        });
      }
    } catch (e) {
      debugPrint('Search error: $e');
      if (mounted) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
          _hasSearchError = true;
        });
      }
    }
  }

  void _cacheSearchResults(String key, List<SearchResult> results) {
    // Manage cache size
    if (_searchCache.length >= _maxCacheSize) {
      // Remove oldest entries (simple FIFO)
      final keys = _searchCache.keys.toList();
      for (int i = 0; i < keys.length - _maxCacheSize + 1; i++) {
        _searchCache.remove(keys[i]);
      }
    }
    _searchCache[key] = results;
  }

  void _clearSearch() {
    _searchController.clear();
    _searchDebounceTimer?.cancel();
    setState(() {
      _searchResults = [];
      _isSearching = false;
      _hasSearchError = false;
      _lastSearchQuery = '';
      _showFilters = false;
    });
    _searchFocusNode.unfocus();
  }

  Widget _buildSearchResults() {
    if (_isSearching) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20.w,
            height: 20.w,
            child: const CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE53E3E)),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            'Searching...',
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
          ),
        ],
      );
    }

    if (_hasSearchError) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red[400], size: 20.w),
          SizedBox(width: 8.w),
          Text(
            'Search failed. Try again.',
            style: TextStyle(fontSize: 14.sp, color: Colors.red[400]),
          ),
        ],
      );
    }

    if (_searchResults.isEmpty) {
      return Text(
        'No results found',
        style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
        textAlign: TextAlign.center,
      );
    }

    return Column(
      children: _searchResults.take(3).map((result) {
        return ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.location_on,
            color: const Color(0xFFE53E3E),
            size: 20.w,
          ),
          title: Text(
            result.shortName,
            style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            result.displayName,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => _selectSearchResult(result),
        );
      }).toList(),
    );
  }

  bool _matchesFilter(SearchResult result, String filter) {
    final displayName = result.displayName.toLowerCase();
    final shortName = result.shortName.toLowerCase();

    switch (filter) {
      case 'hospital':
        return displayName.contains('hospital') ||
            displayName.contains('clinic') ||
            displayName.contains('medical') ||
            shortName.contains('hospital');
      case 'restaurant':
        return displayName.contains('restaurant') ||
            displayName.contains('cafe') ||
            displayName.contains('food') ||
            displayName.contains('dining') ||
            shortName.contains('restaurant');
      case 'shop':
        return displayName.contains('shop') ||
            displayName.contains('store') ||
            displayName.contains('market') ||
            displayName.contains('mall') ||
            shortName.contains('shop');
      case 'hotel':
        return displayName.contains('hotel') ||
            displayName.contains('motel') ||
            displayName.contains('inn') ||
            displayName.contains('lodge') ||
            shortName.contains('hotel');
      case 'gas_station':
        return displayName.contains('gas') ||
            displayName.contains('fuel') ||
            displayName.contains('petrol') ||
            displayName.contains('station') ||
            shortName.contains('gas');
      case 'bank':
        return displayName.contains('bank') ||
            displayName.contains('atm') ||
            displayName.contains('finance') ||
            shortName.contains('bank');
      case 'pharmacy':
        return displayName.contains('pharmacy') ||
            displayName.contains('chemist') ||
            displayName.contains('drug') ||
            shortName.contains('pharmacy');
      default:
        return true;
    }
  }

  void _selectSearchResult(SearchResult result) {
    // Move map to selected location
    _mapController.move(result.location, 15.0);

    // Add marker for searched location
    _addSearchMarker(result);

    // Clear search and hide results
    _clearSearch();
  }

  void _addSearchMarker(SearchResult result) {
    // Optimize marker updates by batching changes
    final List<Marker> updatedMarkers = List<Marker>.from(_markers);

    // Remove existing search markers efficiently
    updatedMarkers.removeWhere(
      (marker) => marker.key == const ValueKey('search_marker'),
    );

    // Create search marker using modern Leaflet 2.0-style factory
    final searchMarker = ModernMarkerFactory.createMarkerWithPopup(
      key: const ValueKey('search_marker'),
      point: result.location,
      popupTitle: result.shortName,
      popupContent: result.displayName,
      onTap: () => _showMarkerPopup(result.shortName, result.displayName),
      markerChild: Container(
        width: 60.w,
        height: 60.w,
        decoration: const BoxDecoration(
          color: Colors.orange,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.place, color: Colors.white, size: 24),
      ),
    );

    updatedMarkers.add(searchMarker);

    // Update markers efficiently
    setState(() {
      _markers = updatedMarkers;
    });
  }

  void _updateMarkersWithCurrentLocation() {
    if (_currentLocation == null) return;

    // Optimize marker updates by batching changes
    final List<Marker> updatedMarkers = List<Marker>.from(_markers);

    // Remove existing current location marker efficiently
    updatedMarkers.removeWhere(
      (marker) => marker.key == const ValueKey('current_location_marker'),
    );

    // Create current location marker using modern Leaflet 2.0-style factory
    final locationMarker = ModernMarkerFactory.createMarkerWithPopup(
      key: const ValueKey('current_location_marker'),
      point: _currentLocation!,
      popupTitle: 'Your Location',
      popupContent: 'This is your current location',
      onTap: () =>
          _showMarkerPopup('Your Location', 'This is your current location'),
      markerChild: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Simplified pulsing circle for better performance
              Transform.scale(
                scale: 1.0 + (_pulseController.value * 0.2),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(
                      alpha: 0.3 - (_pulseController.value * 0.2),
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.blue.withValues(
                        alpha: 0.5 - (_pulseController.value * 0.3),
                      ),
                      width: 2,
                    ),
                  ),
                ),
              ),
              // Inner location dot
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    // Add the location marker to the updated list
    updatedMarkers.add(locationMarker);

    // Update markers efficiently with batched changes
    setState(() {
      _markers = updatedMarkers;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _pulseController.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(
                height:
                    MediaQuery.of(context).size.height *
                    0.6, // 60% of screen height
                child: _buildMapView(),
              ),
              _buildBottomFeatures(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Home',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          IconButton(
            onPressed: () {
              // Navigate to settings
            },
            icon: Icon(Icons.settings, color: Colors.grey[600], size: 24.w),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView() {
    return Stack(
      children: [
        Container(margin: EdgeInsets.all(0), child: _buildMapWidget()),

        // Search Bar
        Positioned(
          top: 16.h,
          left: 16.w,
          right: 16.w,
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.search, color: Colors.grey[500], size: 20.w),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        decoration: InputDecoration(
                          hintText: _selectedFilter == 'all'
                              ? 'Search location...'
                              : 'Search ${_searchFilters.firstWhere((f) => f['key'] == _selectedFilter)['label']}...',
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 16.sp,
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? GestureDetector(
                                  onTap: _clearSearch,
                                  child: Icon(
                                    Icons.clear,
                                    color: Colors.grey[500],
                                    size: 20.w,
                                  ),
                                )
                              : null,
                        ),
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    // Filter Button
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _showFilters = !_showFilters;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: _selectedFilter != 'all'
                              ? const Color(0xFFE53E3E).withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.filter_list,
                          color: _selectedFilter != 'all'
                              ? const Color(0xFFE53E3E)
                              : Colors.grey[600],
                          size: 20.w,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    if (_isSearching)
                      SizedBox(
                        width: 20.w,
                        height: 20.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: const Color(0xFFE53E3E),
                        ),
                      ),
                  ],
                ),
              ),

              // Filter Options Dropdown
              if (_showFilters)
                Container(
                  margin: EdgeInsets.only(top: 8.h),
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter by Category',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Wrap(
                        spacing: 8.w,
                        runSpacing: 8.h,
                        children: _searchFilters.map((filter) {
                          final isSelected = _selectedFilter == filter['key'];
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedFilter = filter['key'];
                                _showFilters = false;
                              });
                              // Re-search if there's text
                              if (_searchController.text.isNotEmpty) {
                                _onSearchChanged(_searchController.text);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFE53E3E)
                                    : Colors.grey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: isSelected
                                      ? const Color(0xFFE53E3E)
                                      : Colors.grey.withValues(alpha: 0.3),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    filter['icon'],
                                    size: 16.w,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey[600],
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    filter['label'],
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.grey[600],
                                      fontWeight: isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),

              // Search Results Dropdown
              if (_isSearching || _hasSearchError || _searchResults.isNotEmpty)
                Container(
                  margin: EdgeInsets.only(top: 8.h),
                  padding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 16.w,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _buildSearchResults(),
                ),
            ],
          ),
        ),

        // Map Type Selector - positioned to avoid search overlay and filters
        Positioned(
          top: (_searchResults.isNotEmpty || _showFilters) ? 300.h : 100.h,
          left: 16.w,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildMapTypeOption(
                  icon: Icons.map_outlined,
                  label: 'Default',
                  isSelected: _isDefaultMapType,
                  onTap: () => _switchMapType(true),
                ),
                Container(width: 80.w, height: 1, color: Colors.grey[200]),
                _buildMapTypeOption(
                  icon: Icons.satellite_alt,
                  label: 'Satellite',
                  isSelected: !_isDefaultMapType,
                  onTap: () => _switchMapType(false),
                ),
              ],
            ),
          ),
        ),

        // Map Controls (Compass, Zoom, Location)
        Positioned(
          bottom: 20.h,
          right: 16.w,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Danger Zones Toggle Button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _showDangerZones = !_showDangerZones;
                  });
                },
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: _showDangerZones
                        ? const Color(0xFFE53E3E)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: _isLoadingCrimeData
                      ? SizedBox(
                          width: 24.w,
                          height: 24.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _showDangerZones
                                  ? Colors.white
                                  : const Color(0xFFE53E3E),
                            ),
                          ),
                        )
                      : Icon(
                          Icons.security,
                          color: _showDangerZones
                              ? Colors.white
                              : const Color(0xFFE53E3E),
                          size: 24.w,
                        ),
                ),
              ),
              SizedBox(height: 12.h),
              // Compass Button
              GestureDetector(
                onTap: () {
                  setState(() {
                    _mapRotation = 0.0;
                  });
                  _mapController.rotate(0.0);
                },
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Transform.rotate(
                    angle: -_mapRotation,
                    child: Icon(
                      Icons.navigation,
                      color: Colors.black,
                      size: 24.w,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // Current Location Button
              if (_locationPermissionGranted)
                GestureDetector(
                  onTap: () {
                    if (_currentLocation != null) {
                      _mapController.move(_currentLocation!, 15.0);
                    } else {
                      _getCurrentLocation();
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: _isLoadingLocation
                        ? SizedBox(
                            width: 24.w,
                            height: 24.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: const Color(0xFFE53E3E),
                            ),
                          )
                        : Container(
                            padding: EdgeInsets.all(2.w),
                            decoration: _currentLocation != null
                                ? BoxDecoration(
                                    color: const Color(
                                      0xFFE53E3E,
                                    ).withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  )
                                : null,
                            child: Icon(
                              Icons.my_location,
                              color: _currentLocation != null
                                  ? const Color(0xFFE53E3E)
                                  : Colors.grey,
                              size: 24.w,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapWidget() {
    return GestureDetector(
      onTap: () => _openFullScreenMap(),
      child: FlutterMap(
        mapController: _mapController,
        options: ModernMapFactory.createMapOptions(
          center: _currentLocation ?? _initialCenter,
          zoom: _initialZoom,
          rotation: _mapRotation,
          minZoom: 2.0,
          maxZoom: 18.0,
          enableRotation: false, // Disable rotation for performance
          onPositionChanged: ModernMapEvents.onMoveEnd((center, zoom) {
            if (mounted) {
              setState(() {
                _mapRotation = _mapController.camera.rotation;
              });
            }
          }),
          onTap: ModernMapEvents.onMapClick((point) {
            debugPrint('Map clicked at: $point');
          }),
        ),
        children: _buildMapLayers(),
      ),
    );
  }

  /// Build map layers following Leaflet 2.0 modular pattern
  List<Widget> _buildMapLayers() {
    List<Widget> layers = [];

    // Base tile layer - equivalent to tiles.addTo(map) in Leaflet 2.0
    if (_isDefaultMapType) {
      layers.add(ModernMapLayers.openStreetMapLayer());
    } else {
      layers.add(ModernMapLayers.satelliteLayer());
      layers.add(ModernMapLayers.labelsOverlayLayer());
    }

    // Crime data danger zones layer - equivalent to circle.addTo(map) in Leaflet 2.0
    if (_showDangerZones && _dangerZones.isNotEmpty) {
      final circles = _dangerZones.map((zone) {
        return ModernMarkerFactory.createCircle(
          point: zone.center,
          radius: zone.radius,
          color: Color(zone.overlayColor),
          borderColor: Color(zone.borderColor),
          borderStrokeWidth: 2.0,
          useRadiusInMeter: true,
        );
      }).toList();

      layers.add(ModernMapLayers.createCircleLayer(circles));
    }

    // Marker layer - equivalent to marker.addTo(map) in Leaflet 2.0
    if (_markers.isNotEmpty) {
      layers.add(ModernMapLayers.createMarkerLayer(_markers));
    }

    return layers;
  }

  void _openFullScreenMap() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenMapView(
          initialCenter: _currentLocation ?? _initialCenter,
          markers: _markers,
          currentLocation: _currentLocation,
          onLocationUpdate: () => _getCurrentLocation(),
          isLocationLoading: _isLoadingLocation,
          locationPermissionGranted: _locationPermissionGranted,
          initialMapType: _isDefaultMapType,
          dangerZones: _dangerZones,
          showDangerZones: _showDangerZones,
        ),
      ),
    );
  }

  void _navigateToSOSScreen() {
    // Navigate directly to the Emergency/SOS screen
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const EmergencyScreen()));
  }

  void _showMarkerPopup(String title, String description) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          content: Text(
            description,
            style: TextStyle(fontSize: 14.sp, color: Colors.grey[600]),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFFE53E3E),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Map Type Methods
  void _switchMapType(bool isDefault) {
    setState(() {
      _isDefaultMapType = isDefault;
    });
  }

  Widget _buildMapTypeOption({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80.w,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE53E3E).withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20.w,
              color: isSelected ? const Color(0xFFE53E3E) : Colors.grey[600],
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFFE53E3E) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomFeatures() {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Emergency and Nearby Services - Side by Side Layout
          Container(
            margin: EdgeInsets.all(16.w),
            child: Row(
              children: [
                // Emergency SOS Button - Left Side
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: () => _navigateToSOSScreen(),
                      child: Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF4444), Color(0xFFCC0000)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(14.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFFF4444,
                              ).withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.emergency,
                                color: Colors.white,
                                size: 24.w,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'Emergency',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'SOS & Report',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 12.w), // Space between buttons
                // Nearby Essentials Button - Right Side
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14.r),
                      onTap: () => _showNearbyServices(),
                      child: Container(
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE53E3E),
                          borderRadius: BorderRadius.circular(14.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(
                                0xFFE53E3E,
                              ).withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: EdgeInsets.all(10.w),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                Icons.place,
                                color: Colors.white,
                                size: 24.w,
                              ),
                            ),
                            SizedBox(height: 10.h),
                            Text(
                              'Nearby',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              'Find Services',
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ), // Digital Tourist ID
          Container(
            margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.w),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5F5),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: const Color(0xFFFFE0E0)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Digital Tourist ID',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFFE53E3E),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Scan QR Code',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Access your digital tourist ID for quick identification and assistance.',
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: const Color(0xFF6B7280),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD4CC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.qr_code,
                      size: 32.w,
                      color: const Color(0xFFE53E3E),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showNearbyServices() {
    // Navigate to nearby essentials screen
  }
}

// Full Screen Map View
class FullScreenMapView extends StatefulWidget {
  final LatLng initialCenter;
  final List<Marker> markers;
  final LatLng? currentLocation;
  final VoidCallback onLocationUpdate;
  final bool isLocationLoading;
  final bool locationPermissionGranted;
  final bool initialMapType;
  final List<DangerZone> dangerZones;
  final bool showDangerZones;

  const FullScreenMapView({
    super.key,
    required this.initialCenter,
    required this.markers,
    this.currentLocation,
    required this.onLocationUpdate,
    required this.isLocationLoading,
    required this.locationPermissionGranted,
    required this.initialMapType,
    required this.dangerZones,
    required this.showDangerZones,
  });

  @override
  State<FullScreenMapView> createState() => _FullScreenMapViewState();
}

class _FullScreenMapViewState extends State<FullScreenMapView> {
  late MapController _mapController;
  late bool _isDefaultMapType;
  late bool _showDangerZones;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _isDefaultMapType = widget.initialMapType;
    _showDangerZones = widget.showDangerZones;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Full screen map
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.currentLocation ?? widget.initialCenter,
              initialZoom: 15.0,
              // Enable all gestures including rotation and tilt
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
                enableMultiFingerGestureRace: true,
              ),
            ),
            children: [
              // Base tile layer
              TileLayer(
                urlTemplate: _isDefaultMapType
                    ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png' // Default/Street Map
                    : 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', // Satellite
                userAgentPackageName: 'com.example.smart_tourist_app_flutter',
                maxNativeZoom: 19,
                maxZoom: 19,
              ),
              // Enhanced labels for default view - Roads and Transportation
              if (_isDefaultMapType)
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.example.smart_tourist_app_flutter',
                  maxNativeZoom: 19,
                  maxZoom: 19,
                ),
              // Enhanced labels for default view - Places, Buildings, and Features
              if (_isDefaultMapType)
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.example.smart_tourist_app_flutter',
                  maxNativeZoom: 19,
                  maxZoom: 19,
                ),
              // Additional detailed labels for buildings, water features, and POIs
              if (_isDefaultMapType)
                TileLayer(
                  urlTemplate:
                      'https://cartodb-basemaps-{s}.global.ssl.fastly.net/light_only_labels/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.smart_tourist_app_flutter',
                  subdomains: const ['a', 'b', 'c', 'd'],
                  maxNativeZoom: 18,
                  maxZoom: 18,
                ),
              // Labels overlay for satellite view
              if (!_isDefaultMapType)
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Transportation/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.example.smart_tourist_app_flutter',
                  maxNativeZoom: 19,
                  maxZoom: 19,
                ),
              // Additional labels for places and boundaries
              if (!_isDefaultMapType)
                TileLayer(
                  urlTemplate:
                      'https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/{z}/{y}/{x}',
                  userAgentPackageName: 'com.example.smart_tourist_app_flutter',
                  maxNativeZoom: 19,
                  maxZoom: 19,
                ),
              // Crime data danger zones layer
              if (_showDangerZones && widget.dangerZones.isNotEmpty)
                CircleLayer(
                  circles: widget.dangerZones.map((zone) {
                    return CircleMarker(
                      point: zone.center,
                      radius: zone.radius, // radius in meters
                      useRadiusInMeter: true,
                      color: Color(zone.overlayColor),
                      borderColor: Color(zone.borderColor),
                      borderStrokeWidth: 2.0,
                    );
                  }).toList(),
                ),
              // Marker layer
              MarkerLayer(markers: widget.markers),
            ],
          ),

          // Back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16.h,
            left: 16.w,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.arrow_back, color: Colors.black, size: 24.w),
              ),
            ),
          ),

          // Map Type Selector (Full-screen)
          Positioned(
            top: MediaQuery.of(context).padding.top + 80.h,
            left: 16.w,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildFullScreenMapTypeOption(
                    icon: Icons.map_outlined,
                    label: 'Default',
                    isSelected: _isDefaultMapType,
                    onTap: () => _switchFullScreenMapType(true),
                  ),
                  Container(width: 80.w, height: 1, color: Colors.grey[200]),
                  _buildFullScreenMapTypeOption(
                    icon: Icons.satellite_alt,
                    label: 'Satellite',
                    isSelected: !_isDefaultMapType,
                    onTap: () => _switchFullScreenMapType(false),
                  ),
                ],
              ),
            ),
          ),

          // Location controls
          Positioned(
            bottom: 100.h,
            right: 16.w,
            child: Column(
              children: [
                // Danger zones toggle button
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _showDangerZones = !_showDangerZones;
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: _showDangerZones
                          ? const Color(0xFFE53E3E)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.security,
                      color: _showDangerZones
                          ? Colors.white
                          : const Color(0xFFE53E3E),
                      size: 24.w,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                // Current location button
                if (widget.locationPermissionGranted)
                  GestureDetector(
                    onTap: () {
                      if (widget.currentLocation != null) {
                        _mapController.move(widget.currentLocation!, 15.0);
                      } else {
                        widget.onLocationUpdate();
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: widget.isLocationLoading
                          ? SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: const Color(0xFFE53E3E),
                              ),
                            )
                          : Icon(
                              Icons.my_location,
                              color: widget.currentLocation != null
                                  ? const Color(0xFFE53E3E)
                                  : Colors.grey,
                              size: 24.w,
                            ),
                    ),
                  ),
                SizedBox(height: 12.h),

                // Zoom in button
                GestureDetector(
                  onTap: () {
                    final zoom = _mapController.camera.zoom;
                    _mapController.move(_mapController.camera.center, zoom + 1);
                  },
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.add, color: Colors.black, size: 24.w),
                  ),
                ),
                SizedBox(height: 8.h),

                // Zoom out button
                GestureDetector(
                  onTap: () {
                    final zoom = _mapController.camera.zoom;
                    _mapController.move(_mapController.camera.center, zoom - 1);
                  },
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(Icons.remove, color: Colors.black, size: 24.w),
                  ),
                ),
              ],
            ),
          ),

          // Map type and info overlay
          Positioned(
            top: MediaQuery.of(context).padding.top + 80.h,
            left: 16.w,
            right: 16.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(12.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(Icons.map, color: Colors.grey[600], size: 20.w),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Tap markers for more information',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Map Type Methods for Full-screen View
  void _switchFullScreenMapType(bool isDefault) {
    setState(() {
      _isDefaultMapType = isDefault;
    });
  }

  Widget _buildFullScreenMapTypeOption({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80.w,
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE53E3E).withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20.w,
              color: isSelected ? const Color(0xFFE53E3E) : Colors.grey[600],
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? const Color(0xFFE53E3E) : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
