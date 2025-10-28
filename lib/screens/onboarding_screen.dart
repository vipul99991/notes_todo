import 'package:flutter/material.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import 'enhanced_home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _introKey = GlobalKey<IntroductionScreenState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return IntroductionScreen(
      key: _introKey,
      globalBackgroundColor: theme.scaffoldBackgroundColor,
      allowImplicitScrolling: true,
      autoScrollDuration: 3000,
      infiniteAutoScroll: false,
      globalHeader: _buildHeader(context),
      globalFooter: _buildFooter(context),
      pages: [
        _buildWelcomePage(context),
        _buildNotesPage(context),
        _buildCategoriesPage(context),
        _buildTemplatesPage(context),
        _buildRemindersPage(context),
        _buildGetStartedPage(context),
      ],
      onDone: () => _onIntroEnd(context),
      onSkip: () => _onIntroEnd(context),
      showSkipButton: true,
      skip: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.primaryColor.withOpacity(0.3)),
        ),
        child: Text(
          'Skip',
          style: TextStyle(
            color: theme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ).animate().fadeIn(duration: 600.ms).slideX(begin: 0.3),
      next: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.primaryColor, theme.primaryColor.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          Icons.arrow_forward_ios,
          color: theme.colorScheme.onPrimary,
          size: 20,
        ),
      ).animate().scale(delay: 300.ms, duration: 600.ms),
      done: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [theme.primaryColor, theme.colorScheme.secondary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: theme.primaryColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Text(
          "Let's Start!",
          style: TextStyle(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      )
          .animate()
          .scale(delay: 500.ms, duration: 800.ms)
          .shimmer(duration: 2000.ms),
      curve: Curves.fastLinearToSlowEaseIn,
      controlsMargin: const EdgeInsets.all(16),
      controlsPadding: const EdgeInsets.fromLTRB(8.0, 4.0, 8.0, 4.0),
      dotsDecorator: DotsDecorator(
        size: const Size(10.0, 10.0),
        color: theme.colorScheme.outline.withOpacity(0.3),
        activeSize: const Size(22.0, 10.0),
        activeColor: theme.primaryColor,
        activeShape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(25.0)),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor.withOpacity(0.1),
            Colors.transparent,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            Theme.of(context).primaryColor.withOpacity(0.05),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }

  PageViewModel _buildWelcomePage(BuildContext context) {
    final theme = Theme.of(context);

    return PageViewModel(
      title: "",
      bodyWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  theme.primaryColor.withOpacity(0.3),
                  theme.primaryColor.withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notes_rounded,
              size: 120,
              color: theme.primaryColor,
            ),
          ).animate().scale(duration: 1000.ms, curve: Curves.elasticOut),
          const SizedBox(height: 40),
          AnimatedTextKit(
            animatedTexts: [
              TyperAnimatedText(
                'Welcome to\nNotes & Todo',
                textAlign: TextAlign.center,
                textStyle: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                  height: 1.2,
                ),
                speed: const Duration(milliseconds: 100),
              ),
            ],
            totalRepeatCount: 1,
          ),
          const SizedBox(height: 20),
          Text(
            'Your premium companion for\norganizing thoughts and tasks',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.4,
            ),
          ).animate().fadeIn(delay: 2000.ms, duration: 800.ms),
        ],
      ),
    );
  }

  PageViewModel _buildNotesPage(BuildContext context) {
    final theme = Theme.of(context);

    return PageViewModel(
      title: "",
      bodyWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.withOpacity(0.2),
                  Colors.purple.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(90),
            ),
            child: Icon(
              Icons.edit_note_rounded,
              size: 100,
              color: theme.primaryColor,
            ),
          ).animate().slideY(begin: 0.3, duration: 800.ms).fadeIn(),
          const SizedBox(height: 40),
          Text(
            'Beautiful Notes',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ).animate().slideX(begin: 0.2, duration: 600.ms).fadeIn(),
          const SizedBox(height: 16),
          Text(
            'Create rich, formatted notes with\nbeautiful themes and layouts.\nExpress your ideas with style.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          )
              .animate()
              .slideX(begin: -0.2, delay: 300.ms, duration: 600.ms)
              .fadeIn(),
        ],
      ),
    );
  }

  PageViewModel _buildCategoriesPage(BuildContext context) {
    final theme = Theme.of(context);

    return PageViewModel(
      title: "",
      bodyWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.orange.withOpacity(0.2),
                  Colors.red.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(90),
            ),
            child: Icon(
              Icons.category_rounded,
              size: 100,
              color: Colors.orange,
            ),
          )
              .animate()
              .scale(delay: 200.ms, duration: 800.ms, curve: Curves.bounceOut),
          const SizedBox(height: 40),
          Text(
            'Smart Categories',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ).animate().slideY(begin: 0.2, duration: 600.ms).fadeIn(),
          const SizedBox(height: 16),
          Text(
            'Organize with colorful categories\nand emoji icons. Find everything\ninstantly with smart filtering.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          )
              .animate()
              .slideY(begin: -0.2, delay: 300.ms, duration: 600.ms)
              .fadeIn(),
        ],
      ),
    );
  }

  PageViewModel _buildTemplatesPage(BuildContext context) {
    final theme = Theme.of(context);

    return PageViewModel(
      title: "",
      bodyWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.green.withOpacity(0.2),
                  Colors.teal.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(90),
            ),
            child: Icon(
              Icons.description_rounded,
              size: 100,
              color: Colors.green,
            ),
          ).animate().rotate(duration: 1000.ms).fadeIn(),
          const SizedBox(height: 40),
          Text(
            'Quick Templates',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ).animate().slideX(begin: 0.3, duration: 600.ms).fadeIn(),
          const SizedBox(height: 16),
          Text(
            'Start faster with pre-designed\ntemplates for meetings, journals,\ntodo lists, and more.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          )
              .animate()
              .slideX(begin: -0.3, delay: 300.ms, duration: 600.ms)
              .fadeIn(),
        ],
      ),
    );
  }

  PageViewModel _buildRemindersPage(BuildContext context) {
    final theme = Theme.of(context);

    return PageViewModel(
      title: "",
      bodyWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.2),
                  Colors.pink.withOpacity(0.2),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(90),
            ),
            child: Icon(
              Icons.notifications_active_rounded,
              size: 100,
              color: Colors.purple,
            ),
          ).animate().shake(duration: 1000.ms).fadeIn(),
          const SizedBox(height: 40),
          Text(
            'Smart Reminders',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ).animate().slideY(begin: 0.3, duration: 600.ms).fadeIn(),
          const SizedBox(height: 16),
          Text(
            'Never forget important tasks.\nSet intelligent reminders and\nstay on top of your schedule.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          )
              .animate()
              .slideY(begin: -0.3, delay: 300.ms, duration: 600.ms)
              .fadeIn(),
        ],
      ),
    );
  }

  PageViewModel _buildGetStartedPage(BuildContext context) {
    final theme = Theme.of(context);

    return PageViewModel(
      title: "",
      bodyWidget: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  theme.primaryColor.withOpacity(0.4),
                  theme.primaryColor.withOpacity(0.2),
                  Colors.transparent,
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.rocket_launch_rounded,
              size: 120,
              color: theme.primaryColor,
            ),
          )
              .animate()
              .scale(duration: 800.ms, curve: Curves.elasticOut)
              .then()
              .shimmer(duration: 2000.ms, colors: [
            theme.primaryColor,
            theme.colorScheme.secondary,
          ]),
          const SizedBox(height: 40),
          AnimatedTextKit(
            animatedTexts: [
              WavyAnimatedText(
                'Ready to Start!',
                textStyle: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
                speed: const Duration(milliseconds: 200),
              ),
            ],
            totalRepeatCount: 1,
          ),
          const SizedBox(height: 20),
          Text(
            'Your journey to better organization\nstarts now. Create your first note\nand experience the magic!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: theme.colorScheme.onSurface.withOpacity(0.7),
              height: 1.5,
            ),
          ).animate().fadeIn(delay: 1500.ms, duration: 800.ms),
        ],
      ),
    );
  }

  void _onIntroEnd(BuildContext context) {
    final settingsProvider =
        Provider.of<SettingsProvider>(context, listen: false);
    settingsProvider.setFirstTime(false);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const EnhancedHomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 0.1),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              )),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }
}
