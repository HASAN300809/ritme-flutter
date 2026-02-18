part of 'splash_controller.dart';

class _SplashView extends GetView<SplashController> {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0AAE7C), Color(0xFF028960)],
          ),
        ),
        child: Column(
          children: [
            const Spacer(),
            // App Icon
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(32),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                size: 64,
                color: Color(0xFF028960),
              ),
            ),
            const SizedBox(height: 24),
            // App Name
            const Text(
              'Ritme',
              style: TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.bold,
                fontFamily: 'Maven-Pro'
              ),
            ),
            const SizedBox(height: 12),
            // Tagline
            const Text(
              'Craft your perfect\nschedule, effortlessly.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w500,
                fontFamily: 'Poppins',
                height: 1.4,
              ),
            ),
            const Spacer(),
            // Bottom bar indicator (mocking the style if needed, or just padding)
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
