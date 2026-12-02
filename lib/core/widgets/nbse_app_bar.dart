import 'package:flutter/material.dart';

/// Exact NBSE Top Bar widget matching the official NBSE Connect application.
/// Uses a flat navy background (#2F405A), the unsevered white emblem with
/// the complete 'labour and honour' motto ribbon, and the official colored seal on the right.
class NbseAppBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBackButton;
  final Widget? trailing;

  const NbseAppBar({
    super.key,
    this.showBackButton = false,
    this.trailing,
  });

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2F405A),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (showBackButton)
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  Image.asset(
                    'assets/images/assets_gon_logo_white.png',
                    height: 44,
                    width: 44,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'NBSE',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                          color: Colors.white,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        'CONNECT',
                        style: TextStyle(
                          fontFamily: 'Lato',
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 1.4,
                          color: Colors.white,
                          height: 1.05,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing ??
                  Image.asset(
                    'assets/images/assets_gon_logo.png',
                    height: 46,
                    width: 46,
                    fit: BoxFit.contain,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
