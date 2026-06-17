import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/presentation/widgets/CustomHeader/custom_header.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const CustomHeader(icon: Icons.info_outline_rounded, title: 'عن التطبيق'),
            const SizedBox(height: 24),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.volunteer_activism_rounded, size: 48, color: primary),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'واهب وموهوب له',
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'الإصدار 1.0.1',
                            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'تطبيق يهدف إلى ربط الواهبين بالأشخاص الذين يحتاجون المساعدة، بطريقة آمنة وخصوصية تامة.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.7),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _infoTile(primary, Icons.verified_user_rounded, 'خصوصية تامة', 'هويتك محمية بالكامل طوال عملية التبرع'),
                    const SizedBox(height: 10),
                    _infoTile(primary, Icons.shield_rounded, 'آمن وموثوق', 'جميع العمليات مشفرة وآمنة'),
                    const SizedBox(height: 10),
                    _infoTile(primary, Icons.diversity_3_rounded, 'مجتمع متعاون', 'نسعى لبناء مجتمع قائم على التكافل والتكاتف'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoTile(Color primary, IconData icon, String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
