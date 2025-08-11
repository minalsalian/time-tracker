import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/time_entry.dart';
import 'providers/time_entry_provider.dart';
import 'theme.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(TimeEntryAdapter());
  await Hive.openBox<TimeEntry>('time_entries');

  runApp(
    ChangeNotifierProvider(
      create: (_) => TimeEntryProvider(),
      child: MaterialApp(
        title: 'Time Tracker',
        theme: appTheme,
        home: HomeScreen(),
      ),
    ),
  );
}
