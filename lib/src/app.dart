import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/contacts_controller.dart';
import 'data/contacts_database.dart';
import 'repositories/contact_repository.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

class ContactsApp extends StatelessWidget {
  const ContactsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ContactRepository>(
          create: (_) => ContactRepository(database: ContactsDatabase.instance),
          dispose: (_, repository) => repository.dispose(),
        ),
        ChangeNotifierProvider<ContactsController>(
          create: (context) =>
              ContactsController(context.read<ContactRepository>())
                ..initialize(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'PeopleFlow',
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
