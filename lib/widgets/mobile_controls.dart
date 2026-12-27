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
  bool _leftPressed = false;
  bool _rightPressed = false;
  bool _upPressed = false;
  bool _downPressed = false;
  Offset _joyDelta = Offset.zero;

  void _syncDirectional() {
    double mx = 0;
    if (_leftPressed) mx -= 1;
    if (_rightPressed) mx += 1;
    double my = 0;
    if (_upPressed) my -= 1;
    if (_downPressed) my += 1;
    widget.engine.inputMoveX = mx;
    widget.engine.inputMoveY = my;
    widget.engine.inputCrouch = _downPressed;
  }

  @override
  Widget build(BuildContext context) {
    final settings = SaveService.instance.settings;
    final scale = settings.controlSize;
    final opacity = settings.controlOpacity;
    final isAr = widget.engine.isArabic;

    return IgnorePointer(
      ignoring: widget.engine.paused ||
          widget.engine.gameOver ||
          widget.engine.activePuzzle != null ||
          widget.engine.activeCinematic != null,
      child: Opacity(
        opacity: opacity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // LEFT SIDE: Movement (D-Pad or Virtual Joystick)
              settings.useVirtualJoystick
                  ? _buildJoystick(scale)
                  : _buildDPad(scale),

              // RIGHT SIDE: Jump, Attack, Special/Weapon, Interact
              _buildActionCluster(scale, isAr),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJoystick(double scale) {
    final baseSize = 128.0 * scale;
    final knobSize = 52.0 * scale;
    final maxR = (baseSize - knobSize) / 2;

    return GestureDetector(
      onPanStart: (d) => _updateJoy(d.localPosition, baseSize / 2, maxR),
      onPanUpdate: (d) => _updateJoy(d.localPosition, baseSize / 2, maxR),
      onPanEnd: (_) {
        setState(() => _joyDelta = Offset.zero);
        widget.engine.inputMoveX = 0;
        widget.engine.inputMoveY = 0;
        widget.engine.inputCrouch = false;
      },
      child: Container(
        width: baseSize,
        height: baseSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.black.withValues(alpha: 0.35),
          border: Border.all(color: const Color(0xFF00E5FF).withValues(alpha: 0.65), width: 2),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.translate(
              offset: _joyDelta,
              child: Container(
                width: knobSize,
                height: knobSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFF38BDF8), Color(0xFF0E7490)],
                  ),
                  border: Border.all(color: Colors.white70, width: 1.5),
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
    widget.engine.inputMoveX = (clamped.dx / maxR).clamp(-1.0, 1.0);
    widget.engine.inputMoveY = (clamped.dy / maxR).clamp(-1.0, 1.0);
    widget.engine.inputCrouch = widget.engine.inputMoveY > 0.6;
  }

  Widget _buildDPad(double scale) {
    final btn = 52.0 * scale;
    return SizedBox(
      width: btn * 3 + 12,
      height: btn * 2 + 18,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 0,
            child: _HoldButton(
              size: btn * 0.86,
              icon: Icons.keyboard_arrow_up,
              active: _upPressed,
              onChanged: (v) {
                setState(() => _upPressed = v);
                _syncDirectional();
              },
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: _HoldButton(
              size: btn,
              icon: Icons.keyboard_arrow_left,
              active: _leftPressed,
              onChanged: (v) {
                setState(() => _leftPressed = v);
                _syncDirectional();
              },
            ),
          ),
          Positioned(
            bottom: 0,
            child: _HoldButton(
              size: btn * 0.86,
              icon: Icons.keyboard_arrow_down,
              active: _downPressed,
              onChanged: (v) {
                setState(() => _downPressed = v);
                _syncDirectional();
              },
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: _HoldButton(
              size: btn,
              icon: Icons.keyboard_arrow_right,
              active: _rightPressed,
              onChanged: (v) {
                setState(() => _rightPressed = v);
                _syncDirectional();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCluster(double scale, bool isAr) {
    final btn = 56.0 * scale;
    final hasInteract = widget.engine.interactPromptAr != null;
    final hasEnergy = widget.engine.saveData.hasEnergyWeapon;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (hasInteract)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TapButton(
              size: btn * 0.92,
              icon: Icons.touch_app,
              label: isAr ? 'تفاعل' : 'USE',
              color: const Color(0xFF10B981),
              onTap: widget.engine.triggerInteract,
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _TapButton(
              size: btn * 0.88,
              icon: hasEnergy ? Icons.bolt : Icons.double_arrow,
              label: hasEnergy
                  ? (isAr ? 'طاقة' : 'PULSE')
                  : (isAr ? 'انزلاق' : 'SLIDE'),
              color: const Color(0xFFA855F7),
              onTap: widget.engine.triggerSpecial,
            ),
            const SizedBox(width: 12),
            _TapButton(
              size: btn,
              icon: Icons.flash_on,
              label: isAr ? 'هجوم' : 'HIT',
              color: const Color(0xFFFF3B5C),
              onTap: widget.engine.triggerMelee,
            ),
            const SizedBox(width: 12),
            _TapButton(
              size: btn * 1.08,
              icon: Icons.arrow_upward_rounded,
              label: isAr ? 'قفز' : 'JUMP',
              color: const Color(0xFF00E5FF),
              onTap: widget.engine.triggerJump,
            ),
          ],
        ),
      ],
    );
  }
}

class _HoldButton extends StatelessWidget {
  final double size;
  final IconData icon;
  final bool active;
  final ValueChanged<bool> onChanged;

  const _HoldButton({
    required this.size,
    required this.icon,
    required this.active,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onChanged(true),
      onPointerUp: (_) => onChanged(false),
      onPointerCancel: (_) => onChanged(false),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFF00E5FF).withValues(alpha: 0.45)
              : const Color(0xFF0F172A).withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: active ? const Color(0xFF00E5FF) : Colors.white30,
            width: 1.8,
          ),
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.58),
      ),
    );
  }
}

class _TapButton extends StatelessWidget {
  final double size;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _TapButton({
    required this.size,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => onTap(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.45),
              const Color(0xFF0B1120).withValues(alpha: 0.85),
            ],
          ),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: size * 0.4),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: (size * 0.17).clamp(8.5, 12.0),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
