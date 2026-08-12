import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/providers/language_provider.dart';
import 'package:e_signature_app/utils/theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameController = TextEditingController();
  final _titleController = TextEditingController();
  final _deptController = TextEditingController();
  final _emailController = TextEditingController();
  bool _isInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInit) {
      final sigProvider = Provider.of<SignatureProvider>(
        context,
        listen: false,
      );
      _nameController.text = sigProvider.officerName;
      _titleController.text = sigProvider.officerTitle;
      _deptController.text = sigProvider.department;
      _emailController.text = sigProvider.email;
      _isInit = true;
    }
  }

  void _saveAccount() async {
    if (_nameController.text.trim().isEmpty ||
        _titleController.text.trim().isEmpty ||
        _deptController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Weka jina, cheo, na taasisi ili kuunda akaunti.'),
        ),
      );
      return;
    }
    final sigProvider = Provider.of<SignatureProvider>(context, listen: false);
    final langProvider = Provider.of<LanguageProvider>(context, listen: false);
    final savedMessage = langProvider.isSwahili
        ? 'Taarifa za akaunti zimehifadhiwa kwenye database!'
        : 'Account details saved successfully to database!';

    await sigProvider.updateOfficerDetails(
      name: _nameController.text.trim(),
      title: _titleController.text.trim(),
      department: _deptController.text.trim(),
      email: _emailController.text.trim(),
      isGuest: false,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(savedMessage)));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _deptController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sigProvider = Provider.of<SignatureProvider>(context);
    final langProvider = Provider.of<LanguageProvider>(context);
    final isSwahili = langProvider.isSwahili;

    return Scaffold(
      appBar: AppBar(
        title: Text(isSwahili ? 'Mipangilio Na Akaunti' : 'Settings & Account'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Language Switcher
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.language, color: AppTheme.accentTeal),
                        const SizedBox(width: 10),
                        Text(
                          isSwahili
                              ? 'Chagua Lugha Ya Programu'
                              : 'Select App Language',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SegmentedButton<AppLanguage>(
                      segments: const [
                        ButtonSegment(
                          value: AppLanguage.swahili,
                          label: Text('Kiswahili'),
                          icon: Icon(Icons.flag),
                        ),
                        ButtonSegment(
                          value: AppLanguage.english,
                          label: Text('English'),
                          icon: Icon(Icons.language),
                        ),
                      ],
                      selected: {langProvider.currentLanguage},
                      onSelectionChanged: (Set<AppLanguage> newSelection) {
                        langProvider.setLanguage(newSelection.first);
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Section 2: Profile Account Details
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.account_circle,
                          color: AppTheme.primaryNavy,
                          size: 28,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isSwahili
                                    ? 'Taarifa Za Akaunti Ya Afisa'
                                    : 'Officer Account Profile',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                sigProvider.isGuest
                                    ? (isSwahili
                                          ? 'Umeingia kama Mgeni'
                                          : 'Logged in as Guest')
                                    : (isSwahili
                                          ? 'Akaunti Iliyothibitishwa'
                                          : 'Verified Profile'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: sigProvider.isGuest
                                      ? Colors.orange.shade800
                                      : Colors.green.shade800,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: isSwahili
                            ? 'Jina kamili la afisa'
                            : 'Full officer name',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: isSwahili
                            ? 'Wadhifa / Cheo'
                            : 'Officer Title / Position',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.badge),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _deptController,
                      decoration: InputDecoration(
                        labelText: isSwahili
                            ? 'Idara / Taasisi'
                            : 'Department / Organization',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.business),
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: isSwahili
                            ? 'Barua Pepe (Email)'
                            : 'Email Address',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saveAccount,
                        icon: const Icon(Icons.save),
                        label: Text(
                          isSwahili
                              ? 'Hifadhi Akaunti Kwenye Database'
                              : 'Save Account to Database',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentTeal,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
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
}
