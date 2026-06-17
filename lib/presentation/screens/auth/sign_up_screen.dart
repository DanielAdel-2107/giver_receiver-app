import 'dart:io';
import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/colors_app.dart';
import 'package:giver_receiver/logic/services/sign_up_services/save_profile_user_data.dart';
import 'package:giver_receiver/logic/services/supabase_services.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/logic/services/sized_config.dart';
import 'package:giver_receiver/presentation/screens/auth/sign_in_screen.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';
import 'package:giver_receiver/presentation/widgets/customTextFields.dart';
import 'package:image_picker/image_picker.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  bool _isLoading = false;
  bool _agreeTerms = false;
  final _formKey = GlobalKey<FormState>();
  final saveUserData = SaveProfileUserData();
  File? _selectedImage;
  final _picker = ImagePicker();

  // Custom controllers for redesigned form fields
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _confirmPassController = TextEditingController();

  final _firstNameFocus = FocusNode();
  final _lastNameFocus = FocusNode();
  final _nationalIdFocus = FocusNode();
  final _confirmPassFocus = FocusNode();

  String _signUpRole = 'Donor'; // Default to "واهب" (Donor)

  @override
  void initState() {
    super.initState();
    // Initialize role based on global variable if set
    if (userRole == 'Recipient') {
      _signUpRole = 'Recipient';
    } else if (userRole == 'Admin') {
      _signUpRole = 'Admin';
    } else {
      _signUpRole = 'Donor';
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _nationalIdController.dispose();
    _confirmPassController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _nationalIdFocus.dispose();
    _confirmPassFocus.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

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
          // Overlay tint
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.25),
            ),
          ),
          // Form Card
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
                                vertical: SizeConfig.height * 0.03,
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
                                    // Profile Image Picker Styled Cleanly
                                    Center(
                                      child: Stack(
                                        children: [
                                          GestureDetector(
                                            onTap: () => pickImage(),
                                            child: CircleAvatar(
                                              backgroundColor: Colors.grey[200],
                                              foregroundColor: primaryColor,
                                              radius: 50,
                                              backgroundImage: _selectedImage != null
                                                  ? FileImage(_selectedImage!)
                                                  : null,
                                              child: _selectedImage == null
                                                  ? Icon(Icons.camera_alt, size: 28, color: Colors.grey[600])
                                                  : null,
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: primaryColor,
                                                shape: BoxShape.circle,
                                                border: Border.all(color: Colors.white, width: 2),
                                              ),
                                              child: const Icon(
                                                Icons.edit,
                                                size: 14,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    // Title
                                    const Text(
                                      'إنشاء حساب جديد',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2D3142),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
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
                                    const SizedBox(height: 24),
                                    // First Name & Last Name in Row (side-by-side)
                                    Row(
                                      children: [
                                        Expanded(
                                          child: CustomTextFormField(
                                            focusNode: _firstNameFocus,
                                            validator: (val) {
                                              if (val == null || val.isEmpty) {
                                                return 'الرجاء إدخال الاسم';
                                              }
                                              return null;
                                            },
                                            controller: _firstNameController,
                                            labelText: 'الاسم',
                                            hintText: 'اكتب بالعربيه.',
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: CustomTextFormField(
                                            focusNode: _lastNameFocus,
                                            validator: (val) {
                                              if (val == null || val.isEmpty) {
                                                return 'الرجاء إدخال اسم العائلة';
                                              }
                                              return null;
                                            },
                                            controller: _lastNameController,
                                            labelText: 'اسم العائلة',
                                            hintText: 'اكتب بالعربيه.',
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Phone Number Field
                                    CustomTextFormField(
                                      keyboardType: TextInputType.number,
                                      focusNode: phoneFocus,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'الرجاء إدخال رقم الهاتف';
                                        }
                                        if (!RegExp(r'^[0-9]{11}$').hasMatch(val)) {
                                          return 'رقم الهاتف يجب أن يتكون من 11 رقماً';
                                        }
                                        return null;
                                      },
                                      controller: phoneController,
                                      labelText: 'رقم الهاتف',
                                      hintText: 'ادخل رقم الهاتف',
                                    ),
                                    const SizedBox(height: 12),
                                    // National ID Field
                                    CustomTextFormField(
                                      keyboardType: TextInputType.number,
                                      focusNode: _nationalIdFocus,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'الرجاء إدخال الرقم القومي';
                                        }
                                        if (!RegExp(r'^[0-9]{14}$').hasMatch(val)) {
                                          return 'الرقم القومي يجب أن يتكون من 14 رقماً';
                                        }
                                        return null;
                                      },
                                      controller: _nationalIdController,
                                      labelText: 'الرقم القومي',
                                      hintText: 'ادخل رقمك القومي',
                                    ),
                                    const SizedBox(height: 12),
                                    // Account Type (نوع الحساب) Radio Buttons
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'نوع الحساب',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: primaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                                          children: [
                                            _buildRoleRadio('Donor', 'واهب', primaryColor),
                                            _buildRoleRadio('Recipient', 'موهوب', primaryColor),
                                            _buildRoleRadio('Admin', 'مسؤول', primaryColor),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    // Password Field
                                    CustomTextFormField(
                                      focusNode: passFocus,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'الرجاء إدخال كلمة المرور';
                                        }
                                        if (val.length < 6) {
                                          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                                        }
                                        return null;
                                      },
                                      controller: passController,
                                      labelText: 'كلمة المرور',
                                      hintText: 'ادخل كلمة المرور..',
                                      isPassword: true,
                                    ),
                                    const SizedBox(height: 12),
                                    // Confirm Password Field
                                    CustomTextFormField(
                                      focusNode: _confirmPassFocus,
                                      validator: (val) {
                                        if (val == null || val.isEmpty) {
                                          return 'الرجاء تأكيد كلمة المرور';
                                        }
                                        if (val != passController.text) {
                                          return 'كلمة المرور غير متطابقة';
                                        }
                                        return null;
                                      },
                                      controller: _confirmPassController,
                                      labelText: 'كرر كلمة المرور',
                                      hintText: 'ادخل كلمة المرور مره اخرى..',
                                      isPassword: true,
                                    ),
                                    const SizedBox(height: 16),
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
                                    const SizedBox(height: 24),
                                    // Sign Up Button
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
                                            // Format username and fullname from side-by-side inputs
                                            fullNameController.text =
                                                '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';
                                            userNameController.text = _firstNameController.text.trim();
                                            
                                            // Mock Email generation or use phone number as dummy email for Supabase signUp
                                            final fakeEmail = '${phoneController.text.trim()}@waheb.com';
                                            emailController.text = fakeEmail;

                                            final authResponse = await SupabaseServices().signUp(
                                              context,
                                              fakeEmail,
                                              passController.text.trim(),
                                            );

                                            final user = authResponse.user;
                                            if (!context.mounted) return;

                                            if (user != null) {
                                              userRole = _signUpRole; // Set global user role

                                              await saveUserData.saveUserData(
                                                context: context,
                                                formKey: _formKey,
                                                id: user.id,
                                                username: userNameController.text.trim(),
                                                email: emailController.text.trim(),
                                                fullName: fullNameController.text.trim(),
                                                phone: phoneController.text.trim(),
                                                imageFile: _selectedImage,
                                                role: _signUpRole,
                                              );

                                              Navigator.pushReplacement(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => const SignInScreen(),
                                                ),
                                              );
                                            }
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
                                          'لديك حساب بالفعل؟ ',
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
                                                builder: (context) => const SignInScreen(),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            'تسجيل الدخول',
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

  Widget _buildRoleRadio(String roleValue, String label, Color primaryColor) {
    bool isSelected = _signUpRole == roleValue;
    return GestureDetector(
      onTap: () {
        setState(() {
          _signUpRole = roleValue;
        });
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? primaryColor : Colors.grey[400]!,
                width: 2,
              ),
            ),
            padding: const EdgeInsets.all(3),
            child: isSelected
                ? Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: primaryColor,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.black87 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

