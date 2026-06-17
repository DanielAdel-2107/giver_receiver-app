import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/screens/auth/sign_up_screen.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseServices {
  //////////////////////////////////////////////////////////////
  /////////             Future of signup              //////////
  //////////////////////////////////////////////////////////////
  final supabase = Supabase.instance.client;

  Future<AuthResponse> signUp(
    BuildContext context,
    String email,
    String password,
  ) async {
    final response = await Supabase.instance.client.auth.signUp(
      email: email,
      password: password,
      // emailRedirectTo: 'autism://login-callback',
    );

    //if (!context.mounted) return;
    if (response.user != null) {
      print('Sign up successful');
    } else {
      print('Handle error');
    }
    return response;
  }

  ///////////////////////////////////////////////////////////////////
  Future<void> signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    final supabase = Supabase.instance.client;

    try {
      // محاولة تسجيل الدخول
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;

      // التأكد من وجود حساب
      final users = await supabase
          .from('users')
          .select()
          .eq('id', user!.id)
          .maybeSingle();

      if (users == null) {
        // الحساب مش موجود بجدول profiles
        showAppDialog(context, const AppDialogData(
          message: 'لا يوجد حساب مرتبط بهذا البريد',
          type: AppDialogType.warning,
        ));
        _showSignUpDialog(context);
        return;
      }

      // Set global userRole from database
      userRole = users['role'] ?? '';

      // ✅ نجاح تسجيل الدخول
      showAppDialog(context, const AppDialogData(
        message: 'تم تسجيل الدخول بنجاح',
        type: AppDialogType.success,
      ));
      onSignUpSuccess(context);
      // Navigator.pushReplacement(
      //   context,
      //   MaterialPageRoute(builder: (context) => UserItems()),
      // );
    } on AuthException catch (e) {
      // خطأ من Supabase
      showAppDialog(context, AppDialogData(
        message: e.message,
        type: AppDialogType.error,
      ));
      _showSignUpDialog(context);
    } catch (e) {
      // أي خطأ آخر
      showAppDialog(context, const AppDialogData(
        message: 'حدث خطأ غير متوقع',
        type: AppDialogType.error,
      ));
      print('❌ Error: $e');
    }
  }

  //////////////////////////////////////////////////////////////
  /////////           _showSignUpDialog               //////////
  //////////////////////////////////////////////////////////////
  void _showSignUpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text("الحساب غير موجود"),
          content: Text(
            "ليس لديك حساب بعد. هل تريد إنشاء حساب؟",
          ),
          actions: [
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(Colors.red),
              ),
              onPressed: () {
                Navigator.pop(ctx); // إغلاق الديالوج
              },
              child: Text("إلغاء", style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(Colors.green),
              ),
              onPressed: () {
                Navigator.pop(ctx); // إغلاق الديالوج
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SignUpScreen()),
                );
                emailController.clear();
                passController.clear();
              },
              child: Text("إنشاء حساب", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}
