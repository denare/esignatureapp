import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:e_signature_app/models/overlay_element.dart';
import 'package:e_signature_app/utils/theme.dart';

class MinutePresetModal extends StatefulWidget {
  final Function(OverlayElement overlay) onMinuteSelected;

  const MinutePresetModal({
    super.key,
    required this.onMinuteSelected,
  });

  @override
  State<MinutePresetModal> createState() => _MinutePresetModalState();
}

class _MinutePresetModalState extends State<MinutePresetModal> {
  final TextEditingController _customController = TextEditingController();
  
  final List<String> _presets = [
    'Imepitia, Nawatakia utekelezaji mwema', // Reference image text!
    'Imeridhiwa, Utekelezaji Uanze Mara Moja',
    'Shughulikia Kikamilifu na kutoa Ripoti',
    'Kazi Imetekelezwa Kwa Ufanisi',
    'Kipengele Kimewasilishwa Kwa Hatua Zaidi',
  ];

  String _selectedFontFamily = 'Caveat';
  Color _selectedColor = const Color(0xFF1D4ED8); // Royal Blue ink
  final double _fontSize = 20.0;

  final List<Color> _colors = [
    const Color(0xFF1D4ED8), // Blue Ink
    const Color(0xFF0F172A), // Black Ink
    const Color(0xFFDC2626), // Red Ink
    const Color(0xFF047857), // Green Ink
  ];

  @override
  void initState() {
    super.initState();
    _customController.text = _presets.first;
  }

  TextStyle _getHandwrittenStyle(String fontFamily, Color color, double fontSize) {
    switch (fontFamily) {
      case 'Kalam':
        return GoogleFonts.kalam(color: color, fontSize: fontSize, fontWeight: FontWeight.bold);
      case 'Dancing Script':
        return GoogleFonts.dancingScript(color: color, fontSize: fontSize, fontWeight: FontWeight.bold);
      case 'Pacifico':
        return GoogleFonts.pacifico(color: color, fontSize: fontSize);
      case 'Caveat':
      default:
        return GoogleFonts.caveat(color: color, fontSize: fontSize, fontWeight: FontWeight.bold);
    }
  }

  void _submit() {
    if (_customController.text.trim().isEmpty) return;

    final overlay = OverlayElement(
      id: 'minute_${DateTime.now().millisecondsSinceEpoch}',
      type: OverlayType.minuteText,
      position: const Offset(100, 100),
      width: 280,
      height: 90,
      text: _customController.text.trim(),
      fontFamily: _selectedFontFamily,
      color: _selectedColor,
      fontSize: _fontSize,
    );

    widget.onMinuteSelected(overlay);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.edit_note, color: AppTheme.accentTeal),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Maelekezo Ya Afisa (Officer Minute)',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Presets Quick Chips
            const Text(
              'Chagua Maelekezo ya Haraka (Preset Remarks):',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presets.map((preset) {
                final isSelected = _customController.text == preset;
                return ChoiceChip(
                  label: Text(preset, style: const TextStyle(fontSize: 12)),
                  selected: isSelected,
                  selectedColor: AppTheme.accentTeal.withValues(alpha: 0.15),
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.accentTeal : AppTheme.textDark,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _customController.text = preset;
                      });
                    }
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Custom Text Input
            TextField(
              controller: _customController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: 'Maelezo ya Mkononi (Handwritten Note)',
                hintText: 'Andika maelekezo au maoni yako...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: AppTheme.bgLight,
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 16),

            // Font & Ink Customization
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Mtindo wa Mwandiko (Font):', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedFontFamily,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Caveat', child: Text('Caveat (Official)')),
                          DropdownMenuItem(value: 'Kalam', child: Text('Kalam (Bold Casual)')),
                          DropdownMenuItem(value: 'Dancing Script', child: Text('Dancing Script (Elegant)')),
                          DropdownMenuItem(value: 'Pacifico', child: Text('Pacifico (Cursive)')),
                        ],
                        onChanged: (val) => setState(() => _selectedFontFamily = val!),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rangi ya Wino:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: _colors.map((c) {
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColor = c),
                          child: Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: _selectedColor == c
                                  ? Border.all(color: AppTheme.accentTeal, width: 2)
                                  : null,
                            ),
                            child: CircleAvatar(radius: 12, backgroundColor: c),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Handwritten Text Live Preview Box
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB), // Pale yellowish paper tint
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Onyesho la Mwandiko (Handwritten Preview):',
                    style: TextStyle(fontSize: 11, color: Colors.amber, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _customController.text.isNotEmpty
                        ? _customController.text
                        : 'Maelezo yataonekana hapa...',
                    style: _getHandwrittenStyle(_selectedFontFamily, _selectedColor, _fontSize),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_task),
                label: const Text('Weka Kwenye Document (Add Minute)'),
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppTheme.accentTeal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
