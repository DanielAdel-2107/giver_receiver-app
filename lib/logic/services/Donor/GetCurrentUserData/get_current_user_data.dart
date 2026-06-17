import 'dart:io';

import 'package:flutter/material.dart';
import 'package:giver_receiver/logic/services/variables_app.dart';
import 'package:giver_receiver/presentation/widgets/app_dialog/app_dialog.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CurrentUserData {
  final supabase = Supabase.instance.client;
  Future<Map<String, dynamic>?> getCurrentUserData() async {
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    final response = await supabase
        .from('users')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }

  ///////////////////////////////////////////////////////
  Future<void> updateProfile(BuildContext context) async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    String? imageUrl;

    // لو المستخدم اختر صورة
    if (selectedImage != null) {
      imageUrl = await uploadProfileImage(selectedImage!, user.id);
    }

    final updates = {
      'full_name': editeProfileName.text.trim(),
      'email': editProfileEmail.text.trim(),
      'phone_number': editProfilePhone.text.trim(),
      'governorate': editProfileGovernorate.text.trim(),
      if (imageUrl != null) 'image': imageUrl,
    };

    final response = await supabase
        .from('users')
        .update(updates)
        .eq('id', user.id);

    print(response);

    if (context.mounted) {
      await showAppDialog(context, const AppDialogData(
        message: '✅ تم تحديث الملف الشخصي بنجاح',
        type: AppDialogType.success,
      ));
    }
  }

  // Future<void> updateProfile(BuildContext context) async {
  //   final user = supabase.auth.currentUser;
  //   if (user == null) return;

  //   final updates = {
  //     'full_name': editeProfileName.text.trim(),
  //     'email': editProfileEmail.text.trim(),
  //     'phone_number': editProfilePhone.text.trim(),
  //     'image': selectedImage,
  //   };

  //   final response = await supabase
  //       .from('users')
  //       .update(updates)
  //       .eq('id', user.id);

  //   print(response); // Debug

  //   if (context.mounted) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('✅ Profile updated successfully')),
  //     );
  //   }
  // }

  //////////////////////////////////////////////////////////////////
  Future<String?> uploadProfileImage(File file, String userId) async {
    final fileName = 'profile_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    try {
      await supabase.storage
          .from('update_profile_images') // اسم الباكيت
          .upload(fileName, file, fileOptions: const FileOptions(upsert: true));

      return supabase.storage
          .from('update_profile_images')
          .getPublicUrl(fileName);
    } catch (e) {
      print("Image Upload Error: $e");
      return null;
    }
  }

  ////////////////////////////////////////////////////////////////////////////////
  Future<int> getCurrentDonationsCount() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;

    final response = await Supabase.instance.client
        .from('user_items')
        .select('''
        id,
        requests!inner (
          status
        )
      ''')
        .eq('user_id', userId)
        .eq('requests.status', 'pending');

    // نعد العناصر بدون تكرار
    final uniqueItems = response.map((e) => e['id']).toSet();
    return uniqueItems.length;
  }

  ///////////////////////////////////////////////////////////////////////////////////
  Future<int> getPreviousDonationsCount() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;

    final response = await Supabase.instance.client
        .from('user_items')
        .select('''
        id,
        requests!inner (
          status
        )
      ''')
        .eq('user_id', userId)
        .neq('requests.status', 'pending');

    final uniqueItems = response.map((e) => e['id']).toSet();
    return uniqueItems.length;
  }

  // ─── Recipient: طلبات حالية (pending) ───────────────────
  Future<int> getCurrentRequestsCount() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;
    final response = await Supabase.instance.client
        .from('requests')
        .select('id')
        .eq('requester_id', userId)
        .eq('status', 'pending');
    return (response as List).length;
  }

  // ─── Recipient: طلبات سابقة (approve/reject/delivered) ─
  Future<int> getPreviousRequestsCount() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;
    final response = await Supabase.instance.client
        .from('requests')
        .select('id')
        .eq('requester_id', userId)
        .neq('status', 'pending');
    return (response as List).length;
  }

  // ─── Donor: كل الطلبات على جميع تبرعاته ─────────────────
  Future<List<Map<String, dynamic>>> getAllRequestsOnMyItems() async {
    final userId = Supabase.instance.client.auth.currentUser!.id;
    final response = await Supabase.instance.client
        .from('requests')
        .select('''
          id,
          reason,
          attachment_url,
          status,
          created_at,
          pickup_date,
          pickup_location,
          recipient_name,
          item:user_items!requests_item_id_fkey (
            id,
            title,
            images
          ),
          requester:users!requests_requester_id_fkey (
            id,
            full_name,
            image
          )
        ''')
        .eq('user_items.user_id', userId)
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }
}
