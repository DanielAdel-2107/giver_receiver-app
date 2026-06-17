

import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/Donor/GetCurrentUserData/get_current_user_data.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/screens/Donor/BottomNavigationBarDonor/my_items_screen/all_requests_on_my_items_screen.dart';
import 'package:giver_receiver/presentation/screens/Recipient/BottomNavigationBarRecipient/contact_us_screen.dart';
import 'package:giver_receiver/presentation/screens/auth/edite_profile_screen.dart';
import 'package:giver_receiver/presentation/screens/auth/sign_in_screen.dart';
import 'package:giver_receiver/presentation/screens/settings/about_app_screen.dart';
import 'package:giver_receiver/presentation/screens/settings/change_password_screen.dart';
import 'package:giver_receiver/presentation/screens/settings/invite_friends_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _currentUserData = CurrentUserData();
  Map<String, dynamic>? profileData;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final data = await _currentUserData.getCurrentUserData();
    if (mounted) setState(() => profileData = data);
  }

  // ─────────────────────── helpers ───────────────────────
  Color get _primary => AppColors().primaryColor;

  // ─────────────────────── build ───────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              if (userRole == 'Donor') _buildStatsRow(),
              const SizedBox(height: 12),
              _buildMenuCard(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────────────── Header ───────────────────────
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 24,
        bottom: 32,
        right: 24,
        left: 24,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_primary, _primary.withValues(alpha: 0.72)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Column(
        children: [
          // Avatar
          GestureDetector(
            onTap: _goEditProfile,
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 52,
                  backgroundColor: Colors.white24,
                  backgroundImage: NetworkImage(
                    profileData?['image'] ??
                        'https://ui-avatars.com/api/?name=User&background=ffffff&color=1B7A5A',
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.edit, size: 14, color: _primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            profileData?['full_name'] ?? '—',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            profileData?['phone_number'] ?? '',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _goEditProfile,
            icon: const Icon(Icons.edit_outlined, size: 16, color: Colors.white),
            label: const Text(
              'تعديل الملف الشخصي',
              style: TextStyle(color: Colors.white, fontSize: 13),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0x80FFFFFF)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────── Stats Row ───────────────────────
  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Row(
        children: [
          _buildStatCard(
            future: _currentUserData.getCurrentDonationsCount(),
            label: 'التبرعات الحالية',
            icon: Icons.volunteer_activism_outlined,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            future: _currentUserData.getPreviousDonationsCount(),
            label: 'التبرعات السابقة',
            icon: Icons.history_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required Future<int> future,
    required String label,
    required IconData icon,
  }) {
    return Expanded(
      child: FutureBuilder<int>(
        future: future,
        builder: (context, snapshot) {
          final count = snapshot.data ?? 0;
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: _primary, size: 22),
                ),
                const SizedBox(height: 10),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: _primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ─────────────────────── Menu Card ───────────────────────
  Widget _buildMenuCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            _menuTile(
              icon: Icons.lock_outline_rounded,
              label: 'تغيير كلمة المرور',
              onTap: _goChangePassword,
            ),
            _divider(),
            _menuTile(
              icon: Icons.card_giftcard_rounded,
              label: 'دعوة الأصدقاء',
              onTap: _goInviteFriends,
            ),
            _divider(),
            _menuTile(
              icon: Icons.volunteer_activism_outlined,
              label: 'الطلبات على تبرعاتي',
              onTap: _goMyRequests,
            ),
            _divider(),
            _menuTile(
              icon: Icons.info_outline_rounded,
              label: 'عن التطبيق',
              onTap: _goAboutApp,
            ),
            _divider(),
            _menuTile(
              icon: Icons.mail_outline_rounded,
              label: 'تواصل معنا',
              onTap: _goContactUs,
            ),
            _divider(),
            _menuTile(
              icon: Icons.logout_rounded,
              label: 'تسجيل الخروج',
              color: Colors.redAccent,
              onTap: _signOut,
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final tileColor = color ?? _primary;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: tileColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: tileColor, size: 20),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: color ?? Colors.black87,
        ),
      ),
      trailing: Icon(
        Icons.arrow_back_ios_new_rounded,
        size: 14,
        color: Colors.grey[400],
      ),
      onTap: onTap,
    );
  }

  Widget _divider() =>
      const Divider(height: 0, thickness: 0.5, indent: 60, endIndent: 16);

  // ─────────────────────── Actions ───────────────────────
  void _goChangePassword() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChangePasswordScreen()),
    );
  }

  void _goInviteFriends() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const InviteFriendsScreen()),
    );
  }

  void _goAboutApp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutAppScreen()),
    );
  }

  void _goMyRequests() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AllRequestsOnMyItemsScreen()),
    );
  }

  void _goEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditeProfileScreen()),
    ).then((value) {
      if (value == true) _loadProfile();
    });
  }

  void _goContactUs() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ContactUsScreen()),
    );
  }

  void _signOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout_rounded, color: Colors.red, size: 40),
                ),
                const SizedBox(height: 16),
                const Text('تسجيل الخروج', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  'هل أنت متأكد من تسجيل الخروج؟',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.grey[200],
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('إلغاء', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('تسجيل الخروج', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirm != true) return;

    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInScreen()),
      (_) => false,
    );
  }
}
