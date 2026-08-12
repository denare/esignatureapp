import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:e_signature_app/providers/document_provider.dart';
import 'package:e_signature_app/providers/signature_provider.dart';
import 'package:e_signature_app/providers/language_provider.dart';
import 'package:e_signature_app/screens/splash_screen.dart';
import 'package:e_signature_app/utils/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OfficerSignApp());
}

class OfficerSignApp extends StatelessWidget {
  const OfficerSignApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DocumentProvider()),
        ChangeNotifierProvider(create: (_) => SignatureProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: MaterialApp(
        title: 'E-Saini Ya Afisa (Officer E-Signature)',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
