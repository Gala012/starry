import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:starry_brush/pages/starry_color_picker/starry_color_picker_init.dart';
import 'package:starry_brush/pages/starry_computed/starry_computed_binding.dart';
import 'package:starry_brush/pages/starry_computed/starry_computed_view.dart';
import 'utils/settings_manager.dart';
import 'package:starry_brush/pages/starry_home/starry_home_view.dart';
import 'package:starry_brush/pages/starry_home/starry_home_binding.dart';
import 'package:starry_brush/pages/starry_resize_single/starry_resize_single_view.dart';
import 'package:starry_brush/pages/starry_resize_single/starry_resize_single_binding.dart';
import 'package:starry_brush/pages/starry_resize_batch/starry_resize_batch_view.dart';
import 'package:starry_brush/pages/starry_resize_batch/starry_resize_batch_binding.dart';
import 'package:starry_brush/pages/starry_resize_by_size/starry_resize_by_size_view.dart';
import 'package:starry_brush/pages/starry_resize_by_size/starry_resize_by_size_binding.dart';
import 'package:starry_brush/pages/starry_crop/starry_crop_view.dart';
import 'package:starry_brush/pages/starry_crop/starry_crop_binding.dart';
import 'package:starry_brush/pages/starry_crop_batch/starry_crop_batch_view.dart';
import 'package:starry_brush/pages/starry_crop_batch/starry_crop_batch_binding.dart';
import 'package:starry_brush/pages/starry_color_picker/starry_color_picker_view.dart';
import 'package:starry_brush/pages/starry_color_picker/starry_color_picker_binding.dart';
import 'package:starry_brush/pages/starry_color_palette/starry_color_palette_view.dart';
import 'package:starry_brush/pages/starry_color_palette/starry_color_palette_binding.dart';
import 'package:starry_brush/pages/starry_remove_exif/starry_remove_exif_view.dart';
import 'package:starry_brush/pages/starry_remove_exif/starry_remove_exif_binding.dart';
import 'package:starry_brush/pages/starry_preview_image/starry_preview_image_view.dart';
import 'package:starry_brush/pages/starry_preview_image/starry_preview_image_binding.dart';
import 'package:starry_brush/pages/starry_settings/starry_settings_view.dart';
import 'package:starry_brush/pages/starry_settings/starry_settings_binding.dart';
import 'package:starry_brush/pages/starry_history/starry_history_view.dart';
import 'package:starry_brush/pages/starry_history/starry_history_binding.dart';
import 'db_starry_brush/data.dart';
Color primaryColor = const Color(0xFF2A2F5F);
Color accentGold = const Color(0xFFFBEF5A);
Color accentPurple = const Color(0xFFA78BFA);
Color bgColor = const Color(0xFFF8F7FF);
Color bgDark = const Color(0xFF0F172A);
Color successColor = const Color(0xFFA7F3D0);
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsManager().init();
  await StarryBrushDatabase().database;
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          getPages: Starry,
          initialRoute: '/',
          theme: ThemeData(
            useMaterial3: true,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: bgColor,
            colorScheme: ColorScheme.light(
              primary: primaryColor,
              surface: Color(0xFFFFFFFF),
            ),
            appBarTheme: const AppBarTheme(
              elevation: 0,
              scrolledUnderElevation: 0,
              centerTitle: true,
              titleTextStyle: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                color: Colors.white,
              ),
              backgroundColor: Color(0xFF2A2F5F),
              iconTheme: IconThemeData(size: 22, color: Colors.white),
            ),
            bottomNavigationBarTheme: BottomNavigationBarThemeData(
              selectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedItemColor: Color(0xFFC9743B),
              unselectedItemColor: Color(0xFF292929),
              elevation: 0,
              backgroundColor: Color(0xFFFFFFFF),
            ),
            inputDecorationTheme: const InputDecorationTheme(
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(10)),
              ),
            ),
            dividerTheme: DividerThemeData(
              thickness: 1,
              color: Colors.grey[200],
            ),
          ),
        );
      },
    );
  }
}
List<GetPage<dynamic>> Starry = [
  GetPage(
    name: '/',
    page: () => const StarryComputedView(),
    binding: StarryComputedBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_home',
    page: () => const StarryHomeView(),
    binding: StarryHomeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_resize_single',
    page: () => const StarryResizeSingleView(),
    binding: StarryResizeSingleBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_resize_batch',
    page: () => const StarryResizeBatchView(),
    binding: StarryResizeBatchBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_resize_by_size',
    page: () => const StarryResizeBySizeView(),
    binding: StarryResizeBySizeBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_crop',
    page: () => const StarryCropView(),
    binding: StarryCropBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_crop_batch',
    page: () => const StarryCropBatchView(),
    binding: StarryCropBatchBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_color_picker',
    page: () => const StarryColorPickerView(),
    binding: StarryColorPickerBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_color_picker_init',
    page: () => const StarryColorPickerInit(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_color_palette',
    page: () => const StarryColorPaletteView(),
    binding: StarryColorPaletteBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_remove_exif',
    page: () => const StarryRemoveExifView(),
    binding: StarryRemoveExifBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_preview_image',
    page: () => const StarryPreviewImageView(),
    binding: StarryPreviewImageBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_settings',
    page: () => const StarrySettingsView(),
    binding: StarrySettingsBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
  GetPage(
    name: '/starry_history',
    page: () => const StarryHistoryView(),
    binding: StarryHistoryBinding(),
    transition: Transition.cupertino,
    popGesture: true,
    preventDuplicates: false,
  ),
];