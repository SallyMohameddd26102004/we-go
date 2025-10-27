import 'package:flutter/material.dart';
import 'package:travel_go/widgets/onboarding_template.dart';
import 'package:travel_go/pages/login_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _currentIndex = 0;

  
  final List<Map<String, String>> onboardingData = [
    {
      "type": "logo",
      "image": "assets/images/Frame 1.png",
    },
    {
      "vector": "assets/images/Vector_1.svg",
      "image": "assets/images/bus.png",
      "title": "Let's Travel!",
      "description":
          "WeTravel makes exploring Dubai easier than ever. Book, enjoy & smooth travel experience every time.",
    },
    {
      "vector": "assets/images/Vector_2.svg",
      "image": "assets/images/girl.png",
      "title": "Explore Dubai!",
      "description":
          "Your all-in-one bus app for fast booking and easy payments.",
    },
    {
      "vector": "assets/images/Vector_3.svg",
      "image": "assets/images/mobile.png",
      "title": "Plan your trips!",
      "description":
          "Discover Dubai effortlessly and enjoy a comfortable journey.",
    },
  ];

  void _nextPage() {
    if (_currentIndex < onboardingData.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: onboardingData.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final item = onboardingData[index];

              if (item["type"] == "logo") {
                return GestureDetector(
                  onTap: _nextPage, 
                  child: Container(
                    color: Colors.white,
                    child: Center(
                      child: Image.asset(item["image"]!, width: 220),
                    ),
                  ),
                );
              }

              return OnboardingTemplate(
                vectorPath: item["vector"]!,
                imagePath: item["image"]!,
                title: item["title"]!,
                description: item["description"]!,
                onNext: _nextPage,
                onSkip: () => _controller.jumpToPage(onboardingData.length - 1),
                showSkip: index != onboardingData.length - 1,
              );
            },
          ),
         if (_currentIndex != 0)
            Positioned(
              bottom: 25,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  onboardingData.length - 1,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index + 1 ? 20 : 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color:
                          _currentIndex == index + 1
                              ? Colors.blueAccent
                              : Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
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
