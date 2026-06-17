import 'dart:io';

import 'package:flutter/material.dart';
import 'package:giver_receiver/presentation/widgets/Donor/bottom_navigation_bar_donor.dart';
import 'package:giver_receiver/presentation/widgets/Recipient/bottom_navigation_bar_recipient.dart';
import 'package:giver_receiver/presentation/widgets/on_boarding/on_boarding_models.dart';
import 'package:image_picker/image_picker.dart';

//////////////////////////////////////////////////////////////
///////            List of onboarding steps            ///////
//////////////////////////////////////////////////////////////
List<OnBoardingScreenWidget> steps = [
  OnBoardingScreenWidget(
    title: 'مرحباً بك في "واهب وموهوب له"',
    body:
        'شارك الأشياء التي لم تعد بحاجة إليها مع الآخرين بأمان وخصوصية.',
    image: "assets/lottie/Gift premium animation.json",
  ),

  OnBoardingScreenWidget(
    title: "تبرع بما لديك",
    body:
        "أنشئ منشوراً لأي شيء تريد التبرع به، ودع الآخرين يشاهدونه دون الكشف عن هويتك.",
    image: "assets/lottie/Invite Friends or Share with Friends.json",
  ),

  OnBoardingScreenWidget(
    title: "احصل على ما تحتاج",
    body:
        "إذا كان شخص ما مهتماً بما تشاركه، يمكنه التواصل مع المسؤول لاستلامه - دون الكشف عن الهوية.",
    image: "assets/lottie/Let's chat!.json",
  ),

  OnBoardingScreenWidget(
    title: "ابقَ آمناً وخاصاً",
    body:
        "هويتك محمية بالكامل. شارك واستلم الأشياء بثقة تامة.",
    image: "assets/lottie/Data Protection.json",
  ),
];

//////////////////////////////////////////////////////////////
/////         TextEditingController variables          ///////
//////////////////////////////////////////////////////////////
final PageController pageController = PageController();
final TextEditingController emailController = TextEditingController();
final TextEditingController passController = TextEditingController();
final TextEditingController fullNameController = TextEditingController();
final TextEditingController phoneController = TextEditingController();
final TextEditingController userNameController = TextEditingController();
final TextEditingController addItemsTitle = TextEditingController();
final TextEditingController addItemsDescription = TextEditingController();
final TextEditingController addItemsQuantity = TextEditingController();
final PageController pageControllerImages = PageController();
late PageController pageControllerImagesItems;
late PageController pageControllerImagesMyItems;
final TextEditingController editeProfileName = TextEditingController();
final TextEditingController editProfileEmail = TextEditingController();
final TextEditingController editProfilePhone = TextEditingController();
final TextEditingController editProfileGovernorate = TextEditingController();
final TextEditingController itemScreenSearch = TextEditingController();
final TextEditingController myItemScreenSearch = TextEditingController();
final TextEditingController saveScreenSearch = TextEditingController();
final TextEditingController reasonController = TextEditingController();
final TextEditingController requestScreenSearch = TextEditingController();

//////////////////////////////////////////////////////////////
//////////////         FocusNode            //////////////////
//////////////////////////////////////////////////////////////
final FocusNode emailFocus = FocusNode();
final FocusNode passFocus = FocusNode();
final FocusNode fullNameFocus = FocusNode();
final FocusNode phoneFocus = FocusNode();
final FocusNode userNameControllerFocus = FocusNode();
final FocusNode addItemsTitleFocus = FocusNode();
final FocusNode addItemsDescriptionFocus = FocusNode();
final FocusNode addItemsQuantityFocus = FocusNode();
final FocusNode editProfileNameFocus = FocusNode();
final FocusNode editProfileEmailFocus = FocusNode();
final FocusNode editProfilePhoneFocus = FocusNode();
final FocusNode itemScreenSearchFocus = FocusNode();

//////////////////////////////////////////////////////////////
//////////////         validator            //////////////////
//////////////////////////////////////////////////////////////
String? emailValidator(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال البريد الإلكتروني';
  }

  // Regex للتحقق من صيغة الإيميل
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!emailRegex.hasMatch(value)) {
    return 'الرجاء إدخال بريد إلكتروني صالح';
  }

  return null;
}

///////////////////////////////////////////////////////////////////
String? passwordValidator(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال كلمة المرور';
  }
  if (value.length < 6) {
    return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
  }
  if (!RegExp(r'[0-9]').hasMatch(value)) {
    return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
  }
  return null;
}

////////////////////////////////////////////////////////////
String? addChildNameValidator(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال الاسم';
  }
  if (value.length < 3) {
    return 'الاسم يجب أن يكون 3 أحرف على الأقل';
  }
  return null;
}

/////////////////////////////////////////////////////////////
String? phoneValidator(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء إدخال رقم الهاتف';
  }
  // رقم الهاتف يجب أن يكون من 10 أرقام
  if (!RegExp(r'^[0-9]{11}$').hasMatch(value)) {
    return 'الرجاء إدخال رقم هاتف صحيح مكون من 11 رقم';
  }
  return null;
}

///////////////////////////////////////////////////////////////
String? validated(String? value) {
  if (value == null || value.isEmpty) {
    return 'الرجاء ملء هذا الحقل';
  }
  return null;
}

//////////////////////////////////////////////////////////////
///////////    ////////////       تحديد الوقت viewDoctorData
//////////////////////////////////////////////////////////////
String formatTime(String? dateTimeString) {
  if (dateTimeString == null) return '';

  final dateTime = DateTime.parse(dateTimeString).toUtc();
  final now = DateTime.now().toUtc(); // ✅ مقارنة بنفس التوقيت
  final difference = now.difference(dateTime);

  if (difference.inMinutes <= 0) {
    return 'الآن';
  } else if (difference.inMinutes < 60) {
    return 'منذ ${difference.inMinutes} دقيقة';
  } else if (difference.inHours < 24) {
    final hours = (difference.inMinutes / 60).floor();
    return 'منذ $hours ساعة';
  } else {
    return 'منذ ${difference.inDays} يوم';
  }
}

//////////////////////////////////////////////////////////////
/////             select doctor or parent              ///////
//////////////////////////////////////////////////////////////
String userRole = '';

void onSignUpSuccess(BuildContext context) {
  if (userRole == 'Donor') {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainBottomNavDonor()),
    );
    print(userRole);
  } else {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainBottomNavRecipient()),
    );
  }
}

//////////////////////////////////////////////////////////////
/////              select image variables              ///////
//////////////////////////////////////////////////////////////
final ImagePicker picker = ImagePicker();
File? selectedImage;
