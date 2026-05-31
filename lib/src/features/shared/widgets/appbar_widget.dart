import 'package:flutter/material.dart';
import 'package:quran_music/src/app/app_assets.dart';

///
class AppBaWidget extends StatelessWidget implements PreferredSizeWidget {
  const AppBaWidget({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Image.asset(Assets.imagesLogoApp, height: 32),
      elevation: 0,
    );
  }
}
