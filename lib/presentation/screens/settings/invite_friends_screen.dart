import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';
import 'package:giver_receiver/presentation/widgets/CustomHeader/custom_header.dart';

class InviteFriendsScreen extends StatelessWidget {
  const InviteFriendsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            const CustomHeader(icon: Icons.card_giftcard_rounded, title: 'دعوة الأصدقاء'),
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
                            child: Icon(Icons.share_rounded, size: 48, color: primary),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'شارك التطبيق مع أصدقائك',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'ادعُ أصدقائك للانضمام إلى منصة "واهب وموهوب له" وساعد في نشر الخير',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5),
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: () => _shareApp(context),
                              icon: const Icon(Icons.copy_rounded, color: Colors.white),
                              label: const Text(
                                'نسخ رابط الدعوة',
                                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primary,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: OutlinedButton.icon(
                              onPressed: () => _shareAppLink(context),
                              icon: const Icon(Icons.share_rounded, size: 20),
                              label: const Text(
                                'مشاركة عبر التطبيقات',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primary,
                                side: BorderSide(color: primary),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
          ],
        ),
      ),
    );
  }

  void _shareApp(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: 'https://play.google.com/store/apps/details?id=com.giver_receiver'));
    showAppDialog(context, const AppDialogData(
      message: 'تم نسخ رابط الدعوة، يمكنك مشاركته الآن مع أصدقائك',
      type: AppDialogType.success,
    ));
  }

  void _shareAppLink(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: 'https://play.google.com/store/apps/details?id=com.giver_receiver'));
    showAppDialog(context, const AppDialogData(
      message: 'تم نسخ رابط التطبيق، يمكنك مشاركته مع أصدقائك',
      type: AppDialogType.success,
    ));
  }
}
