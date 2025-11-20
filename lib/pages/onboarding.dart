import 'package:flutter/material.dart';
import 'login.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFFAF9), Color(0xFFFFFDFD)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox(height: 30),

              Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(size: const Size(160, 220), painter: UPainter()),

                  const Positioned(
                    right: 55,
                    top: 60,
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: Color(0xFF74A6C2),
                    ),
                  ),

                  const Positioned(
                    left: 55,
                    top: 60,
                    child: CircleAvatar(
                      radius: 26,
                      backgroundColor: Color(0xFF74A6C2),
                    ),
                  ),

                  Positioned(
                    top: 70,
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE3D8),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text('⛅', style: TextStyle(fontSize: 34)),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              Column(
                children: const [
                  Text(
                    "Welcome to",
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 43,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1C1C1C),
                      height: 1.3,
                    ),
                  ),

                  Text(
                    "Weatherly!",
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1C1C1C),
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Teman setia kamu buat tahu cuaca hari ini.",
                    style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 30,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5CA2C4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginPage(),
                        ),
                      );
                    },
                    child: const Text(
                      "Get Started",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFF1EE)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width * 0.25, 0)
      ..lineTo(size.width * 0.25, size.height * 0.65)
      ..arcToPoint(
        Offset(size.width * 0.75, size.height * 0.65),
        radius: Radius.circular(size.width * 0.25),
        clockwise: false,
      )
      ..lineTo(size.width * 0.75, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
