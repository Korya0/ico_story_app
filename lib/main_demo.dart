import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:ico_story_app/core/constants/app_constant.dart';
import 'package:ico_story_app/core/constants/app_keys.dart';
import 'package:ico_story_app/core/di/service_locator.dart';
import 'package:ico_story_app/core/router/app_router.dart';
import 'package:ico_story_app/core/router/app_routes.dart';
import 'package:ico_story_app/core/services/local_storage/shared_pref.dart';
import 'package:ico_story_app/core/style/app_theme.dart';
import 'package:ico_story_app/core/utils/app_bloc_observer.dart';
import 'package:ico_story_app/core/utils/app_logger.dart';
import 'package:ico_story_app/demo/demo_home_repository.dart';
import 'package:ico_story_app/demo/preview_bridge.dart';
import 'package:ico_story_app/features/home/data/models/story_model.dart';
import 'package:ico_story_app/features/home/data/repositories/home_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final bridge = PreviewBridge.instance;

  Bloc.observer = AppBlocObserver();
  AppLogger.info('Demo preview starting...');

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await SharedPref().instantiatePreferences();
  await setupServiceLocator();

  // Demo-only override: limit content to a small sample (no prod behavior change).
  if (sl.isRegistered<HomeRepository>()) {
    sl.unregister<HomeRepository>();
  }
  sl.registerLazySingleton<HomeRepository>(DemoHomeRepository.new);

  const sampleStory = StoryModel(
    id: '1',
    title: 'قصة تجريبية (Sample)',
    pdfPath: 'assets/pdf/tarbawia/1-Aby_wal_internet.pdf',
    audioPath: 'audio/tarbawia/1-Aby_wal_internet.mp3',
    coverImage: 'assets/images/covers/tarbawia/1-Aby_wal_internet.webp',
  );

  bridge
    ..onGo = (route) {
      switch (route) {
        case AppRoutes.storiesList:
          AppRouter.router.go(
            AppRoutes.storiesList,
            extra: {AppKeys.categoryTitle: AppKeys.tarbawia},
          );
          return;
        case AppRoutes.storyReader:
          AppRouter.router.go(
            AppRoutes.storyReader,
            extra: {'story': sampleStory, 'categoryId': AppKeys.tarbawia},
          );
          return;
        default:
          AppRouter.router.go(route);
      }
    }
    ..start();

  runApp(const DemoShell(arabicKeyboard: true, child: DemoApp()));
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.appTheme,
        routerConfig: AppRouter.router,
        locale: const Locale(AppConstant.ar, AppConstant.arCode),
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child!,
          );
        },
      ),
    );
  }
}
