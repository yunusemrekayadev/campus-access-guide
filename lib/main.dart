import 'package:flutter/material.dart';

import 'campus_app.dart';
import 'core/bootstrap.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LaunchCampus());
}

class LaunchCampus extends StatefulWidget {
  const LaunchCampus({super.key});

  @override
  State<LaunchCampus> createState() => _LaunchCampusState();
}

class _LaunchCampusState extends State<LaunchCampus> {
  CampusStartup? _opened;
  late Future<CampusStartup> _startup;

  @override
  void initState() {
    super.initState();
    _startup = _open();
  }

  Future<CampusStartup> _open() async {
    final startup = await bootstrapCampus();
    if (mounted) {
      _opened = startup;
    } else {
      startup.store.close();
    }
    return startup;
  }

  @override
  void dispose() {
    _opened?.store.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _startup,
    builder: (context, snapshot) {
      if (snapshot.data case final startup?) {
        return CampusApp(services: startup.services);
      }
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: campusTheme(Brightness.light),
        darkTheme: campusTheme(Brightness.dark),
        home: Scaffold(
          body: Center(
            child: snapshot.connectionState == ConnectionState.waiting
                ? const CircularProgressIndicator()
                : Builder(
                    builder: (context) {
                      final s = AppLocalizations.of(context)!;
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(s.loadError, textAlign: TextAlign.center),
                            TextButton(
                              onPressed: () {
                                final retry = _open();
                                setState(() {
                                  _startup = retry;
                                });
                              },
                              child: Text(s.retry),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      );
    },
  );
}
