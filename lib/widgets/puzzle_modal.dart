import 'package:flutter/material.dart';
import '../models/sector_data.dart';
import '../services/audio_service.dart';

class PuzzleModal extends StatefulWidget {
  final TerminalDef terminal;
  final bool isArabic;
  final VoidCallback onSolved;
  final VoidCallback onClose;

  const PuzzleModal({
    super.key,
    required this.terminal,
    required this.isArabic,
    required this.onSolved,
    required this.onClose,
  });

  @override
  State<PuzzleModal> createState() => _PuzzleModalState();
}

class _PuzzleModalState extends State<PuzzleModal> {
  // Puzzle 1: Electrical Circuit (4 nodes to align to target state)
  late List<int> _circuitRotations;
  late List<int> _circuitTargets;

  // Puzzle 2: Energy Redirection (3 sliders summing / matching target frequencies)
  late List<int> _energyLevels;
  late List<int> _energyTargets;

  // Puzzle 3: Security Terminal (pattern code buttons)
  late List<int> _codeSequence;
  final List<int> _enteredCode = [];
  bool _wrongFlash = false;

  @override
  void initState() {
    super.initState();
    final diff = widget.terminal.difficulty;
    _circuitTargets = diff == 1 ? [1, 2, 1, 3] : [2, 3, 1, 2, 3, 1];
    _circuitRotations = List.generate(_circuitTargets.length, (i) => (i + 2) % 4);
    for (int i = 0; i < _circuitRotations.length; i++) {
      if (_circuitRotations[i] == _circuitTargets[i]) {
        _circuitRotations[i] = (_circuitRotations[i] + 1) % 4;
      }
    }

    _energyTargets = diff <= 2 ? [3, 5, 2] : [4, 2, 5, 3];
    _energyLevels = List.filled(_energyTargets.length, 1);

    _codeSequence = diff <= 2 ? [2, 5, 1, 4] : [3, 1, 6, 2, 5];
  }

  String tr(String ar, String en) => widget.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.78),
      alignment: Alignment.center,
      child: Directionality(
        textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: 480,
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 360),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF0C1524),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00E5FF).withValues(alpha: 0.25),
                blurRadius: 24,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Icon(Icons.memory, color: Color(0xFF00E5FF)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.isArabic
                          ? widget.terminal.labelAr
                          : widget.terminal.labelEn,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: widget.onClose,
                  ),
                ],
              ),
              const Divider(color: Colors.white12),
              const SizedBox(height: 8),
              Expanded(child: _buildPuzzleBody()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPuzzleBody() {
    switch (widget.terminal.puzzleKind) {
      case PuzzleKind.electricalCircuit:
        return _buildCircuitPuzzle();
      case PuzzleKind.energyRedirection:
        return _buildEnergyPuzzle();
      case PuzzleKind.securityTerminal:
        return _buildSecurityPuzzle();
    }
  }

  Widget _buildCircuitPuzzle() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          tr('اضغط على كل عقدة لتدويرها حتى تضيء جميع القنوات باللون الأخضر',
              'Tap each conduit node to align the circuit until all nodes lock green'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: List.generate(_circuitRotations.length, (i) {
            final aligned = _circuitRotations[i] == _circuitTargets[i];
            return GestureDetector(
              onTap: () {
                AudioService.instance.playSfx('sfx_ui.wav');
                setState(() {
                  _circuitRotations[i] = (_circuitRotations[i] + 1) % 4;
                });
                if (List.generate(_circuitRotations.length,
                        (idx) => _circuitRotations[idx] == _circuitTargets[idx])
                    .every((v) => v)) {
                  Future.delayed(const Duration(milliseconds: 220), widget.onSolved);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: aligned
                      ? const Color(0xFF064E3B)
                      : const Color(0xFF17253B),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: aligned
                        ? const Color(0xFF34D399)
                        : const Color(0xFF38BDF8),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Transform.rotate(
                    angle: _circuitRotations[i] * 1.5708,
                    child: Icon(
                      Icons.electrical_services,
                      size: 32,
                      color: aligned
                          ? const Color(0xFF34D399)
                          : const Color(0xFF38BDF8),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildEnergyPuzzle() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          tr('اضبط كل قناة طاقة لتطابق التردد المطلوب',
              'Tune each power channel to match the target frequency'),
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_energyLevels.length, (i) {
            final matched = _energyLevels[i] == _energyTargets[i];
            return Column(
              children: [
                Text(
                  '${tr("الهدف", "TGT")}: ${_energyTargets[i]}',
                  style: TextStyle(
                    color: matched ? const Color(0xFF34D399) : Colors.amberAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Color(0xFF00E5FF)),
                  onPressed: () {
                    AudioService.instance.playSfx('sfx_ui.wav');
                    setState(() {
                      _energyLevels[i] = (_energyLevels[i] % 5) + 1;
                    });
                    if (List.generate(_energyLevels.length,
                            (idx) => _energyLevels[idx] == _energyTargets[idx])
                        .every((v) => v)) {
                      Future.delayed(
                          const Duration(milliseconds: 220), widget.onSolved);
                    }
                  },
                ),
                Container(
                  width: 48,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: matched
                        ? const Color(0xFF064E3B)
                        : const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: matched
                          ? const Color(0xFF34D399)
                          : Colors.white24,
                    ),
                  ),
                  child: Text(
                    '${_energyLevels[i]}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSecurityPuzzle() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '${tr("أدخل رمز التجاوز الأمني", "Enter Security Override Sequence")}: ${_codeSequence.join(" - ")}',
          style: TextStyle(
            color: _wrongFlash ? Colors.redAccent : const Color(0xFF38BDF8),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${tr("المدخل", "Input")}: ${_enteredCode.isEmpty ? "---" : _enteredCode.join(" - ")}',
          style: const TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: List.generate(6, (idx) {
            final numVal = idx + 1;
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF17253B),
                foregroundColor: Colors.white,
                minimumSize: const Size(62, 50),
                side: const BorderSide(color: Color(0xFF00E5FF)),
              ),
              onPressed: () {
                AudioService.instance.playSfx('sfx_ui.wav');
                setState(() {
                  _wrongFlash = false;
                  _enteredCode.add(numVal);
                  final step = _enteredCode.length - 1;
                  if (_enteredCode[step] != _codeSequence[step]) {
                    _wrongFlash = true;
                    _enteredCode.clear();
                    AudioService.instance.playSfx('sfx_hurt.wav', volumeScale: 0.4);
                  } else if (_enteredCode.length == _codeSequence.length) {
                    Future.delayed(
                        const Duration(milliseconds: 200), widget.onSolved);
                  }
                });
              },
              child: Text('$numVal',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            );
          }),
        ),
      ],
    );
  }
}
