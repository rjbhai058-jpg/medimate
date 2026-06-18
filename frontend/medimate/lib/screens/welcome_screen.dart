import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final PageController _topController = PageController();
  final PageController _bottomController = PageController();

  int _topPage = 0;
  int _bottomPage = 1;
  Timer? _timer;

  final List<Map<String, dynamic>> features = [
    {
      "icon": Icons.groups_rounded,
      "iconBg": const Color(0xFFE7F6EF),
      "iconColor": const Color(0xFF2A9D6F),
      "title": "Guardian monitoring",
      "subtitle": "Keep loved ones on track remotely",
      "step": "1 / 3",
    },
    {
      "icon": Icons.medical_services_outlined,
      "iconBg": const Color(0xFFF2EEFF),
      "iconColor": const Color(0xFF6C63FF),
      "title": "Doctor-connected",
      "subtitle": "Your doctor sees your adherence live",
      "step": "2 / 3",
    },
    {
      "icon": Icons.notifications_active_rounded,
      "iconBg": const Color(0xFFEAF4F8),
      "iconColor": const Color(0xFF118AB2),
      "title": "Smart reminders",
      "subtitle": "Never miss a medication dose again",
      "step": "3 / 3",
    },
  ];

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_topController.hasClients) {
        _topPage++;

        _topController.animateToPage(
          _topPage,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
        );
      }

      if (_bottomController.hasClients) {
        _bottomPage++;

        _bottomController.animateToPage(
          _bottomPage,
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();

    _topController.dispose();
    _bottomController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height,
            ),
            child: Column(
              children: [
                const SizedBox(height: 40),

                Container(
                  width: 165,
                  height: 165,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4F8),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Image.asset(
                      "assets/images/pill.png",
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                const SizedBox(height: 42),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    "Never miss a dose again",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1B1B1B),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 38),
                  child: Text(
                    "MediMate tracks all your medications and sends smart reminders at exactly the right time — every day.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      color: Color(0xFF5F5F5F),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 38,
                      height: 10,
                      decoration: BoxDecoration(
                        color: const Color(0xFF118AB2),
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD8D8D8),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD8D8D8),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 34),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  child: SizedBox(
                    width: double.infinity,
                    height: 62,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignupScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF118AB2),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        "Get started",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF666666),
                    ),
                    children: [
                      const TextSpan(text: "Already have an account? "),
                      TextSpan(
                        text: "Sign in",
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w700,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginScreen(),
                              ),
                            );
                          },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDFDFD),
                    border: Border(top: BorderSide(color: Color(0xFFE5E5E5))),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 90,
                        child: PageView.builder(
                          controller: _topController,
                          itemBuilder: (context, index) {
                            final item = features[index % features.length];

                            return _featureTile(
                              icon: item["icon"],
                              iconBg: item["iconBg"],
                              iconColor: item["iconColor"],
                              title: item["title"],
                              subtitle: item["subtitle"],
                              step: item["step"],
                            );
                          },
                        ),
                      ),

                      const Divider(height: 1),

                      SizedBox(
                        height: 90,
                        child: PageView.builder(
                          controller: _bottomController,
                          itemBuilder: (context, index) {
                            final item =
                                features[(index + 1) % features.length];

                            return _featureTile(
                              icon: item["icon"],
                              iconBg: item["iconBg"],
                              iconColor: item["iconColor"],
                              title: item["title"],
                              subtitle: item["subtitle"],
                              step: item["step"],
                            );
                          },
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
    );
  }

  static Widget _featureTile({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String step,
  }) {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: iconColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF222222),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
          Text(
            step,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF666666),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
