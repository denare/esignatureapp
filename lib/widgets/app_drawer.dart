import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/screens/signature_collection_screen.dart';
import 'package:e_signature_app/screens/document_scanner_screen.dart';
import 'package:e_signature_app/screens/settings_screen.dart';
import 'package:e_signature_app/utils/theme.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void _showSubscriptionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.workspace_premium,
                      color: AppTheme.accentGold,
                      size: 28,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Jiunge Na Premium',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Pata uwezo wa kusaini dokumenti bila kikomo, kuweka mhuri rasmi wa taasisi, na kutuma maombi ya saini kwa wenzako.',
              style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
            ),
            const SizedBox(height: 16),
            _buildFeatureRow(
              Icons.all_inclusive,
              'Saini Dokumenti Bila Kikomo (Unlimited)',
            ),
            _buildFeatureRow(
              Icons.verified,
              'Weka Mhuri Rasmi Wa Serikali / Taasisi',
            ),
            _buildFeatureRow(
              Icons.share,
              'Sambaza Dokumenti Zilizosainiwa Moja Kwa Moja',
            ),
            _buildFeatureRow(
              Icons.cloud_sync,
              'Hifadhi Dokumenti Kwenye Cloud Backend',
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Umefanikiwa kujiunga na kifurushi cha Premium!',
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentGold,
                  foregroundColor: AppTheme.primaryNavy,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Anza Sasa - TZS 25,000 / Mwezi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildFeatureRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.accentTeal),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  void _showInviteSignModal(BuildContext context) {
    final emailController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.person_add_alt_1, color: AppTheme.accentTeal),
                      SizedBox(width: 8),
                      Text(
                        'Alika Wengine Kusaini (Invite)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Barua Pepe / Email Ya Afisa Mwenzako',
                  hintText: 'mfano: afisa@halmashauri.go.tz',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Mwaliko umetumwa kwa: ${emailController.text}',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.send),
                  label: const Text('Tuma Mwaliko Wa Saini'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentTeal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sigProvider = Provider.of<SignatureProvider>(context);

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryNavy),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: AppTheme.accentTeal,
              child: Icon(Icons.person, color: Colors.white, size: 36),
            ),
            accountName: Text(
              sigProvider.officerName,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  sigProvider.officerTitle,
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
                Text(
                  sigProvider.department,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.accentTealLight,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.folder,
                    color: AppTheme.primaryNavy,
                  ),
                  title: const Text('Dokumenti Zote (Documents)'),
                  onTap: () => Navigator.pop(context),
                ),
                ListTile(
                  leading: const Icon(
                    Icons.gesture,
                    color: AppTheme.accentTeal,
                  ),
                  title: const Text('Saini Zangu (My Signatures)'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SignatureCollectionScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.document_scanner,
                    color: Colors.indigo,
                  ),
                  title: const Text('Kagua Karatasi (Scan Document)'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DocumentScannerScreen(),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.copy_all, color: Colors.amber),
                  title: const Text('Vipimo (Templates)'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Vipimo vya dokumenti vilivyohifadhiwa.'),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.archive, color: Colors.brown),
                  title: const Text('Kumbukumbu (Archive)'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Dokumenti zilizohifadhiwa kumbukumbu.'),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.devices_other, color: Colors.teal),
                  title: const Text('Hali Ya Kiosk (Kiosk Mode)'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Hali ya Kiosk imewashwa kwa ajili ya wageni kusaini.',
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Jala (Trash Bin)'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Jala ni tupu kwa sasa.')),
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.person_add_alt_1,
                    color: Colors.blue,
                  ),
                  title: const Text('Alika Kusaini (Invite to Sign)'),
                  onTap: () {
                    Navigator.pop(context);
                    _showInviteSignModal(context);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.workspace_premium,
                    color: AppTheme.accentGold,
                  ),
                  title: const Text('Jiunge Na Premium (Subscribe)'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.accentGold,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'PRO',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showSubscriptionModal(context);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.settings, color: Colors.grey),
                  title: const Text('Mipangilio (Settings)'),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
