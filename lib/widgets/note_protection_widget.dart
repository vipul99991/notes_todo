import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_theme.dart';
import 'glassmorphic_widgets.dart';

class NoteProtectionWidget extends StatefulWidget {
  final bool isProtected;
  final String? currentPin;
  final Function(bool isProtected, String? pin) onProtectionChanged;
  final VoidCallback? onUnlock;

  const NoteProtectionWidget({
    super.key,
    this.isProtected = false,
    this.currentPin,
    required this.onProtectionChanged,
    this.onUnlock,
  });

  @override
  State<NoteProtectionWidget> createState() => _NoteProtectionWidgetState();
}

class _NoteProtectionWidgetState extends State<NoteProtectionWidget> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  final FocusNode _confirmPinFocusNode = FocusNode();

  bool _isSettingPin = false;
  bool _isUnlocking = false;
  bool _obscurePin = true;
  bool _obscureConfirmPin = true;
  String _errorMessage = '';

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    _pinFocusNode.dispose();
    _confirmPinFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.isProtected && !_isSettingPin) {
      return _buildUnlockInterface(context, theme);
    }

    return _buildProtectionSettings(context, theme);
  }

  Widget _buildUnlockInterface(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lock Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  theme.primaryColor.withOpacity(0.3),
                  theme.primaryColor.withOpacity(0.1),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock,
              size: 40,
              color: theme.primaryColor,
            ),
          )
              .animate()
              .scale(delay: 200.ms, duration: 800.ms, curve: Curves.elasticOut),

          const SizedBox(height: 24),

          Text(
            'Protected Note',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          )
              .animate()
              .slideY(begin: 0.3, delay: 400.ms, duration: 600.ms)
              .fadeIn(),

          const SizedBox(height: 8),

          Text(
            'Enter your PIN to unlock this note',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.7),
            ),
          )
              .animate()
              .slideY(begin: 0.3, delay: 500.ms, duration: 600.ms)
              .fadeIn(),

          const SizedBox(height: 24),

          // PIN Input
          Container(
            width: 200,
            child: TextField(
              controller: _pinController,
              focusNode: _pinFocusNode,
              obscureText: _obscurePin,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: theme.textTheme.headlineSmall?.copyWith(
                letterSpacing: 8,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                hintText: '••••••',
                hintStyle: TextStyle(
                  color: theme.colorScheme.onSurface.withOpacity(0.3),
                  letterSpacing: 8,
                ),
                filled: true,
                fillColor: theme.primaryColor.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.primaryColor,
                    width: 2,
                  ),
                ),
                counterText: '',
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePin = !_obscurePin;
                    });
                  },
                  icon: Icon(
                    _obscurePin ? Icons.visibility : Icons.visibility_off,
                    color: theme.primaryColor,
                  ),
                ),
              ),
              onSubmitted: (value) => _unlockNote(),
            ),
          )
              .animate()
              .slideX(begin: 0.3, delay: 600.ms, duration: 600.ms)
              .fadeIn(),

          if (_errorMessage.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w500,
              ),
            ).animate().shake(delay: 100.ms, duration: 500.ms),
          ],

          const SizedBox(height: 24),

          // Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  setState(() {
                    _isSettingPin = true;
                    _errorMessage = '';
                  });
                },
                child: Text(
                  'Change PIN',
                  style: TextStyle(color: theme.primaryColor),
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: _unlockNote,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Unlock'),
              ),
            ],
          )
              .animate()
              .slideY(begin: 0.3, delay: 800.ms, duration: 600.ms)
              .fadeIn(),
        ],
      ),
    );
  }

  Widget _buildProtectionSettings(BuildContext context, ThemeData theme) {
    return GlassmorphicContainer(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Note Protection',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Switch(
                value: widget.isProtected,
                onChanged: (value) {
                  if (value) {
                    setState(() {
                      _isSettingPin = true;
                    });
                  } else {
                    widget.onProtectionChanged(false, null);
                  }
                },
                activeColor: theme.primaryColor,
              ),
            ],
          ).animate().slideY(begin: -0.2, duration: 400.ms).fadeIn(),
          if (widget.isProtected || _isSettingPin) ...[
            const SizedBox(height: 16),

            Text(
              _isSettingPin ? 'Set PIN for this note' : 'Change PIN',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
            ),

            const SizedBox(height: 12),

            // PIN Input
            TextField(
              controller: _pinController,
              focusNode: _pinFocusNode,
              obscureText: _obscurePin,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'Enter PIN (4-6 digits)',
                prefixIcon: Icon(Icons.lock, color: theme.primaryColor),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePin = !_obscurePin;
                    });
                  },
                  icon: Icon(
                    _obscurePin ? Icons.visibility : Icons.visibility_off,
                    color: theme.primaryColor,
                  ),
                ),
                filled: true,
                fillColor: theme.primaryColor.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.primaryColor,
                    width: 2,
                  ),
                ),
              ),
            )
                .animate()
                .slideX(begin: -0.3, delay: 200.ms, duration: 600.ms)
                .fadeIn(),

            const SizedBox(height: 16),

            // Confirm PIN Input
            TextField(
              controller: _confirmPinController,
              focusNode: _confirmPinFocusNode,
              obscureText: _obscureConfirmPin,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(
                labelText: 'Confirm PIN',
                prefixIcon: Icon(Icons.lock_outline, color: theme.primaryColor),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscureConfirmPin = !_obscureConfirmPin;
                    });
                  },
                  icon: Icon(
                    _obscureConfirmPin
                        ? Icons.visibility
                        : Icons.visibility_off,
                    color: theme.primaryColor,
                  ),
                ),
                filled: true,
                fillColor: theme.primaryColor.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: theme.primaryColor,
                    width: 2,
                  ),
                ),
              ),
            )
                .animate()
                .slideX(begin: 0.3, delay: 300.ms, duration: 600.ms)
                .fadeIn(),

            if (_errorMessage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w500,
                ),
              ).animate().shake(delay: 100.ms, duration: 500.ms),
            ],

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                if (_isSettingPin)
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _isSettingPin = false;
                          _pinController.clear();
                          _confirmPinController.clear();
                          _errorMessage = '';
                        });
                      },
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: theme.colorScheme.outline),
                      ),
                    ),
                  ),
                if (_isSettingPin) const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _savePin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(_isSettingPin ? 'Set PIN' : 'Update PIN'),
                  ),
                ),
              ],
            )
                .animate()
                .slideY(begin: 0.3, delay: 400.ms, duration: 600.ms)
                .fadeIn(),

            const SizedBox(height: 16),

            // Security Tips
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.primaryColor.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: theme.primaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your PIN is stored securely and cannot be recovered. Make sure to remember it!',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.8),
                      ),
                    ),
                  ),
                ],
              ),
            )
                .animate()
                .slideY(begin: 0.3, delay: 500.ms, duration: 600.ms)
                .fadeIn(),
          ],
        ],
      ),
    );
  }

  void _savePin() {
    final pin = _pinController.text.trim();
    final confirmPin = _confirmPinController.text.trim();

    setState(() {
      _errorMessage = '';
    });

    if (pin.length < 4) {
      setState(() {
        _errorMessage = 'PIN must be at least 4 digits';
      });
      return;
    }

    if (pin != confirmPin) {
      setState(() {
        _errorMessage = 'PINs do not match';
      });
      return;
    }

    // Save the PIN
    widget.onProtectionChanged(true, pin);

    setState(() {
      _isSettingPin = false;
      _pinController.clear();
      _confirmPinController.clear();
    });
  }

  void _unlockNote() {
    final pin = _pinController.text.trim();

    if (pin == widget.currentPin) {
      widget.onUnlock?.call();
      setState(() {
        _errorMessage = '';
        _pinController.clear();
      });
    } else {
      setState(() {
        _errorMessage = 'Incorrect PIN';
        _pinController.clear();
      });

      // Add haptic feedback for wrong PIN
      // HapticFeedback.heavyImpact();
    }
  }
}

// Helper function to show protection dialog
Future<Map<String, dynamic>?> showNoteProtectionDialog(
  BuildContext context, {
  bool isProtected = false,
  String? currentPin,
}) {
  bool newIsProtected = isProtected;
  String? newPin = currentPin;

  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        child: NoteProtectionWidget(
          isProtected: isProtected,
          currentPin: currentPin,
          onProtectionChanged: (protected, pin) {
            newIsProtected = protected;
            newPin = pin;
            Navigator.of(context).pop({
              'isProtected': protected,
              'pin': pin,
            });
          },
        ),
      ),
    ),
  );
}
