import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../screens/working_note_editor.dart';
import '../widgets/voice_recording_widget.dart';

class SimpleAddNoteFAB extends StatefulWidget {
  const SimpleAddNoteFAB({super.key});

  @override
  State<SimpleAddNoteFAB> createState() => _SimpleAddNoteFABState();
}

class _SimpleAddNoteFABState extends State<SimpleAddNoteFAB>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Quick Note Button
        if (_isExpanded) ...[
          _buildQuickActionButton(
            context,
            Icons.note_add,
            'Quick Note',
            theme.primaryColor,
            () => _createNote(context, 'Quick Note'),
          ).animate().slideX(begin: 0.3, duration: 150.ms).fadeIn(),

          const SizedBox(height: 8),

          // Voice Note Button
          _buildQuickActionButton(
            context,
            Icons.mic,
            'Voice Note',
            Colors.orange,
            () => _createVoiceNote(context),
          )
              .animate()
              .slideX(begin: 0.3, delay: 50.ms, duration: 150.ms)
              .fadeIn(),

          const SizedBox(height: 8),

          // Camera Note Button
          _buildQuickActionButton(
            context,
            Icons.camera_alt,
            'Camera Note',
            Colors.green,
            () => _createCameraNote(context),
          )
              .animate()
              .slideX(begin: 0.3, delay: 100.ms, duration: 150.ms)
              .fadeIn(),

          const SizedBox(height: 8),

          // Photo Note Button
          _buildQuickActionButton(
            context,
            Icons.photo,
            'Photo Note',
            Colors.blue,
            () => _createPhotoNote(context),
          )
              .animate()
              .slideX(begin: 0.3, delay: 150.ms, duration: 150.ms)
              .fadeIn(),

          const SizedBox(height: 8),

          // Drawing Note Button
          _buildQuickActionButton(
            context,
            Icons.brush,
            'Drawing',
            Colors.purple,
            () => _createDrawingNote(context),
          )
              .animate()
              .slideX(begin: 0.3, delay: 200.ms, duration: 150.ms)
              .fadeIn(),

          const SizedBox(height: 8),

          // File Attachment Button
          _buildQuickActionButton(
            context,
            Icons.attach_file,
            'File',
            Colors.indigo,
            () => _createFileNote(context),
          )
              .animate()
              .slideX(begin: 0.3, delay: 250.ms, duration: 150.ms)
              .fadeIn(),

          const SizedBox(height: 8),

          // Video Note Button
          _buildQuickActionButton(
            context,
            Icons.video_camera_back,
            'Video',
            Colors.red,
            () => _createVideoNote(context),
          )
              .animate()
              .slideX(begin: 0.3, delay: 300.ms, duration: 150.ms)
              .fadeIn(),

          const SizedBox(height: 16),
        ],

        // Main FAB
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: theme.primaryColor.withOpacity(0.3),
                blurRadius: _isExpanded ? 12 : 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: FloatingActionButton(
            onPressed: _toggleExpanded,
            backgroundColor: theme.primaryColor,
            elevation: 0,
            child: AnimatedRotation(
              turns: _isExpanded ? 0.125 : 0.0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) {
                  return ScaleTransition(scale: animation, child: child);
                },
                child: Icon(
                  _isExpanded ? Icons.close : Icons.add,
                  key: ValueKey(_isExpanded),
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                  fontSize: 11,
                ),
          ),
        ),
        const SizedBox(width: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: 44,
          height: 44,
          child: FloatingActionButton.small(
            onPressed: onPressed,
            backgroundColor: color,
            heroTag: label,
            elevation: 4,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                key: ValueKey(icon),
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  void _createNote(BuildContext context, String initialTitle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkingNoteEditor(
          initialTitle: initialTitle,
        ),
      ),
    ).then((_) {
      // Close the expanded menu after creating note
      if (_isExpanded) {
        _toggleExpanded();
      }
    });
  }

  void _createVoiceNote(BuildContext context) async {
    try {
      final recordingPath = await showVoiceRecordingBottomSheet(context);
      if (recordingPath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkingNoteEditor(
              initialTitle: 'Voice Note',
              attachmentPath: recordingPath,
              noteType: 'voice',
            ),
          ),
        ).then((_) {
          if (_isExpanded) {
            _toggleExpanded();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating voice note: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _createCameraNote(BuildContext context) async {
    try {
      final imagePath = await _takePicture(context);
      if (imagePath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkingNoteEditor(
              initialTitle: 'Camera Note',
              attachmentPath: imagePath,
              noteType: 'camera',
            ),
          ),
        ).then((_) {
          if (_isExpanded) {
            _toggleExpanded();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating camera note: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _createPhotoNote(BuildContext context) async {
    try {
      final imagePath = await _pickImage(context);
      if (imagePath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkingNoteEditor(
              initialTitle: 'Photo Note',
              attachmentPath: imagePath,
              noteType: 'photo',
            ),
          ),
        ).then((_) {
          if (_isExpanded) {
            _toggleExpanded();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating photo note: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _createDrawingNote(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkingNoteEditor(
          initialTitle: 'Drawing Note',
          noteType: 'drawing',
        ),
      ),
    ).then((_) {
      if (_isExpanded) {
        _toggleExpanded();
      }
    });
  }

  Future<String?> _takePicture(BuildContext context) async {
    // Show camera options dialog with focus options
    return await _showCameraOptionsDialog(context);
  }

  Future<String?> _showCameraOptionsDialog(BuildContext context) async {
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.camera_alt, color: Colors.green),
              SizedBox(width: 8),
              Text('Camera Options', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildCameraOption(
                context,
                Icons.photo_camera,
                'Take Photo',
                'Standard photo with auto-focus',
                () => Navigator.pop(context, _simulateCamera('photo')),
              ),
              SizedBox(height: 12),
              _buildCameraOption(
                context,
                Icons.center_focus_strong,
                'Macro Focus',
                'Close-up shots with macro focus',
                () => Navigator.pop(context, _simulateCamera('macro')),
              ),
              SizedBox(height: 12),
              _buildCameraOption(
                context,
                Icons.landscape,
                'Landscape Focus',
                'Wide shots with infinity focus',
                () => Navigator.pop(context, _simulateCamera('landscape')),
              ),
              SizedBox(height: 12),
              _buildCameraOption(
                context,
                Icons.portrait,
                'Portrait Mode',
                'Portrait with background blur',
                () => Navigator.pop(context, _simulateCamera('portrait')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCameraOption(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.green, size: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _simulateCamera(String mode) {
    // Simulate taking photo with different focus modes
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📸 Photo taken with $mode mode (simulated)'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    return 'camera_${mode}_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  Future<String?> _pickImage(BuildContext context) async {
    // Simulate image picker functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🖼️ Photo gallery opened (simulated)'),
        duration: Duration(seconds: 2),
      ),
    );

    // In a real app, you would use image_picker package
    await Future.delayed(const Duration(seconds: 1));

    return 'simulated_photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  void _createFileNote(BuildContext context) async {
    try {
      final filePath = await _pickFile(context);
      if (filePath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkingNoteEditor(
              initialTitle: 'File Attachment',
              attachmentPath: filePath,
              noteType: 'file',
            ),
          ),
        ).then((_) {
          if (_isExpanded) {
            _toggleExpanded();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error attaching file: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _createVideoNote(BuildContext context) async {
    try {
      final videoPath = await _recordVideo(context);
      if (videoPath != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WorkingNoteEditor(
              initialTitle: 'Video Note',
              attachmentPath: videoPath,
              noteType: 'video',
            ),
          ),
        ).then((_) {
          if (_isExpanded) {
            _toggleExpanded();
          }
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error creating video note: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<String?> _pickFile(BuildContext context) async {
    // Show file type selection dialog
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.attach_file, color: Colors.indigo),
              SizedBox(width: 8),
              Text('Attach File', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildFileOption(
                context,
                Icons.description,
                'Document',
                'PDF, DOC, TXT files',
                () => Navigator.pop(context, _simulateFilePicker('document')),
              ),
              SizedBox(height: 12),
              _buildFileOption(
                context,
                Icons.table_chart,
                'Spreadsheet',
                'XLS, CSV files',
                () =>
                    Navigator.pop(context, _simulateFilePicker('spreadsheet')),
              ),
              SizedBox(height: 12),
              _buildFileOption(
                context,
                Icons.slideshow,
                'Presentation',
                'PPT, PPTX files',
                () =>
                    Navigator.pop(context, _simulateFilePicker('presentation')),
              ),
              SizedBox(height: 12),
              _buildFileOption(
                context,
                Icons.folder,
                'Other Files',
                'Any file type',
                () => Navigator.pop(context, _simulateFilePicker('other')),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFileOption(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.indigo, size: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _simulateFilePicker(String fileType) {
    // Simulate file picker functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📎 $fileType file selected (simulated)'),
        backgroundColor: Colors.indigo,
        duration: Duration(seconds: 2),
      ),
    );

    return 'file_${fileType}_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<String?> _recordVideo(BuildContext context) async {
    // Show video recording options
    return showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: [
              Icon(Icons.video_camera_back, color: Colors.red),
              SizedBox(width: 8),
              Text('Video Options', style: TextStyle(fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildVideoOption(
                context,
                Icons.videocam,
                'Record Video',
                'Record new video',
                () => Navigator.pop(context, _simulateVideoRecording()),
              ),
              SizedBox(height: 12),
              _buildVideoOption(
                context,
                Icons.video_library,
                'Choose from Gallery',
                'Select existing video',
                () => Navigator.pop(context, _simulateVideoSelection()),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVideoOption(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.red, size: 24),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _simulateVideoRecording() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎥 Video recorded (simulated)'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );

    return 'video_recording_${DateTime.now().millisecondsSinceEpoch}.mp4';
  }

  String _simulateVideoSelection() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎬 Video selected from gallery (simulated)'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 2),
      ),
    );

    return 'video_gallery_${DateTime.now().millisecondsSinceEpoch}.mp4';
  }
}
