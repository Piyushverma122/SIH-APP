import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Design size for responsive UI (based on common mobile screen size)
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Smart Tourist App - Flutter Map Demo',
          debugShowCheckedModeBanner: false,

          // Material Design 3 Theme
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE53E3E), // Primary red color
              brightness: Brightness.light,
            ),

            // App Bar Theme
            appBarTheme: AppBarTheme(
              elevation: 0,
              centerTitle: true,
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Card Theme
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              color: Colors.white,
            ),

            // Elevated Button Theme
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE53E3E),
                foregroundColor: Colors.white,
                elevation: 2,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),

            // Text Button Theme
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFE53E3E),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
            ),

            // Input Decoration Theme
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: const BorderSide(
                  color: Color(0xFFE53E3E),
                  width: 2,
                ),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),

            // Icon Theme
            iconTheme: IconThemeData(color: Colors.grey[600], size: 24.w),

            // Floating Action Button Theme
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: Color(0xFFE53E3E),
              foregroundColor: Colors.white,
              elevation: 4,
            ),

            // Bottom Navigation Bar Theme
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              backgroundColor: Colors.white,
              selectedItemColor: const Color(0xFFE53E3E),
              unselectedItemColor: Colors.grey[500],
              type: BottomNavigationBarType.fixed,
              elevation: 8,
            ),

            // Dialog Theme
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16.r),
              ),
              backgroundColor: Colors.white,
              elevation: 8,
            ),

            // Scaffold Background Color
            scaffoldBackgroundColor: const Color(0xFFF5F5F5),
          ),

          // Home page
          home: const SmartTouristMapDemo(),
        );
      },
    );
  }
}

/// Main demo page showcasing the enhanced Flutter Map with all features
class SmartTouristMapDemo extends StatelessWidget {
  const SmartTouristMapDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Map Demo'),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.1),
      ),
      body: Column(
        children: [
          // Feature highlights banner
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(16.w),
            color: const Color(0xFFE53E3E).withValues(alpha: 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🗺️ Enhanced Flutter Map Features:',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFE53E3E),
                  ),
                ),
                SizedBox(height: 8.h),
                _buildFeatureText(
                  '✅ Search locations with OpenStreetMap Nominatim API',
                ),
                _buildFeatureText(
                  '✅ Current location tracking with permissions',
                ),
                _buildFeatureText('✅ Compass and rotation gestures'),
                _buildFeatureText('✅ Zoom in/out controls'),
                _buildFeatureText('✅ Pan, tilt, and multi-finger gestures'),
                _buildFeatureText('✅ Full-screen map view'),
                _buildFeatureText('✅ Interactive markers with popups'),
              ],
            ),
          ),

          // Map container
          Expanded(child: const HomeScreen()),
        ],
      ),

      // Floating Action Button for centering to current location
      floatingActionButton: Builder(
        builder: (context) {
          return FloatingActionButton.extended(
            onPressed: () {
              _showMapInstructions(context);
            },
            icon: const Icon(Icons.help_outline),
            label: const Text('Instructions'),
            tooltip: 'How to use the map',
          );
        },
      ),
    );
  }

  Widget _buildFeatureText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 4.h),
      child: Text(
        text,
        style: TextStyle(fontSize: 12.sp, color: Colors.grey[700]),
      ),
    );
  }

  void _showMapInstructions(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.map, color: const Color(0xFFE53E3E), size: 24.w),
              SizedBox(width: 8.w),
              Text(
                'How to Use the Map',
                style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildInstructionItem(
                  icon: Icons.search,
                  title: 'Search Locations',
                  description:
                      'Type in the search bar to find places worldwide using OpenStreetMap.',
                ),
                SizedBox(height: 12.h),
                _buildInstructionItem(
                  icon: Icons.my_location,
                  title: 'Current Location',
                  description:
                      'Tap the location button to center the map on your current position.',
                ),
                SizedBox(height: 12.h),
                _buildInstructionItem(
                  icon: Icons.navigation,
                  title: 'Compass & Rotation',
                  description:
                      'Rotate the map with two fingers. Tap compass to reset to north.',
                ),
                SizedBox(height: 12.h),
                _buildInstructionItem(
                  icon: Icons.fullscreen,
                  title: 'Full-Screen Mode',
                  description:
                      'Tap anywhere on the map to open it in full-screen mode.',
                ),
                SizedBox(height: 12.h),
                _buildInstructionItem(
                  icon: Icons.location_on,
                  title: 'Interactive Markers',
                  description:
                      'Tap markers to see detailed information about locations.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Got It!',
                style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInstructionItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: const Color(0xFFE53E3E).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, size: 16.w, color: const Color(0xFFE53E3E)),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                description,
                style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
