import 'package:flutter/material.dart';
import 'package:quran_music/src/app/app_assets.dart';

/// Shared app bar widget used across multiple screens.
///
/// Displays the application logo centered via an [Image.asset] and suppresses
/// the default elevation. Implements [PreferredSizeWidget] so it can be used
/// directly as an [AppBar].
class AppBaWidget extends StatelessWidget implements PreferredSizeWidget {
  const AppBaWidget({super.key});

  /// Standard toolbar height.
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
