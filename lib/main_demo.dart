import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ico_story_app/core/constants/app_keys.dart';
import 'package:ico_story_app/core/di/service_locator.dart';
import 'package:ico_story_app/core/router/app_router.dart';
import 'package:ico_story_app/core/router/app_routes.dart';
import 'package:ico_story_app/core/services/local_storage/pref_keys.dart';
import 'package:ico_story_app/core/services/local_storage/shared_pref.dart';
import 'package:ico_story_app/core/utils/app_bloc_observer.dart';
import 'package:ico_story_app/features/home/data/repositories/home_repository.dart';
import 'package:ico_story_app/features/home/presentation/controller/home_cubit/home_cubit.dart';
import 'package:ico_story_app/main.dart';

import 'package:ico_story_app/demo/demo_home_repository.dart';
import 'package:ico_story_app/demo/preview_bridge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();

  await SharedPref().instantiatePreferences();
  await SharedPref().setBoolean(PrefKeys.showOnboarding, booleanValue: false);

  sl.registerLazySingleton<HomeRepository>(DemoHomeRepository.new);
  sl.registerFactory<HomeCubit>(
    () => HomeCubit(repository: sl<HomeRepository>()),
  );

  final bridge = PreviewBridge.instance
    ..onGo = (route) {
      switch (route) {
        case AppRoutes.onboarding:
          AppRouter.router.go(AppRoutes.onboarding);
        case AppRoutes.home:
          AppRouter.router.go(AppRoutes.home);
        case AppRoutes.storiesList:
          AppRouter.router.go(
            AppRoutes.storiesList,
            extra: {AppKeys.categoryTitle: AppKeys.tarbawia},
          );
        case AppRoutes.storyReader:
          AppRouter.router.go(
            AppRoutes.storyReader,
            extra: {
              'story': DemoHomeRepository.sampleTarbawiaStory,
              'categoryId': AppKeys.tarbawia,
            },
          );
      }
    };

  AppRouter.router.routerDelegate.addListener(() {
    final location =
        AppRouter.router.routerDelegate.currentConfiguration.uri.path;
    if (location.isNotEmpty) {
      bridge.screen(location);
    }
  });

  bridge
    ..start()
    ..screen(AppRoutes.onboarding);

  runApp(const DemoShell(arabicKeyboard: true, child: MyApp()));
}
