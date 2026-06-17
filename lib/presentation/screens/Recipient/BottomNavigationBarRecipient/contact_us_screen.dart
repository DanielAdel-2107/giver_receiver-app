import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSent = false;
  bool _isSending = false;
  late AnimationController _checkAnim;

  @override
  void initState() {
    super.initState();
    _checkAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    _checkAnim.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSending = true);
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      _isSending = false;
      _isSent = true;
    });
    _checkAnim.forward();
  }

  void _reset() {
    _nameController.clear();
    _emailController.clear();
    _messageController.clear();
    _checkAnim.reset();
    setState(() => _isSent = false);
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final primary = AppColors().primaryColor;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(primary),
              _buildInfoCards(primary),
              _buildFormCard(primary),
              _buildFooter(primary),
            ],
          ),
        ),
      ),
    );
  }

  // ────────────────────── Header ──────────────────────
  Widget _buildHeader(Color primary) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        bottom: 32,
        right: 24,
        left: 24,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, primary.withOpacity(0.72)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (Navigator.canPop(context))
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Colors.white, size: 18),
                ),
              ),
            ),
          const SizedBox(height: 8),
          // Icon container
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white30, width: 1.5),
              ),
              child: const Icon(Icons.mail_outline_rounded,
                  color: Colors.white, size: 36),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'تواصل معنا',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'نحن هنا للإجابة على استفساراتك\nومساعدتك في أي وقت',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ────────────────────── Info Cards ──────────────────────
  Widget _buildInfoCards(Color primary) {
    final items = [
      {
        'icon': Icons.email_outlined,
        'label': 'البريد الإلكتروني',
        'value': 'wahebwlamawhoob@gmail.com',
      },
      {
        'icon': Icons.phone_outlined,
        'label': 'الهاتف',
        'value': '+20 100 000 0000',
      },
      {
        'icon': Icons.location_on_outlined,
        'label': 'الموقع',
        'value': 'مصر',
      },
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Row(
        children: items.map((item) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(item['icon'] as IconData,
                        color: primary, size: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['label'] as String,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['value'] as String,
                    style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ────────────────────── Form Card ──────────────────────
  Widget _buildFormCard(Color primary) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: _isSent ? _buildSuccessView(primary) : _buildForm(primary),
      ),
    );
  }

  // ────────────────────── Success View ──────────────────────
  Widget _buildSuccessView(Color primary) {
    return Column(
      children: [
        const SizedBox(height: 10),
        ScaleTransition(
          scale: CurvedAnimation(
            parent: _checkAnim,
            curve: Curves.elasticOut,
          ),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_circle_rounded,
                color: primary, size: 60),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'تم الإرسال بنجاح!',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'شكراً لتواصلك معنا.\nسنرد عليك في أقرب وقت ممكن.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey[600],
            height: 1.5,
          ),
        ),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: _reset,
          icon: Icon(Icons.refresh_rounded, color: primary),
          label: Text(
            'إرسال رسالة أخرى',
            style: TextStyle(color: primary, fontWeight: FontWeight.bold),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: primary),
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  // ────────────────────── Form ──────────────────────
  Widget _buildForm(Color primary) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'أرسل رسالتك',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'سيتم الرد عليك في أقرب وقت',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),

          // Name
          _buildLabel('الاسم', Icons.person_outline),
          const SizedBox(height: 8),
          _buildField(
            controller: _nameController,
            hint: 'اكتب اسمك هنا',
            primary: primary,
            validator: (v) =>
                v == null || v.isEmpty ? 'الاسم مطلوب' : null,
          ),
          const SizedBox(height: 16),

          // Email
          _buildLabel('البريد الإلكتروني', Icons.email_outlined),
          const SizedBox(height: 8),
          _buildField(
            controller: _emailController,
            hint: 'اكتب بريدك الإلكتروني',
            primary: primary,
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.isEmpty) return 'البريد مطلوب';
              if (!v.contains('@')) return 'بريد غير صالح';
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Message
          _buildLabel('الرسالة', Icons.message_outlined),
          const SizedBox(height: 8),
          _buildField(
            controller: _messageController,
            hint: 'اكتب رسالتك هنا...',
            primary: primary,
            maxLines: 5,
            validator: (v) =>
                v == null || v.isEmpty ? 'الرسالة مطلوبة' : null,
          ),
          const SizedBox(height: 28),

          // Send button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSending ? null : _sendMessage,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                elevation: 2,
                disabledBackgroundColor: primary.withOpacity(0.6),
              ),
              child: _isSending
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.send_rounded,
                            color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'إرسال',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.black54),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required Color primary,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      textDirection: TextDirection.rtl,
      cursorColor: primary,
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
      ),
    );
  }

  // ────────────────────── Footer ──────────────────────
  Widget _buildFooter(Color primary) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 24),
      decoration: BoxDecoration(color: primary),
      child: Column(
        children: [
          // App name
          const Text(
            'واهب ولا موهوب',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'منصة تربط بين المحتاجين والمتبرعين في بيئة آمنة وشفافة',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // Links row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFooterCol('تصفح بسهولة', ['عن واهب', 'التبرعات']),
              _buildFooterCol('تواصل معنا',
                  ['wahebwlamawhoob@gmail.com', '+20 100 000 0000']),
            ],
          ),
          const SizedBox(height: 24),

          // Social icons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildSocialBtn(Icons.facebook_rounded),
              const SizedBox(width: 12),
              _buildSocialBtn(Icons.chat_bubble_outline_rounded),
              const SizedBox(width: 12),
              _buildSocialBtn(Icons.alternate_email_rounded),
            ],
          ),
          const SizedBox(height: 24),
          Divider(color: Colors.white.withOpacity(0.2), thickness: 1),
          const SizedBox(height: 14),
          Text(
            'جميع الحقوق محفوظة © واهب ولا موهوب 2025',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterCol(String title, List<String> items) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                item,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.75),
                  fontSize: 11,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialBtn(IconData icon) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white30, width: 1),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }
}
