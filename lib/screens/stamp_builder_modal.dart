import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:e_signature_app/models/overlay_element.dart';
import 'package:e_signature_app/widgets/official_stamp_widget.dart';
import 'package:e_signature_app/utils/theme.dart';

class StampBuilderModal extends StatefulWidget {
  final Function(OverlayElement overlay) onStampCreated;

  const StampBuilderModal({
    super.key,
    required this.onStampCreated,
  });

  @override
  State<StampBuilderModal> createState() => _StampBuilderModalState();
}

class _StampBuilderModalState extends State<StampBuilderModal> {
  final TextEditingController _titleController =
      TextEditingController(text: 'HALMASHAURI YA WILAYA YA CHALINZE');
  final TextEditingController _subTitleController =
      TextEditingController(text: 'MKURUGENZI MTENDAJI WILAYA');
  late TextEditingController _dateController;

  Color _selectedColor = AppTheme.stampBlue;

  final List<Color> _stampColors = [
    AppTheme.stampBlue,
    AppTheme.stampRed,
    const Color(0xFF047857), // Green
    const Color(0xFF4C1D95), // Purple
  ];

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(DateTime.now()),
    );
  }

  Future<void> _submit() async {
    final stampBytes = await OfficialStampWidget.generateStampBytes(
      title: _titleController.text.trim(),
      titleSub: _subTitleController.text.trim(),
      dateText: _dateController.text.trim(),
      color: _selectedColor,
    );

    final overlay = OverlayElement(
      id: 'stamp_${DateTime.now().millisecondsSinceEpoch}',
      type: OverlayType.officialStamp,
      position: const Offset(120, 200),
      width: 150,
      height: 150,
      imageBytes: stampBytes,
      stampTitle: _titleController.text.trim(),
      stampSubtitle: _subTitleController.text.trim(),
      color: _selectedColor,
    );

    widget.onStampCreated(overlay);
    if (mounted) Navigator.pop(context);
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
                    color: AppTheme.accentGold.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.verified, color: AppTheme.accentGold),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Mhuri wa Rasmi (Official Seal/Stamp)',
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

            // Stamp Visual Preview
            Center(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.bgLight,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: OfficialStampWidget(
                  title: _titleController.text.isNotEmpty
                      ? _titleController.text
                      : 'HALMASHAURI YA WILAYA',
                  titleSub: _subTitleController.text.isNotEmpty
                      ? _subTitleController.text
                      : 'MKURUGENZI MTENDAJI',
                  dateText: _dateController.text,
                  color: _selectedColor,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Form Inputs
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Jina la Taasisi / Halmashauri (Top Arc Title)',
                prefixIcon: const Icon(Icons.business, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _subTitleController,
              decoration: InputDecoration(
                labelText: 'Wadhifa / Cheo (Center Title)',
                prefixIcon: const Icon(Icons.badge, size: 20),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _dateController,
                    decoration: InputDecoration(
                      labelText: 'Tarehe ya Mhuri (Stamp Date)',
                      prefixIcon: const Icon(Icons.calendar_month, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Rangi ya Mhuri:',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Row(
                      children: _stampColors.map((c) {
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

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Weka Mhuri Kwenye Dokumenti'),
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
