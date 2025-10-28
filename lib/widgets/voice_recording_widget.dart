import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/glassmorphic_widgets.dart';

class VoiceRecordingWidget extends StatefulWidget {
  final Function(String)? onRecordingComplete;

  const VoiceRecordingWidget({
    super.key,
    this.onRecordingComplete,
  });

  @override
  State<VoiceRecordingWidget> createState() => _VoiceRecordingWidgetState();
}

class _VoiceRecordingWidgetState extends State<VoiceRecordingWidget>
    with TickerProviderStateMixin {
  bool _isRecording = false;
  bool _isPlaying = false;
  String _recordingPath = '';
  int _recordingDuration = 0;
  late AnimationController _pulseController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassmorphicContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.mic,
                color: theme.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'Voice Recording',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Recording Visualization
          _buildRecordingVisualization(context, theme),

          const SizedBox(height: 24),

          // Recording Controls
          _buildRecordingControls(context, theme),

          if (_recordingPath.isNotEmpty) ...[
            const SizedBox(height: 24),
            _buildPlaybackControls(context, theme),
          ],

          const SizedBox(height: 16),

          // Status Text
          _buildStatusText(context, theme),
        ],
      ),
    );
  }

  Widget _buildRecordingVisualization(BuildContext context, ThemeData theme) {
    return Center(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return AnimatedContainer(
            duration: Duration(milliseconds: 300),
            width: _isRecording ? 100 : 90,
            height: _isRecording ? 100 : 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  theme.primaryColor.withOpacity(_isRecording ? 0.3 : 0.1),
                  theme.primaryColor.withOpacity(0.05),
                ],
              ),
              border: Border.all(
                color: theme.primaryColor.withOpacity(
                  _isRecording ? 0.5 + (_pulseController.value * 0.3) : 0.3,
                ),
                width: _isRecording ? 3 : 2,
              ),
              boxShadow: _isRecording
                  ? [
                      BoxShadow(
                        color: theme.primaryColor.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Center(
              child: AnimatedContainer(
                duration: Duration(milliseconds: 300),
                width: _isRecording ? 50 : 45,
                height: _isRecording ? 50 : 45,
                decoration: BoxDecoration(
                  color:
                      theme.primaryColor.withOpacity(_isRecording ? 0.8 : 0.6),
                  shape: BoxShape.circle,
                ),
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: 200),
                  child: Icon(
                    _isRecording ? Icons.mic : Icons.mic_none,
                    key: ValueKey(_isRecording),
                    color: Colors.white,
                    size: _isRecording ? 26 : 24,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecordingControls(BuildContext context, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Record/Stop Button
        AnimatedContainer(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          child: ElevatedButton.icon(
            onPressed: _toggleRecording,
            icon: AnimatedSwitcher(
              duration: Duration(milliseconds: 200),
              child: Icon(
                _isRecording ? Icons.stop : Icons.mic,
                key: ValueKey(_isRecording),
                size: 18,
              ),
            ),
            label: AnimatedSwitcher(
              duration: Duration(milliseconds: 200),
              child: Text(
                _isRecording ? 'Stop' : 'Record',
                key: ValueKey(_isRecording ? 'stop' : 'record'),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _isRecording ? Colors.red : theme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: _isRecording ? 6 : 3,
              shadowColor: (_isRecording ? Colors.red : theme.primaryColor)
                  .withOpacity(0.3),
            ),
          ),
        ),

        // Clear Button
        if (_recordingPath.isNotEmpty)
          AnimatedScale(
            scale: _recordingPath.isNotEmpty ? 1.0 : 0.0,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: OutlinedButton.icon(
              onPressed: _clearRecording,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Clear', style: TextStyle(fontSize: 14)),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error, width: 1.5),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaybackControls(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Play/Pause Button
          IconButton(
            onPressed: _togglePlayback,
            icon: Icon(
              _isPlaying ? Icons.pause : Icons.play_arrow,
              color: theme.primaryColor,
            ),
            style: IconButton.styleFrom(
              backgroundColor: theme.primaryColor.withOpacity(0.1),
            ),
          ),

          const SizedBox(width: 12),

          // Waveform visualization (mock)
          Expanded(
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, child) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(20, (index) {
                    final height = _isPlaying
                        ? 20 +
                            (10 * ((_waveController.value + index * 0.1) % 1))
                        : 10.0;
                    return Container(
                      width: 3,
                      height: height,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                );
              },
            ),
          ),

          const SizedBox(width: 12),

          // Duration
          Text(
            _formatDuration(_recordingDuration),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusText(BuildContext context, ThemeData theme) {
    String status;
    Color statusColor;

    if (_isRecording) {
      status = 'Recording... Tap stop when finished';
      statusColor = Colors.red;
    } else if (_recordingPath.isNotEmpty) {
      status = 'Recording saved! You can play it back or clear it';
      statusColor = Colors.green;
    } else {
      status = 'Tap the record button to start voice recording';
      statusColor = theme.colorScheme.onSurface.withOpacity(0.7);
    }

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: statusColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            status,
            style: theme.textTheme.bodySmall?.copyWith(
              color: statusColor,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }

  void _toggleRecording() async {
    if (_isRecording) {
      // Stop recording
      await _stopRecording();
    } else {
      // Start recording
      await _startRecording();
    }
  }

  void _togglePlayback() async {
    if (_isPlaying) {
      await _stopPlayback();
    } else {
      await _startPlayback();
    }
  }

  Future<void> _startRecording() async {
    try {
      // In a real implementation, you would use packages like:
      // - flutter_sound
      // - record
      // - audio_waveforms

      setState(() {
        _isRecording = true;
        _recordingDuration = 0;
      });

      _pulseController.repeat();

      // Simulate recording duration counter
      _simulateRecording();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎤 Recording started (simulated)'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error starting recording: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopRecording() async {
    try {
      setState(() {
        _isRecording = false;
        _recordingPath =
            'simulated_recording_${DateTime.now().millisecondsSinceEpoch}.wav';
      });

      _pulseController.stop();

      widget.onRecordingComplete?.call(_recordingPath);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎤 Recording stopped and saved (simulated)'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error stopping recording: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _startPlayback() async {
    try {
      setState(() {
        _isPlaying = true;
      });

      _waveController.repeat();

      // Simulate playback duration
      Future.delayed(Duration(seconds: _recordingDuration), () {
        if (mounted) {
          _stopPlayback();
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔊 Playing recording (simulated)'),
          duration: Duration(seconds: 1),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error playing recording: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _stopPlayback() async {
    setState(() {
      _isPlaying = false;
    });

    _waveController.stop();
    _waveController.reset();
  }

  void _clearRecording() {
    setState(() {
      _recordingPath = '';
      _recordingDuration = 0;
      _isPlaying = false;
    });

    _waveController.stop();
    _waveController.reset();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recording cleared'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _simulateRecording() {
    if (!_isRecording) return;

    setState(() {
      _recordingDuration++;
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (_isRecording) {
        _simulateRecording();
      }
    });
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}

// Voice Recording Bottom Sheet
Future<String?> showVoiceRecordingBottomSheet(BuildContext context) async {
  return await showModalBottomSheet<String>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => Container(
      margin: const EdgeInsets.all(16),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      child: VoiceRecordingWidget(
        onRecordingComplete: (path) {
          Navigator.pop(context, path);
        },
      ),
    ),
  );
}

// Simple Voice Note Display Widget
class VoiceNoteWidget extends StatelessWidget {
  final String recordingPath;
  final VoidCallback? onPlay;
  final VoidCallback? onDelete;

  const VoiceNoteWidget({
    super.key,
    required this.recordingPath,
    this.onPlay,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.primaryColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.mic,
            color: theme.primaryColor,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Voice Recording',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  recordingPath.split('/').last,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onPlay != null)
            IconButton(
              onPressed: onPlay,
              icon: const Icon(Icons.play_arrow),
              iconSize: 20,
              style: IconButton.styleFrom(
                backgroundColor: theme.primaryColor.withOpacity(0.1),
              ),
            ),
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete),
              iconSize: 20,
              style: IconButton.styleFrom(
                foregroundColor: Colors.red,
              ),
            ),
        ],
      ),
    ).animate().slideX(begin: 0.3, duration: 300.ms).fadeIn();
  }
}
