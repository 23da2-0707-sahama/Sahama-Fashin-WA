import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui';
import 'dart:math' as math;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Auto-navigate to home after 0.5 seconds instead of 2 seconds
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      backgroundColor: const Color(0xFFFBF9F5), // bg-surface
      body: Stack(
        children: [
          // Background Blobs (absolute inset-0 z-0)
          Positioned(
            top: -size.height * 0.10, // top-[-10%]
            right: -size.width * 0.05, // right-[-5%]
            width: size.width * 0.60, // w-[60%]
            height: size.height * 0.60, // h-[60%]
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle, // rounded-full
                color: const Color(0xFFF9DCDC).withValues(alpha: 0.4), // bg-secondary-container/40
                boxShadow: const [
                  BoxShadow(color: Color(0xFFF9DCDC), blurRadius: 120, spreadRadius: 10) // blur-[120px] approx
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -size.height * 0.05, // bottom-[-5%]
            left: -size.width * 0.05, // left-[-5%]
            width: size.width * 0.40, // w-[40%]
            height: size.height * 0.50, // h-[50%]
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle, // rounded-full
                color: const Color(0xFFFBD185).withValues(alpha: 0.2), // bg-primary-container/20
                boxShadow: const [
                  BoxShadow(color: Color(0xFFFBD185), blurRadius: 100, spreadRadius: 10) // blur-[100px] approx
                ],
              ),
            ),
          ),

          // Successive Layering Decoration (Lower Right / Bottom) - z-10 (Behind Content)
          Positioned(
            bottom: 48, // p-12 implies 48px from bottom and right
            right: 48,
            child: IgnorePointer( // pointer-events-none
              child: Opacity(
                opacity: 0.2, // opacity-20 for mobile as per exact HTML
                child: Container(
                  width: 256, // w-64
                  height: 320, // h-80
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F4EF), // bg-surface-container-low
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(100)), // rounded-tl-[100px]
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1)) // shadow-sm
                    ],
                  ),
                  child: Stack(
                    children: [
                      // absolute inset-4 object-cover w-[calc(100%-32px)] h-[calc(100%-32px)] rounded-tl-[80px] grayscale
                      Positioned(
                        top: 16, left: 16, right: 16, bottom: 16, // inset-4
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(80)), // rounded-tl-[80px]
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColorFiltered(
                                colorFilter: const ColorFilter.matrix([
                                  // Grayscale
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0,      0,      0,      1, 0,
                                ]),
                                child: Image.asset(
                                  "assets/images/splash_accent.png",
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // Requested blur
                              // Removed BackdropFilter to avoid WebGL context loss errors on web
                              Container(color: Colors.transparent),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Main Layout (relative h-screen w-full flex flex-col items-center justify-center px-8)
          SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32), // px-8
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center, // justify-center
                        crossAxisAlignment: CrossAxisAlignment.center, // items-center
                      children: [
                        // Asymmetric Accent Element (mb-12 relative)
                        Opacity(
                          opacity: 1.0, // We will just use the stack at the root level instead
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 48), // mb-12
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(
                                  top: -24,
                                  right: -24,
                                  child: Transform.rotate(
                                    angle: 12 * math.pi / 180,
                                    child: Container(
                                      width: 96,
                                      height: 96,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: const Color(0xFF785A1A).withValues(alpha: 0.1), width: 1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 192,
                                  height: 256,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: const [
                                      BoxShadow(color: Colors.black26, blurRadius: 25, offset: Offset(0, 10), spreadRadius: -5)
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: ColorFiltered(
                                      colorFilter: const ColorFilter.matrix([
                                        0.2126, 0.7152, 0.0722, 0, 0,
                                        0.2126, 0.7152, 0.0722, 0, 0,
                                        0.2126, 0.7152, 0.0722, 0, 0,
                                        0,      0,      0,      1, 0,
                                      ]),
                                      child: Image.asset("assets/images/splash_hero.png", fit: BoxFit.cover),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: -16,
                                  left: -32,
                                  child: Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFFFFF),
                                      borderRadius: BorderRadius.circular(8),
                                      boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1))],
                                    ),
                                    child: const Icon(Icons.star, color: Color(0xFF785A1A), size: 36),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        Opacity(
                          opacity: 0.0, // Brand name hidden in layer 1
                          child: Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "SAHAMA FASHION",
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.44,
                                    height: 1.1,
                                    color: const Color(0xFF31332F),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "THE EDITORIAL ETHEREAL • COLLECTION NO. 01",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: 2.4,
                                  color: const Color(0xFF5E605B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 48),
                        
                        SizedBox(
                          width: 320,
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () => Navigator.pushReplacementNamed(context, '/'),
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF785A1A),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 15, offset: Offset(0, 10), spreadRadius: -3)],
                                  ),
                                  child: Center(
                                    child: Text(
                                      "ENTER THE GALLERY",
                                      style: GoogleFonts.manrope(
                                        color: const Color(0xFFFFF8F1),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border(bottom: BorderSide(color: const Color(0xFFB2B2AD).withValues(alpha: 0.3), width: 1)),
                                ),
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  "EXPLORE MODERNITY",
                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 3.0,
                                    color: const Color(0xFF5E605B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
                
                // absolute right-8 top-1/2 -translate-y-1/2 hidden lg:block (showing it anyway for exactness)
                Positioned(
                  right: 32, // right-8
                  top: size.height / 2, // top-1/2
                  child: FractionalTranslation(
                    translation: const Offset(0, -0.5), // -translate-y-1/2
                    child: Transform.rotate(
                      angle: math.pi / 2, // rotate-90
                      alignment: Alignment.center,
                      child: Text(
                        "ESTABLISHED TWENTY TWENTY FOUR",
                        style: GoogleFonts.manrope(
                          fontSize: 10, // text-[10px]
                          fontWeight: FontWeight.bold,
                          letterSpacing: 5.0, // 0.5em of 10px
                          color: const Color(0xFFB2B2AD), // text-outline-variant
                        ),
                      ),
                    ),
                  ),
                ),

                // absolute bottom-12 left-12 flex items-center gap-4
                Positioned(
                  bottom: 48, // bottom-12
                  left: 48, // left-12
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // w-12 h-[1px] bg-primary/40
                      Container(
                        width: 48,
                        height: 1,
                        color: const Color(0xFF785A1A).withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 16), // gap-4
                      // text-[9px] font-bold uppercase tracking-[0.2em] text-primary
                      Text(
                        "CURATED MINIMALIST AUTHORITY",
                        style: GoogleFonts.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.8, // 0.2em of 9px
                          color: const Color(0xFF785A1A),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Successive Layering Decoration (Lower Right / Bottom) - z-10 (In front of content, so button is behind it)
          Positioned(
            bottom: 48, // p-12 implies 48px from bottom and right
            right: 48,
            child: IgnorePointer( // pointer-events-none
              child: Opacity(
                opacity: 0.2, // opacity-20 for mobile as per exact HTML
                child: Container(
                  width: 256, // w-64
                  height: 320, // h-80
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F4EF), // bg-surface-container-low
                    borderRadius: BorderRadius.only(topLeft: Radius.circular(100)), // rounded-tl-[100px]
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1)) // shadow-sm
                    ],
                  ),
                  child: Stack(
                    children: [
                      // absolute inset-4 object-cover w-[calc(100%-32px)] h-[calc(100%-32px)] rounded-tl-[80px] grayscale
                      Positioned(
                        top: 16, left: 16, right: 16, bottom: 16, // inset-4
                        child: ClipRRect(
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(80)), // rounded-tl-[80px]
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColorFiltered(
                                colorFilter: const ColorFilter.matrix([
                                  // Grayscale
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0.2126, 0.7152, 0.0722, 0, 0,
                                  0,      0,      0,      1, 0,
                                ]),
                                child: Image.asset(
                                  "assets/images/splash_accent.png",
                                  fit: BoxFit.cover,
                                ),
                              ),
                              // Requested blur
                              // Removed BackdropFilter to avoid WebGL context loss errors on web
                              Container(color: Colors.transparent),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Layer 3: Brand Name (Overlays on top of the Second Image)
          IgnorePointer(
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(), // Don't steal scroll events
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Skeleton of Hero Image to maintain layout space
                        Opacity(
                          opacity: 0.0,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 48),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Positioned(top: -24, right: -24, child: Container(width: 96, height: 96)),
                                Container(width: 192, height: 256),
                                Positioned(bottom: -16, left: -32, child: Container(padding: const EdgeInsets.all(24), child: const Icon(Icons.star, size: 36))),
                              ],
                            ),
                          ),
                        ),
                        
                        // Visible Brand Name
                        Opacity(
                          opacity: 1.0,
                          child: Column(
                            children: [
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  "SAHAMA FASHION",
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 48,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -1.44,
                                    height: 1.1,
                                    color: const Color(0xFF31332F),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "THE EDITORIAL ETHEREAL • COLLECTION NO. 01",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.manrope(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: 2.4,
                                  color: const Color(0xFF5E605B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 48),
                        
                        // Skeleton of Button to maintain layout space
                        Opacity(
                          opacity: 0.0,
                          child: SizedBox(
                            width: 320,
                            child: Column(
                              children: [
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
                                  child: Center(
                                    child: Text(
                                      "ENTER THE GALLERY",
                                      style: GoogleFonts.manrope(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Container(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    "EXPLORE MODERNITY",
                                    style: GoogleFonts.manrope(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 3.0,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
