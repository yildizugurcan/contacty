import 'package:contacty/core/init/screen_util_initialize.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'contacts/data/model/contact_model.dart';
import 'contacts/presentation/view/contacts_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: "assets/env/.env");
  await Hive.initFlutter();
  Hive.registerAdapter(ContactModelAdapter());

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInitialize().init(
      builder: (context, child) {
        return MaterialApp(
          title: 'Contacts',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
            useMaterial3: true,
            fontFamily: 'Mulish',
          ),
          home: const ContactsPage(),
        );
      },
    );
  }
}
