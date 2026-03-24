import 'package:flutter_bloc/flutter_bloc.dart';

// repositories
import 'package:cake_it_app/src/data/repositories/cake_repository.dart';
// bloc
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_bloc.dart';
import 'package:cake_it_app/src/features/cake_list/bloc/cake_list_event.dart';

import 'package:cake_it_app/src/features/cake_detail/view/cake_details_view.dart';
import 'package:cake_it_app/src/features/cake_list/view/cake_list_view.dart';
import 'package:flutter/material.dart';
import 'localization/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'settings/settings_controller.dart';
import 'settings/settings_view.dart';

/// The Widget that configures your application.
class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    required this.settingsController,
    required this.cakeRepository,
  });

  final SettingsController settingsController;
  final CakeRepository cakeRepository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
        create: (_) =>
            CakeListBloc(repository: cakeRepository)..add(const LoadCakeList()),
        child: ListenableBuilder(
            listenable: settingsController,
            builder: (BuildContext context, Widget? child) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                restorationScopeId: 'app',
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [Locale("en", "")],
                onGenerateTitle: (BuildContext context) =>
                    AppLocalizations.of(context)!.appTitle,
                theme: ThemeData(),
                darkTheme: ThemeData.dark(),
                themeMode: settingsController.themeMode,
                onGenerateRoute: (RouteSettings routeSettings) {
                  return MaterialPageRoute<void>(
                      settings: routeSettings,
                      builder: (BuildContext context) {
                        switch (routeSettings.name) {
                          case SettingsView.routeName:
                            return SettingsView(controller: settingsController);
                          case CakeDetailView.routeName:
                          return const CakeDetailView();
                          case CakeListView.routeName:
                          default:
                            return const CakeListView();
                        }
                      });
                },
              );
            }));
  }
}
