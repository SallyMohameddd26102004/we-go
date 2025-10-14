import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OnboardingTemplate extends StatelessWidget {
  final String vectorPath;
  final String imagePath;
  final String title;
  final String description;
  final VoidCallback? onNext;
  final VoidCallback? onSkip;
  final bool showSkip;

  const OnboardingTemplate({
    super.key,
    required this.vectorPath,
    required this.imagePath,
    required this.title,
    required this.description,
    this.onNext,
    this.onSkip,
    this.showSkip = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // 🔵 الخلفية (الـ Vector من Figma)
          Positioned(
            top: screenHeight * 0.15, // من قيمة Y = 192
            left: -screenWidth * 0.50, // من قيمة X = -235
            child: Transform.rotate(
              angle: -32.03 * (math.pi / 180), // دوران من Figma (-32 درجة)
              child: SvgPicture.asset(
                vectorPath,
                width: screenWidth * 15.99, // من W = 441
                height: screenHeight * 0.52, // من H = 303
                fit: BoxFit.contain,
              ),
            ),
          ),

          // 🧍‍♀️ المحتوى فوق الخلفية
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // زر Skip في الأعلى يمين
                  if (showSkip)
                    Align(
                      alignment: Alignment.topRight,
                      child: TextButton(
                        onPressed: onSkip,
                        child: const Text(
                          "Skip",
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                  const Spacer(),

                  // الصورة الرئيسية (bus / girl / mobile)
                  Image.asset(
                    imagePath,
                    height: screenHeight * 0.30,
                  ),

                  const SizedBox(height: 20),

                  // النصوص
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text(
                      description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                  const Spacer(),

                  // زر السهم (Next)
                  Align(
                    alignment: Alignment.bottomRight,
                    child: GestureDetector(
                      onTap: onNext,
                      child: const Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: Icon(
                          Icons.arrow_circle_right,
                          color: Color(0xFF0190DC), // نفس لون Figma
                          size: 45,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

