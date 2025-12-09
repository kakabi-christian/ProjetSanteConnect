import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';   // 🔥 Import OBLIGATOIRE
import 'package:sante_connect_app/screens/register_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 Nécessaire pour DateFormat('dd MMM yyyy', 'fr_FR')
  await initializeDateFormatting('fr_FR', null);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Enlever le bandeau
      title: 'SantéConnect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const RegisterScreen(), // Première page
    );
  }
}
