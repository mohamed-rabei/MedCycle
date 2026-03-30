import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // Hardcoded map for simplicity and speed, avoiding async loading issues for now
  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'app_title': 'MedCycle',
      'welcome': 'Welcome',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      'confirm_password': 'Confirm Password',
      'name': 'Full Name',
      'phone': 'Phone Number',
      'governorate': 'Governorate',
      'city': 'City',
      'address': 'Address',
      'create_account': 'Create Account',
      'already_have_account': 'Already have an account? Login',
      'dont_have_account': 'Don\'t have an account? Register',
      'forgot_password': 'Forgot Password?',
      'home': 'Home',
      'profile': 'Profile',
      'settings': 'Settings',
      'logout': 'Logout',
      'language': 'Language',
      'save_changes': 'Save Changes',
      'contact_us': 'Contact Us',
      'about_us': 'About Us',
      'requests': 'Requests',
      'create_request': 'Donate Medicines',
      'rewards': 'Rewards',
      'points': 'Points',
      'notifications': 'Notifications',
      'no_notifications': 'No notifications yet',
      'search': 'Search',
      'no_data': 'No data available',
      'error': 'Error occurred',
      'success': 'Success',
      'loading': 'Loading...',
      'splash_title': 'MedCycle',
      'splash_subtitle': 'Don\'t throw it away, donate it',
      'get_started': 'Get Started',
      'guest_login': 'Continue as Guest',
      'pharmacy_login': 'Pharmacy Login',
      'admin_login': 'Admin Login',
      'enter_email': 'Enter your email',
      'enter_password': 'Enter your password',
      'enter_name': 'Enter your full name',
      'enter_phone': 'Enter your phone number',
      'select_governorate': 'Select Governorate',
      'select_city': 'Select City',
      'required_field': 'This field is required',
      'invalid_email': 'Invalid email address',
      'password_too_short': 'Password must be at least 6 characters',
      'passwords_not_match': 'Passwords do not match',
      'login_success': 'Logged in successfully',
      'register_success': 'Account created successfully',
      'update_success': 'Profile updated successfully',
      'change_language': 'Change Language',
      'arabic': 'Arabic',
      'english': 'English',
      'my_points': 'My Points',
      'redeem': 'Redeem',
      'donate_now': 'Donate Now',
      'track_request': 'Track Request',
      'quantity': 'Quantity',
      'medicine_name': 'Medicine Name',
      'expiry_date': 'Expiry Date',
      'images': 'Images',
      'submit_request': 'Submit Request',
      'request_submitted': 'Request submitted successfully',
      'home_banner_title': 'Participate in protecting the environment',
      'home_banner_subtitle': 'Recycle your old medicine now',
      'basic_services': 'Basic Services',
      'create_request_subtitle': 'Donate your medicines easily',
      'track_request_subtitle': 'Track status of your requests',
      'rewards_subtitle': 'View balance and redeem',
      'about_us_subtitle': 'Know our mission',
      'contact_us_subtitle': 'We are here to help',
      'version': 'Version',
      'mission_title': 'Our Mission',
      'mission_content':
          'We aim to create an environmentally conscious community by providing easy and safe solutions for disposing of expired medicines, while motivating citizens to actively participate in protecting the environment.',
      'vision_title': 'Our Vision',
      'vision_content':
          'To be the first choice in Egypt for medicine recycling, contributing to building a more sustainable future for generations to come.',
      'features_title': 'App Features',
      'features_content':
          '• Medicine pickup from your home\n• Unique rewards system\n• Track your requests easily\n• Excellent customer service\n• Safe and reliable',
      'copyright': '© 2026 MedCycle. All rights reserved.',
      'tablets': 'Tablets',
      'injections': 'Injections',
      'liquids': 'Liquids',
      'syrup': 'Syrup',
      'creams': 'Creams / Ointments',
      'capsules': 'Capsules',
      'other': 'Other',
      'units_collected': 'Units Collected',
      'select_category': 'Select Category',
      'medicine_condition': 'Medicine Condition',
      'unused': 'Unused',
      'expired': 'Expired',
    },
    'ar': {
      'app_title': 'MedCycle',
      'welcome': 'مرحباً',
      'login': 'تسجيل الدخول',
      'register': 'إنشاء حساب',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'confirm_password': 'تأكيد كلمة المرور',
      'name': 'الاسم الكامل',
      'phone': 'رقم الهاتف',
      'governorate': 'المحافظة',
      'city': 'المدينة',
      'address': 'العنوان',
      'create_account': 'إنشاء حساب جديد',
      'already_have_account': 'لديك حساب بالفعل؟ سجل دخولك',
      'dont_have_account': 'ليس لديك حساب؟ أنشئ حساباً',
      'forgot_password': 'نسيت كلمة المرور؟',
      'home': 'الرئيسية',
      'profile': 'الملف الشخصي',
      'settings': 'الإعدادات',
      'logout': 'تسجيل الخروج',
      'language': 'اللغة',
      'save_changes': 'حفظ التغييرات',
      'contact_us': 'اتصل بنا',
      'about_us': 'من نحن',
      'requests': 'الطلبات',
      'create_request': 'تبرع بالأدوية',
      'rewards': 'المكافآت',
      'points': 'النقاط',
      'notifications': 'الإشعارات',
      'no_notifications': 'لا توجد تنبيهات حالياً',
      'search': 'بحث',
      'no_data': 'لا توجد بيانات',
      'error': 'حدث خطأ',
      'success': 'تم بنجاح',
      'loading': 'جاري التحميل...',
      'splash_title': 'MedCycle',
      'splash_subtitle': 'مترميهوش .. اتبرع بيه',
      'get_started': 'ابدأ الآن',
      'guest_login': 'تصفح كزائر',
      'pharmacy_login': 'دخول الصيدليات',
      'admin_login': 'دخول المسؤولين',
      'enter_email': 'أدخل البريد الإلكتروني',
      'enter_password': 'أدخل كلمة المرور',
      'enter_name': 'أدخل الاسم الرباعي',
      'enter_phone': 'أدخل رقم الهاتف',
      'select_governorate': 'اختر المحافظة',
      'select_city': 'اختر المدينة',
      'required_field': 'هذا الحقل مطلوب',
      'invalid_email': 'البريد الإلكتروني غير صحيح',
      'password_too_short': 'كلمة المرور يجب أن تكون 6 أحرف على الأقل',
      'passwords_not_match': 'كلمتي المرور غير متطابقتين',
      'login_success': 'تم تسجيل الدخول بنجاح',
      'register_success': 'تم إنشاء الحساب بنجاح',
      'update_success': 'تم تحديث البيانات بنجاح',
      'change_language': 'تغيير اللغة',
      'arabic': 'العربية',
      'english': 'English',
      'my_points': 'نقاطي',
      'redeem': 'استبدال',
      'donate_now': 'تبرع الآن',
      'track_request': 'تتبع الطلب',
      'quantity': 'الكمية',
      'medicine_name': 'اسم الدواء',
      'expiry_date': 'تاريخ الانتهاء',
      'images': 'الصور',
      'submit_request': 'إرسال الطلب',
      'request_submitted': 'تم إرسال الطلب بنجاح',
      'home_banner_title': 'شارك في حماية البيئة',
      'home_banner_subtitle': 'دور بريحة دوائك القديم الآن',
      'basic_services': 'الخدمات الأساسية',
      'create_request_subtitle': 'تبرع بأدويتك بسهولة',
      'track_request_subtitle': 'تتبع حالة طلباتك',
      'rewards_subtitle': 'استعرض رصيدك واستبدل النقاط',
      'about_us_subtitle': 'تعرف على رسالتنا',
      'contact_us_subtitle': 'نحن هنا للمساعدة',
      'version': 'الإصدار',
      'mission_title': 'رسالتنا',
      'mission_content':
          'نسعى لخلق مجتمع واعٍ بيئياً من خلال توفير حلول سهلة وآمنة للتخلص من الأدوية المنتهية الصلاحية، مع تحفيز المواطنين على المشاركة الفعالة في حماية البيئة.',
      'vision_title': 'رؤيتنا',
      'vision_content':
          'أن نكون الخيار الأول في مصر لإعادة تدوير الأدوية، والمساهمة في بناء مستقبل أكثر استدامة للأجيال القادمة.',
      'features_title': 'مميزات التطبيق',
      'features_content':
          '• استلام الأدوية من منزلك\n• نظام مكافآت مميز\n• تتبع طلباتك بسهولة\n• خدمة عملاء متميزة\n• آمن وموثوق',
      'copyright': '© 2026 MedCycle. جميع الحقوق محفوظة.',
      'tablets': 'أقراص',
      'injections': 'حقن',
      'liquids': 'سوائل',
      'syrup': 'شراب',
      'creams': 'كريم / مرهم',
      'capsules': 'كبسولات',
      'other': 'أخرى',
      'units_collected': 'عدد الوحدات',
      'select_category': 'اختر التصنيف',
      'medicine_condition': 'حالة الدواء',
      'unused': 'غير مستخدم',
      'expired': 'منتهي الصلاحية',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
