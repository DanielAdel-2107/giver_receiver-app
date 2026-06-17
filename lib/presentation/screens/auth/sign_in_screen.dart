import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/supabase_services.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/presentation/screens/auth/sign_up_screen.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';
import 'package:giver_receiver/presentation/widgets/customTextFields.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _isLoading = false;
  bool _agreeTerms = false;
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final primaryColor = AppColors().primaryColor;

    return Scaffold(
      body: Stack(
        children: [
          // Background Image
          Positioned.fill(
            child: Image.asset(
              "assets/images/auth_bg.png",
              fit: BoxFit.cover,
            ),
          ),
          // Dark overlay to enhance text readability
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.25),
            ),
          ),
          // Centered Form Card
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: SizeConfig.width * 0.05,
                            vertical: SizeConfig.height * 0.02,
                          ),
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: SizeConfig.width * 0.06,
                                vertical: SizeConfig.height * 0.04,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    const SizedBox(height: 10),
                                    // Title
                                    const Text(
                                      'تسجيل الدخول',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D3142),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    // Subtitle
                                    Text(
                                      'اهلا بك في واهب ولا موهوب!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 30),
                                    // Phone Number Field
                                    CustomTextFormField(
                                      keyboardType: TextInputType.number,
                                      focusNode: phoneFocus,
                                      validator: phoneValidator,
                                      controller: phoneController,
                                      labelText: 'رقم الهاتف',
                                      hintText: '00000',
                                    ),
                                    const SizedBox(height: 16),
                                    // Password Field
                                    CustomTextFormField(
                                      focusNode: passFocus,
                                      validator: passwordValidator,
                                      controller: passController,
                                      labelText: 'كلمة المرور',
                                      hintText: 'test',
                                      isPassword: true,
                                    ),
                                    const SizedBox(height: 12),
                                    // Agree to Terms Checkbox
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: Checkbox(
                                            value: _agreeTerms,
                                            onChanged: (val) {
                                              setState(() => _agreeTerms = val!);
                                            },
                                            activeColor: primaryColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            visualDensity: VisualDensity.compact,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Expanded(
                                          child: Text(
                                            'بإنشائك حساباً، فهذا يعني أنك توافق على الشروط والأحكام وسياسة الخصوصية الخاصة بنا.',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: Colors.black87,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    // Forget Password Link
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton(
                                        onPressed: () {
                                          // Implement forget password action if needed
                                        },
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: Size.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          'نسيت كلمة المرور؟',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: primaryColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    // Sign In Button
                                    ElevatedButton(
                                      onPressed: () async {
                                        if (_isLoading) return;
                                        if (!_agreeTerms) {
                                          showAppDialog(context, const AppDialogData(
                                            message: 'يجب الموافقة على الشروط والأحكام',
                                            type: AppDialogType.warning,
                                          ));
                                          return;
                                        }
                                        if (_formKey.currentState!.validate()) {
                                          if (!mounted) return;
                                          setState(() => _isLoading = true);
                                          try {
                                            final phoneVal = phoneController.text.trim();
                                            final emailVal = phoneVal.contains('@') ? phoneVal : '$phoneVal@waheb.com';
                                            await SupabaseServices().signInUser(
                                              context: context,
                                              email: emailVal,
                                              password: passController.text,
                                            );
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            showAppDialog(context, AppDialogData(
                                              message: '❌ خطأ: $e',
                                              type: AppDialogType.error,
                                            ));
                                          } finally {
                                            if (!mounted) return;
                                            setState(() => _isLoading = false);
                                          }
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: primaryColor,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        elevation: 2,
                                      ),
                                      child: _isLoading
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2.5,
                                              ),
                                            )
                                          : const Text(
                                              'سجل الآن!',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                    ),
                                    const SizedBox(height: 24),
                                    // Footer Navigation
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'ليس لديك حساب؟ ',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            Navigator.pushReplacement(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => const SignUpScreen(),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            'إنشاء حساب',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: primaryColor,
                                              fontWeight: FontWeight.bold,
                                              decoration: TextDecoration.underline,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

