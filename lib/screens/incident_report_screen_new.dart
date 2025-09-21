import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class IncidentReportScreen extends StatefulWidget {
  const IncidentReportScreen({super.key});

  @override
  State<IncidentReportScreen> createState() => _IncidentReportScreenState();
}

class _IncidentReportScreenState extends State<IncidentReportScreen> {
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Report Incident',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),
            _buildUploadEvidenceSection(),
            SizedBox(height: 32.h),
            _buildDescriptionSection(),
            SizedBox(height: 32.h),
            _buildSubmitButton(),
            SizedBox(height: 100.h), // Space for bottom navigation
          ],
        ),
      ),
    );
  }

  Widget _buildUploadEvidenceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Upload Evidence',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 20.h),
        Row(
          children: [
            Expanded(
              child: _buildEvidenceOption(
                icon: Icons.photo_camera,
                label: 'Photo',
                onTap: () => _uploadPhoto(),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildEvidenceOption(
                icon: Icons.videocam,
                label: 'Video',
                onTap: () => _uploadVideo(),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        Row(
          children: [
            Expanded(
              child: _buildEvidenceOption(
                icon: Icons.mic,
                label: 'Audio',
                onTap: () => _uploadAudio(),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: _buildEvidenceOption(
                icon: Icons.description,
                label: 'Document',
                onTap: () => _uploadDocument(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEvidenceOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(24.w),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5F5),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: const Color(0xFFFFE0E0)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32.w, color: Colors.black),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Describe the Incident',
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        SizedBox(height: 16.h),
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F5),
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: const Color(0xFFFFE0E0)),
          ),
          child: TextField(
            controller: _descriptionController,
            maxLines: 8,
            decoration: InputDecoration(
              hintText: 'Provide as much detail as possible...',
              hintStyle: TextStyle(
                color: const Color(0xFF9CA3AF),
                fontSize: 16.sp,
              ),
              border: InputBorder.none,
            ),
            style: TextStyle(fontSize: 16.sp, color: Colors.black),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return GestureDetector(
      onTap: () => _submitReport(),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFFE53E3E),
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Submit Report',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8.w),
            Icon(Icons.send, color: Colors.white, size: 20.w),
          ],
        ),
      ),
    );
  }

  void _uploadPhoto() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Photo upload functionality')));
  }

  void _uploadVideo() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Video upload functionality')));
  }

  void _uploadAudio() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Audio upload functionality')));
  }

  void _uploadDocument() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document upload functionality')),
    );
  }

  void _submitReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Report submitted successfully!')),
    );
  }
}
