import 'package:flutter/material.dart';

/// Top branding header used on Login and Create Account screens.
/// Broad, full-width navy section spanning 100% edge-to-edge with 0 outer horizontal padding.
class NbseTopHeader extends StatelessWidget {
  final bool showBackButton;

  const NbseTopHeader({super.key, this.showBackButton = false});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      color: const Color(0xFF2F405A),
      width: double.infinity,
      padding: EdgeInsets.only(
        top: topPadding > 0 ? topPadding + 36 : 52,
        bottom: 40,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showBackButton)
            Positioned(
              left: 6,
              top: 0,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/assets_gon_logo_white.png',
                height: 80,
                width: 80,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 16),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'NBSE',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.8,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    'CONNECT',
                    style: TextStyle(
                      fontFamily: 'Lato',
                      fontSize: 32,
                      fontWeight: FontWeight.w400,
                      letterSpacing: 2.2,
                      color: Colors.white,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
