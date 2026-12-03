import 'package:flutter/material.dart';

import 'data.dart';
import 'login_page.dart';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'google_login.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<void> opening;
  @override
  void initState() {
    super.initState();
    opening = start();
  }

  Future<void> start() async {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }
    await initializeDatabase();
    try {
      await initializeGoogle();
      googleStartupError = '';
    } catch (error) {
      googleStartupError = googleLoginError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: opening,
      builder: (context, status) {
        if (status.connectionState != ConnectionState.done) {
          return MaterialApp(
            home: Scaffold(
              body: Center(child: CircularProgressIndicator(color: roseMain)),
            ),
          );
        }
        if (status.hasError) {
          return MaterialApp(
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Data belum dapat dibuka. Data lama tidak dihapus.'),
                      SizedBox(height: 12),
                      Text('${status.error}', textAlign: TextAlign.center),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            opening = start();
                          });
                        },
                        child: Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        return ValueListenableBuilder<int>(
          valueListenable: revision,
          builder: (context, value, child) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: appName,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              colorSchemeSeed: roseMain,
              scaffoldBackgroundColor: Colors.white,
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorSchemeSeed: roseMain,
              scaffoldBackgroundColor: Color(0xFF19141A),
            ),
            themeMode: app.darkMode ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) => AppScope(
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(
                    MediaQuery.textScalerOf(context).scale(1) * app.fontScale,
                  ),
                ),
                child: child!,
              ),
            ),
            home: LoginPage(),
          ),
        );
      },
    );
  }
}
