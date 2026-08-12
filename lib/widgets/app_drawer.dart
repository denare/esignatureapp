import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_signature_app/providers/language_provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/screens/document_list_screen.dart';
import 'package:e_signature_app/screens/document_scanner_screen.dart';
import 'package:e_signature_app/screens/settings_screen.dart';
import 'package:e_signature_app/screens/signature_collection_screen.dart';
import 'package:e_signature_app/utils/theme.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<SignatureProvider>();
    final language = context.watch<LanguageProvider>();
    final sw = language.isSwahili;
    Widget item(
      IconData icon,
      String swahili,
      String english,
      VoidCallback onTap,
    ) => ListTile(
      leading: Icon(icon, color: AppTheme.accentTeal),
      title: Text(sw ? swahili : english),
      onTap: onTap,
    );
    void open(Widget page) {
      Navigator.pop(context);
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    }

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primaryNavy),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: AppTheme.accentTeal,
              child: Icon(Icons.person, color: Colors.white, size: 36),
            ),
            accountName: Text(profile.officerName),
            accountEmail: Text(
              profile.isGuest
                  ? (sw ? 'Akaunti ya mgeni' : 'Guest account')
                  : profile.email,
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                item(
                  Icons.folder_outlined,
                  'Dokumenti zote',
                  'All documents',
                  () => open(const DocumentListScreen()),
                ),
                item(
                  Icons.gesture,
                  'Saini zangu',
                  'My signatures',
                  () => open(const SignatureCollectionScreen()),
                ),
                item(
                  Icons.document_scanner_outlined,
                  'Kagua hati',
                  'Scan document',
                  () => open(const DocumentScannerScreen()),
                ),
                const Divider(),
                item(
                  Icons.settings_outlined,
                  'Mipangilio',
                  'Settings',
                  () => open(const SettingsScreen()),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              sw
                  ? 'Programu huria na ya bure'
                  : 'Free and open-source software',
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
