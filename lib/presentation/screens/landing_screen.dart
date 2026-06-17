import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/screens/auth/sign_in_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  // 0 = واهب (donor), 1 = موهوب (recipient)
  int _activeHowItWorksTab = 0;

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final primaryColor = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: Row(
          children: [
            Image.asset(
              "assets/images/logo.png",
              height: 40,
              errorBuilder: (context, error, stackTrace) {
                return Icon(Icons.volunteer_activism, color: primaryColor, size: 30);
              },
            ),
            const SizedBox(width: 8),
            Text(
              "واهب",
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: SizeConfig.width * 0.05,
              ),
            ),
          ],
        ),
        actions: [
          _buildHeaderLink("الرئيسية", true),
          _buildHeaderLink("عن واهب", false),
          _buildHeaderLink("تواصل معنا", false),
          const SizedBox(width: 10),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Hero Section
              _buildHeroSection(primaryColor),

              const SizedBox(height: 30),

              // 2. How it works section (ازاي المنصة بتشتغل؟)
              _buildHowItWorksSection(primaryColor),

              const SizedBox(height: 35),

              // 3. Types of donations (انواع التبرع المتاحة)
              _buildDonationTypesSection(primaryColor),

              const SizedBox(height: 35),

              // 4. Impact statistics (أرقامنا بتحكي عن تأثيرنا)
              _buildImpactSection(primaryColor),

              const SizedBox(height: 35),

              // 5. Testimonials (قصص من مجتمعنا)
              _buildTestimonialsSection(primaryColor),

              const SizedBox(height: 35),

              // 6. Dignity & Privacy banner (أمانك وكرامتك أولويتنا)
              _buildPrivacyBanner(primaryColor),

              const SizedBox(height: 40),

              // 7. Footer Call to Action (مستعد تبدأ؟)
              _buildFooterCta(primaryColor),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderLink(String title, bool isActive) {
    final primaryColor = AppColors().primaryColor;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6.0),
        child: Text(
          title,
          style: TextStyle(
            color: isActive ? primaryColor : Colors.grey[600],
            fontSize: SizeConfig.width * 0.035,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // --- Hero Section ---
  Widget _buildHeroSection(Color primaryColor) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.85),
            primaryColor.withOpacity(0.7),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.25),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Decorative background circles
            Positioned(
              top: -50,
              left: -50,
              child: CircleAvatar(
                radius: 100,
                backgroundColor: Colors.white.withOpacity(0.06),
              ),
            ),
            Positioned(
              bottom: -30,
              right: -30,
              child: CircleAvatar(
                radius: 80,
                backgroundColor: Colors.white.withOpacity(0.04),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    "بمساعدتك\nتقدر تغير حياة",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: SizeConfig.width * 0.075,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 16),
                  Text(
                    "سواء كنت حابب تدي أو محتاج مساعدة، إحنا هنا عشان نسهل الموضوع عليك",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: SizeConfig.width * 0.04,
                      height: 1.5,
                    ),
                  ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _navigateToSignIn("Donor"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primaryColor,
                            elevation: 2,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "أنا واهب (متبرع)",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _navigateToSignIn("Recipient"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "أنا موهوب (مستفيد)",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 400.ms, duration: 600.ms).scale(begin: const Offset(0.95, 0.95)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- How It Works Section ---
  Widget _buildHowItWorksSection(Color primaryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          "ازاي المنصة بتشتغل؟",
          style: TextStyle(
            fontSize: SizeConfig.width * 0.055,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 20),
        // Tab switcher
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(30),
          ),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _activeHowItWorksTab = 0),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _activeHowItWorksTab == 0 ? primaryColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "لو انت واهب",
                      style: TextStyle(
                        color: _activeHowItWorksTab == 0 ? Colors.white : Colors.grey[700],
                        fontWeight: FontWeight.bold,
                        fontSize: SizeConfig.width * 0.038,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _activeHowItWorksTab = 1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _activeHowItWorksTab == 1 ? primaryColor : Colors.transparent,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      "لو انت موهوب",
                      style: TextStyle(
                        color: _activeHowItWorksTab == 1 ? Colors.white : Colors.grey[700],
                        fontWeight: FontWeight.bold,
                        fontSize: SizeConfig.width * 0.038,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Active Tab content
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _activeHowItWorksTab == 0
              ? _buildHowItWorksSteps([
                  _HowItWorksStepModel(
                    number: "1",
                    title: "سجل حسابك",
                    description: "بخطوات بسيطة وسريعة، ادخل رقمك وبياناتك واعمل حساب جديد لتتمكن من التبرع.",
                  ),
                  _HowItWorksStepModel(
                    number: "2",
                    title: "اعرض تبرعك",
                    description: "صور الملابس أو الكتب أو أي منتج تقدر تتبرع بيه وارفق صورته وتفاصيله بالمنصة.",
                  ),
                  _HowItWorksStepModel(
                    number: "3",
                    title: "سلم الأمانة",
                    description: "مندوبنا هيوصلك لحد باب البيت يستلم منك التبرع ويوصله للمستحق بخصوصية تامة.",
                  ),
                ], key: const ValueKey(0))
              : _buildHowItWorksSteps([
                  _HowItWorksStepModel(
                    number: "1",
                    title: "سجل حسابك",
                    description: "بخطوات بسيطة، ادخل رقمك وبياناتك وسجل دخولك للمنصة لرؤية الطلبات والمساعدات.",
                  ),
                  _HowItWorksStepModel(
                    number: "2",
                    title: "تصفح واطلب",
                    description: "تقدر تشوف الطلبات وتختار المنتج اللي محتاجه وتطلبه مباشرة بضغطة زر.",
                  ),
                  _HowItWorksStepModel(
                    number: "3",
                    title: "وسيط لحماية الخصوصية",
                    description: "بيكون فيه أدمن وسيط بينكم عشان يحمي الخصوصية ومحدش يعرف التاني، والطلب يوصلك لبيتك.",
                  ),
                ], key: const ValueKey(1)),
        ),
      ],
    );
  }

  Widget _buildHowItWorksSteps(List<_HowItWorksStepModel> steps, {required Key key}) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: steps.map((step) => _buildStepCard(step)).toList(),
      ),
    );
  }

  Widget _buildStepCard(_HowItWorksStepModel step) {
    final primaryColor = AppColors().primaryColor;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Number Circle
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              step.number,
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  step.description,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0);
  }

  // --- Available Donation Types ---
  Widget _buildDonationTypesSection(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.center,
            child: Text(
              "انواع التبرع المتاحة",
              style: TextStyle(
                fontSize: SizeConfig.width * 0.055,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildDonationCard(
                  icon: Icons.checkroom,
                  title: "الملابس",
                  description: "هدومنا القديمة ممكن تكون لبس جديد لغيرنا. بنقبل كل أنواع الملابس النظيفة.",
                  actionText: "تبرع بملابس",
                  onTap: () => _navigateToSignIn("Donor"),
                  primaryColor: primaryColor,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildDonationCard(
                  icon: Icons.school,
                  title: "التعليم",
                  description: "كتب، أو أدوات مدرسية. مساعدة بسيطة بتفتح باب مستقبل لطالب محتاج.",
                  actionText: "تبرع للتعليم",
                  onTap: () => _navigateToSignIn("Donor"),
                  primaryColor: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDonationCard({
    required IconData icon,
    required String title,
    required String description,
    required String actionText,
    required VoidCallback onTap,
    required Color primaryColor,
  }) {
    return Container(
      height: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F7F6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryColor.withOpacity(0.08), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(icon, color: primaryColor, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              description,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionText,
                  style: TextStyle(
                    color: primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.arrow_back, color: primaryColor, size: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Impact Section ---
  Widget _buildImpactSection(Color primaryColor) {
    return Container(
      color: const Color(0xFFEAF4F2),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      child: Column(
        children: [
          Text(
            "أرقامنا بتحكي عن تأثيرنا",
            style: TextStyle(
              fontSize: SizeConfig.width * 0.05,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildImpactMetric("+5K", "قطعة ملابس", primaryColor),
              _buildImpactMetric("+6.9K", "طالب مدعوم", primaryColor),
              _buildImpactMetric("12", "محافظة", primaryColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImpactMetric(String number, String label, Color primaryColor) {
    return Column(
      children: [
        Text(
          number,
          style: TextStyle(
            color: primaryColor,
            fontSize: SizeConfig.width * 0.065,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[700],
            fontSize: SizeConfig.width * 0.035,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // --- Testimonials Section ---
  Widget _buildTestimonialsSection(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            "قصص من مجتمعنا",
            style: TextStyle(
              fontSize: SizeConfig.width * 0.055,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          _buildTestimonialCard(
            name: "مريم أحمد",
            role: "واهب",
            quote: "قدمت حاجة بسيطة ماكنتش بستخدمها... واللي حصل إن الموضوع كان أسهل بكتير مما توقعت. التجربة كانت مريحة جداً وهويتي محفوظة بخصوصية تامة.",
            avatarColor: Colors.amber[100]!,
            avatarIcon: Icons.person,
          ),
          const SizedBox(height: 12),
          _buildTestimonialCard(
            name: "محمد أحمد",
            role: "موهوب",
            quote: "كنت بدور على دعم بسيط في مهارة معينة... وقدرت ألاقي حد يساعدني بكل لطف. التجربة كانت سريعة وواضحة، وحسيت إن في ناس فعلاً عايزة تساعد بخصوصية وأمان.",
            avatarColor: Colors.blue[100]!,
            avatarIcon: Icons.person_outline,
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard({
    required String name,
    required String role,
    required String quote,
    required Color avatarColor,
    required IconData avatarIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: avatarColor,
                child: Icon(avatarIcon, color: Colors.black54),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    role,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "\"$quote\"",
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  // --- Privacy Banner ---
  Widget _buildPrivacyBanner(Color primaryColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryColor.withOpacity(0.15), width: 1),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.shield_outlined, color: primaryColor, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "أمانك وكرامتك أولويتنا",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "بياناتك مشفرة بالكامل، وهويتك محفوظة. احنا بنضمن عملية تبرع واستقبال تراعي الخصوصية والكرامة الإنسانية.",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Footer CTA ---
  Widget _buildFooterCta(Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            "مستعد تبدأ؟",
            style: TextStyle(
              fontSize: SizeConfig.width * 0.055,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "انضم إلى آلاف المستخدمين الذين يثقون بنا",
            style: TextStyle(
              fontSize: SizeConfig.width * 0.038,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _navigateToSignIn("Donor"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    "أنا واهب (متبرع)",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _navigateToSignIn("Recipient"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: primaryColor,
                    side: BorderSide(color: primaryColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    "أنا موهوب (مستفيد)",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateToSignIn(String role) {
    userRole = role; // Set global variable
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
    );
  }
}

class _HowItWorksStepModel {
  final String number;
  final String title;
  final String description;

  _HowItWorksStepModel({
    required this.number,
    required this.title,
    required this.description,
  });
}
