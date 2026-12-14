import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'role_selection_screen.dart';
import '../utils/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool _isLastPage = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _controller,
            onPageChanged: (index) {
              setState(() => _isLastPage = index == 3);
            },
            children: [
              _buildPage(
                color: Colors.green.shade50,
                title: 'Welcome to LevoMove',
                subtitle: 'A specialized companion for Parkinson\'s care and neural movement therapy.',
                icon: Icons.healing,
              ),
              _buildPage(
                color: Colors.blue.shade50,
                title: 'Track Medication',
                subtitle: 'Never miss a Levodopa dose. Log your ON/OFF status to see how your meds impact your day.',
                icon: Icons.medication,
              ),
              _buildPage(
                color: Colors.orange.shade50,
                title: 'Guided Exercises',
                subtitle: 'Personalized movement therapy designed to improve gait, balance, and motor skills.',
                icon: Icons.fitness_center,
              ),
              _buildPage(
                color: Colors.purple.shade50,
                title: 'Smart Insights',
                subtitle: 'Generate monthly PDF reports and share your progress with your therapist directly.',
                icon: Icons.assessment,
              ),
            ],
          ),
          Container(
            alignment: const Alignment(0, 0.85),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => _controller.jumpToPage(3),
                  child: const Text('SKIP'),
                ),
                SmoothPageIndicator(
                  controller: _controller,
                  count: 4,
                  effect: const WormEffect(
                    activeDotColor: AppTheme.primaryColor,
                    dotHeight: 10,
                    dotWidth: 10,
                  ),
                ),
                _isLastPage
                    ? TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
                          );
                        },
                        child: const Text('START'),
                      )
                    : TextButton(
                        onPressed: () => _controller.nextPage(
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeIn,
                        ),
                        child: const Text('NEXT'),
                      ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage({required Color color, required String title, required String subtitle, required IconData icon}) {
    return Container(
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 100, color: AppTheme.primaryColor),
          const SizedBox(height: 64),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
          ),
        ],
      ),
    );
  }
}
