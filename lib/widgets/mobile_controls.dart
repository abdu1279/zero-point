import 'package:flutter/material.dart';
import '../engine/game_engine.dart';
import '../services/save_service.dart';

class MobileControls extends StatefulWidget {
  final GameEngine engine;

  const MobileControls({super.key, required this.engine});

  @override
  State<MobileControls> createState() => _MobileControlsState();
}

class _MobileControlsState extends State<MobileControls> {
  // Track active pointer IDs for rock-solid multi-touch
  final Set<int> _leftPointers = {};
  final Set<int> _rightPointers = {};
  final Set<int> _upPointers = {};
  final Set<int> _downPointers = {};
  Offset _joyDelta = Offset.zero;
  int? _joyPointer;

  void _syncDirectional() {
    double mx = 0;
    if (_leftPointers.isNotEmpty) mx -= 1;
    if (_rightPointers.isNotEmpty) mx += 1;
    double my = 0;
    if (_upPointers.isNotEmpty) my -= 1;
    if (_downPointers.isNotEmpty) my += 1;
    widget.engine.inputMoveX = mx;
    widget.engine.inputMoveY = my;
    widget.engine.inputCrouch = _downPointers.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final settings = SaveService.instance.settings;
    final scale = settings.controlSize.clamp(0.8, 1.35);
    final opacity = settings.controlOpacity.clamp(0.4, 1.0);
    final isAr = widget.engine.isArabic;

    // ALWAYS enforce LTR for physical game controls (Movement Left, Actions Right)
    // and SafeArea so Android gesture edges never swallow Jump/Move taps!
    return Directionality(
      textDirection: TextDirection.ltr,
      child: IgnorePointer(
        ignoring: widget.engine.paused ||
            widget.engine.gameOver ||
            widget.engine.victory ||
            widget.engine.activePuzzle != null ||
            widget.engine.activeCinematic != null,
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(22, 10, 22, 18),
          child: Opacity(
            opacity: opacity,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // PHYSICAL LEFT: Movement controls
                  settings.useVirtualJoystick
                      ? _buildJoystick(scale)
                      : _buildModernMovePad(scale, isAr),

                  // PHYSICAL RIGHT: Ergonomic Thumb-Arc Action Buttons
                  _buildActionCluster(scale, isAr),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildJoystick(double scale) {
    final baseSize = 136.0 * scale;
    final knobSize = 56.0 * scale;
    final maxR = (baseSize - knobSize) / 2;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (_joyPointer != null) return;
        _joyPointer = e.pointer;
        _updateJoy(e.localPosition, baseSize / 2, maxR);
      },
      onPointerMove: (e) {
        if (e.pointer != _joyPointer) return;
        _updateJoy(e.localPosition, baseSize / 2, maxR);
      },
      onPointerUp: (e) {
        if (e.pointer != _joyPointer) return;
        _resetJoy();
      },
      onPointerCancel: (e) {
        if (e.pointer != _joyPointer) return;
        _resetJoy();
      },
      child: Container(
        width: baseSize,
        height: baseSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF0A1324).withValues(alpha: 0.55),
          border: Border.all(
            color: const Color(0xFF00E5FF).withValues(alpha: 0.7),
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00E5FF).withValues(alpha: 0.18),
              blurRadius: 16,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: baseSize * 0.42,
              height: baseSize * 0.42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white12, width: 1),
              ),
            ),
            Transform.translate(
              offset: _joyDelta,
              child: Container(
                width: knobSize,
                height: knobSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFF38BDF8), Color(0xFF0369A1)],
                  ),
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E5FF).withValues(alpha: 0.5),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateJoy(Offset localPos, double center, double maxR) {
    final raw = localPos - Offset(center, center);
    final dist = raw.distance;
    final clamped = dist > maxR ? raw * (maxR / dist) : raw;
    setState(() => _joyDelta = clamped);
    final nx = (clamped.dx / maxR).clamp(-1.0, 1.0);
    final ny = (clamped.dy / maxR).clamp(-1.0, 1.0);
    widget.engine.inputMoveX = nx.abs() < 0.12 ? 0 : nx;
    widget.engine.inputMoveY = ny.abs() < 0.25 ? 0 : ny;
    widget.engine.inputCrouch = ny > 0.58;
  }

  void _resetJoy() {
    _joyPointer = null;
    setState(() => _joyDelta = Offset.zero);
    widget.engine.inputMoveX = 0;
    widget.engine.inputMoveY = 0;
    widget.engine.inputCrouch = false;
  }

  Widget _buildModernMovePad(double scale, bool isAr) {
    final lrW = 64.0 * scale;
    final lrH = 58.0 * scale;
    final udSize = 46.0 * scale;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Climb Up button (compact, centered above Left/Right)
        _HoldButton(
          width: udSize,
          height: udSize * 0.85,
          icon: Icons.keyboard_arrow_up_rounded,
          active: _upPointers.isNotEmpty,
          accent: const Color(0xFF38BDF8),
          onPointerChange: (id, down) {
            setState(() {
              if (down) {
                _upPointers.add(id);
              } else {
                _upPointers.remove(id);
              }
            });
            _syncDirectional();
          },
        ),
        const SizedBox(height: 8),
        // Wide ergonomic Left / Crouch / Right row
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HoldButton(
              width: lrW,
              height: lrH,
              icon: Icons.arrow_back_ios_new_rounded,
              active: _leftPointers.isNotEmpty,
              accent: const Color(0xFF00E5FF),
              onPointerChange: (id, down) {
                setState(() {
                  if (down) {
                    _leftPointers.add(id);
                  } else {
                    _leftPointers.remove(id);
                  }
                });
                _syncDirectional();
              },
            ),
            const SizedBox(width: 8),
            _HoldButton(
              width: udSize,
              height: lrH * 0.88,
              icon: Icons.keyboard_arrow_down_rounded,
              active: _downPointers.isNotEmpty,
              accent: const Color(0xFF94A3B8),
              onPointerChange: (id, down) {
                setState(() {
                  if (down) {
                    _downPointers.add(id);
                  } else {
                    _downPointers.remove(id);
                  }
                });
                _syncDirectional();
              },
            ),
            const SizedBox(width: 8),
            _HoldButton(
              width: lrW,
              height: lrH,
              icon: Icons.arrow_forward_ios_rounded,
              active: _rightPointers.isNotEmpty,
              accent: const Color(0xFF00E5FF),
              onPointerChange: (id, down) {
                setState(() {
                  if (down) {
                    _rightPointers.add(id);
                  } else {
                    _rightPointers.remove(id);
                  }
                });
                _syncDirectional();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCluster(double scale, bool isAr) {
    final jumpSize = 72.0 * scale;
    final attackSize = 60.0 * scale;
    final specialSize = 52.0 * scale;
    final hasInteract = widget.engine.interactPromptAr != null;
    final hasEnergy = widget.engine.saveData.hasEnergyWeapon;

    return SizedBox(
      width: 215.0 * scale,
      height: 152.0 * scale,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // INTERACT button (top-right, appears when near terminal/door)
          if (hasInteract)
            Positioned(
              right: 8 * scale,
              top: 0,
              child: _ActionButton(
                size: 54.0 * scale,
                icon: Icons.touch_app_rounded,
                label: isAr ? 'تفاعل' : 'USE',
                color: const Color(0xFF10B981),
                onPress: widget.engine.triggerInteract,
              ),
            ),

          // SPECIAL / PULSE / SLIDE button (upper-left of thumb arc)
          Positioned(
            left: 8 * scale,
            top: 22 * scale,
            child: _ActionButton(
              size: specialSize,
              icon: hasEnergy ? Icons.bolt_rounded : Icons.double_arrow_rounded,
              label: hasEnergy
                  ? (isAr ? 'طاقة' : 'PULSE')
                  : (isAr ? 'انزلاق' : 'SLIDE'),
              color: const Color(0xFFA855F7),
              onPress: widget.engine.triggerSpecial,
            ),
          ),

          // MELEE ATTACK button (bottom-left of thumb arc)
          Positioned(
            left: 56 * scale,
            bottom: 4 * scale,
            child: _ActionButton(
              size: attackSize,
              icon: Icons.flash_on_rounded,
              label: isAr ? 'هجوم' : 'HIT',
              color: const Color(0xFFFF3B5C),
              onPress: widget.engine.triggerMelee,
            ),
          ),

          // PRIMARY BIG JUMP button (bottom-right, primary thumb position!)
          Positioned(
            right: 0,
            bottom: 12 * scale,
            child: _ActionButton(
              size: jumpSize,
              icon: Icons.arrow_upward_rounded,
              label: isAr ? 'قفز' : 'JUMP',
              color: const Color(0xFF00E5FF),
              onPress: widget.engine.triggerJump,
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldButton extends StatelessWidget {
  final double width;
  final double height;
  final IconData icon;
  final bool active;
  final Color accent;
  final void Function(int pointerId, bool down) onPointerChange;

  const _HoldButton({
    required this.width,
    required this.height,
    required this.icon,
    required this.active,
    required this.accent,
    required this.onPointerChange,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) => onPointerChange(e.pointer, true),
      onPointerUp: (e) => onPointerChange(e.pointer, false),
      onPointerCancel: (e) => onPointerChange(e.pointer, false),
      child: AnimatedScale(
        scale: active ? 0.93 : 1.0,
        duration: const Duration(milliseconds: 65),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: active
                ? accent.withValues(alpha: 0.42)
                : const Color(0xFF0B1324).withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: active ? accent : Colors.white24,
              width: active ? 2.4 : 1.6,
            ),
            boxShadow: active
                ? [BoxShadow(color: accent.withValues(alpha: 0.45), blurRadius: 14)]
                : null,
          ),
          child: Icon(
            icon,
            color: active ? Colors.white : Colors.white70,
            size: (height * 0.52).clamp(20.0, 34.0),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final double size;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPress;

  const _ActionButton({
    required this.size,
    required this.icon,
    required this.label,
    required this.color,
    required this.onPress,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) {
        setState(() => _pressed = true);
        widget.onPress();
      },
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 60),
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withValues(alpha: _pressed ? 0.85 : 0.42),
                const Color(0xFF091120).withValues(alpha: 0.88),
              ],
            ),
            border: Border.all(
              color: _pressed ? Colors.white : widget.color,
              width: _pressed ? 2.6 : 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _pressed ? 0.65 : 0.30),
                blurRadius: _pressed ? 18 : 10,
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: Colors.white, size: widget.size * 0.38),
              Text(
                widget.label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: (widget.size * 0.165).clamp(9.0, 13.0),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
