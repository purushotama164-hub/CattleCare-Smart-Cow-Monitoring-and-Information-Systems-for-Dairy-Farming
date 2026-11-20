import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppTranslations {
  static const String _prefKey = 'cattlecare_preferred_language';

  static final ValueNotifier<String> currentLocale = ValueNotifier<String>('en');

  static bool get isKannada => currentLocale.value == 'kn';

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLang = prefs.getString(_prefKey);
      if (savedLang == 'kn' || savedLang == 'en') {
        currentLocale.value = savedLang!;
      }
    } catch (_) {}
  }

  static Future<void> setLanguage(String langCode) async {
    if (langCode != 'en' && langCode != 'kn') return;
    currentLocale.value = langCode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, langCode);
    } catch (_) {}
  }

  static Future<void> toggleLanguage() async {
    final next = isKannada ? 'en' : 'kn';
    await setLanguage(next);
  }

  static String tr(String key) {
    final isKn = currentLocale.value == 'kn';
    if (isKn && _kannada.containsKey(key)) {
      return _kannada[key]!;
    }
    return _english[key] ?? key;
  }

  static final Map<String, String> _english = {
    // App
    'app_name': 'CattleCare',
    'app_subtitle': 'Smart Mother & Calf Dairy Information System',
    'language': 'Language',
    'kannada': 'ಕನ್ನಡ',
    'english': 'English',
    'lang_switched': 'Language switched to English',

    // Roles
    'role_veterinarian': 'Veterinary Doctor',
    'role_field_worker': 'Field Worker (Field Vet)',
    'role_farmer': 'Dairy Farmer',
    'role_insurance_agent': 'Insurance Officer',
    'role_dairy_person': 'Dairy Officer',
    'auto_detect_role': 'Auto-Detect Role from Unique ID',
    'select_role': 'Select Login Role',

    // Auth / Login
    'sign_in': 'Sign In',
    'login_title': 'Welcome Back',
    'login_subtitle': 'Access your dairy & cattle care portal',
    'user_id_label': 'User ID (Unique ID) or Email *',
    'user_id_hint': 'e.g. DRY-001, FRM-001, VET-001, FLD-001, INS-001',
    'user_id_helper': 'Type your User ID here (or your registered email)',
    'password_label': 'Password *',
    'password_hint': 'Enter your secure password',
    'quick_credentials_title': 'Quick Demo Credentials (Tap to fill):',
    'dont_have_account': "Don't have an account?",
    'register_farmer': 'Farmer Registration by Dairy',
    'login_loading': 'Signing in...',
    'login_success': 'Welcome back!',
    'login_failed': 'Login failed',
    'enter_user_id_error': 'Please enter your User ID or Email',
    'enter_password_error': 'Please enter your password',

    // Dashboard
    'namaste': 'Namaste',
    'live_herd_overview': 'Live Herd Overview',
    'total_herd': 'Total Herd',
    'active_cows': 'Active Cows',
    'vaccines_due': 'Vaccines Due',
    'pregnant': 'Pregnant',
    'in_treatment': 'In Treatment',
    'view_cattle': 'View\nCattle',
    'add_cow': 'Add\nCow',
    'add_farmer': 'Add\nFarmer',
    'scan_tag': 'Scan Tag',
    'dairy_member_directory': 'Dairy Member Directory',
    'dairy_directory_sub': 'View registered users count & edit farmer details',
    'view_users': 'View Users',
    'scheduled_reminders': 'Scheduled Reminders & Alerts',
    'confirm_pregnancy_window': 'Confirm Pregnancy (70–85 Days Window)',
    'quick_tag_lookup': 'Quick Tag Lookup',
    'enter_tag_to_search': 'Enter Ear-Tag ID (e.g. CC-001):',
    'search': 'Search',
    'cancel': 'Cancel',
    'logout': 'Logout',
    'refresh': 'Refresh',

    // Cattle List & Details
    'cattle_herd_title': 'Dairy Cattle Herd',
    'all': 'All',
    'active': 'Active',
    'quarantined': 'Quarantined',
    'sold': 'Sold',
    'deceased': 'Deceased',
    'ear_tag': 'EAR-TAG',
    'breed': 'Breed',
    'gender': 'Gender',
    'female': 'FEMALE',
    'male': 'MALE',
    'status': 'Status',
    'valuation_amount': 'Valuable Amount (Dairy)',
    'not_valued_yet': 'Not Valued Yet',
    'date_of_birth': 'Date of Birth',
    'shed_stall': 'Shed / Stall',
    'notes': 'Notes',
    'edit_valuation': 'Edit / Valuation',
    'edit_profile': 'Edit Profile',
    'sell_cow': 'Sell Cow',
    'digital_health_cert': 'Health Certificate',
    'ear_tag_qr': 'Ear-Tag QR Code',

    // Ear Tag Replacement
    'replace_ear_tag': 'Replace Ear Tag',
    'change_tag': 'Change Tag',
    'tag_replacement_history': 'Ear Tag Replacement History',
    'original_ear_tag_notice': 'Original Ear Tag. No prior replacements recorded.',
    'current_ear_tag_active': 'Current Ear-Tag ID (Active)',
    'new_ear_tag_label': 'New Ear-Tag ID *',
    'new_ear_tag_hint': 'e.g. CC-TAG-882',
    'reason_replacement_label': 'Reason for Replacement *',
    'reason_damaged': 'Damaged / Broken',
    'reason_outdated': 'Outdated / Illegible',
    'reason_lost': 'Lost / Fell Off',
    'reason_infection': 'Ear Infection / Defective',
    'reason_other': 'Other',
    'remarks_optional': 'Notes / Remarks (Optional)',
    'remarks_hint': 'e.g. Tag snapped during cattle transport',
    'save_update_tag': 'Save & Update Tag',
    'tag_replaced_success': 'Ear tag replaced successfully!',
    'tag_must_be_different': 'Must be different from current tag',
    'enter_new_tag_error': 'Please enter new Ear-Tag ID',

    // Tabs
    'tab_overview': 'Overview',
    'tab_health': 'Health',
    'tab_vaccines': 'Vaccines',
    'tab_breeding': 'Breeding',
    'tab_insurance': 'Insurance',
  };

  static final Map<String, String> _kannada = {
    // App
    'app_name': 'ಕ್ಯಾಟಲ್‌ಕೇರ್',
    'app_subtitle': 'ಸ್ಮಾರ್ಟ್ ಹಸು ಮತ್ತು ಕರು ಡೈರಿ ಮಾಹಿತಿ ವ್ಯವಸ್ಥೆ',
    'language': 'ಭಾಷೆ',
    'kannada': 'ಕನ್ನಡ',
    'english': 'English',
    'lang_switched': 'ಭಾಷೆಯನ್ನು ಕನ್ನಡಕ್ಕೆ ಬದಲಾಯಿಸಲಾಗಿದೆ',

    // Roles
    'role_veterinarian': 'ಪಶು ವೈದ್ಯರು',
    'role_field_worker': 'ಕ್ಷೇತ್ರ ಸಿಬ್ಬಂದಿ (ಫೀಲ್ಡ್ ವೆಟ್)',
    'role_farmer': 'ಹೈನುಗಾರ ರೈತ',
    'role_insurance_agent': 'ವಿಮಾ ಅಧಿಕಾರಿ',
    'role_dairy_person': 'ಡೈರಿ ಅಧಿಕಾರಿ / ಸಿಬ್ಬಂದಿ',
    'auto_detect_role': 'ಯೂನಿಕ್ ಐಡಿಯಿಂದ ಪಾತ್ರವನ್ನು ಸ್ವಯಂ-ಗುರುತಿಸಿ',
    'select_role': 'ಲಾಗಿನ್ ಪಾತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ',

    // Auth / Login
    'sign_in': 'ಲಾಗಿನ್ ಮಾಡಿ',
    'login_title': 'ಸ್ವಾಗತ',
    'login_subtitle': 'ನಿಮ್ಮ ಡೈರಿ ಮತ್ತು ಹಸುಗಳ ಖಾತೆಗೆ ಲಾಗಿನ್ ಮಾಡಿ',
    'user_id_label': 'ಬಳಕೆದಾರರ ಐಡಿ (ಯೂನಿಕ್ ಐಡಿ) ಅಥವಾ ಇಮೇಲ್ *',
    'user_id_hint': 'ಉದಾ: DRY-001, FRM-001, VET-001, FLD-001, INS-001',
    'user_id_helper': 'ನಿಮ್ಮ ಯೂಸರ್ ಐಡಿ (ಅಥವಾ ನೋಂದಾಯಿತ ಇಮೇಲ್) ನಮೂದಿಸಿ',
    'password_label': 'ಪಾಸ್‌ವರ್ಡ್ *',
    'password_hint': 'ನಿಮ್ಮ ಸುರಕ್ಷಿತ ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ',
    'quick_credentials_title': 'ತ್ವರಿತ ಡೆಮೊ ಲಾಗಿನ್ ವಿವರಗಳು (ತುಂಬಲು ಒತ್ತಿ):',
    'dont_have_account': 'ಖಾತೆ ಇಲ್ಲವೇ?',
    'register_farmer': 'ಡೈರಿ ಮೂಲಕ ರೈತರ ನೋಂದಣಿ',
    'login_loading': 'ಲಾಗಿನ್ ಆಗುತ್ತಿದೆ...',
    'login_success': 'ಯಶಸ್ವಿಯಾಗಿ ಲಾಗಿನ್ ಆಗಿದೆ!',
    'login_failed': 'ಲಾಗಿನ್ ವಿಫಲವಾಗಿದೆ',
    'enter_user_id_error': 'ದಯವಿಟ್ಟು ಯೂಸರ್ ಐಡಿ ಅಥವಾ ಇಮೇಲ್ ನಮೂದಿಸಿ',
    'enter_password_error': 'ದಯವಿಟ್ಟು ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ',

    // Dashboard
    'namaste': 'ನಮಸ್ಕಾರ',
    'live_herd_overview': 'ಹಸುಗಳ ನೈಜ ಮಾಹಿತಿ',
    'total_herd': 'ಒಟ್ಟು ಹಸುಗಳು',
    'active_cows': 'ಸಕ್ರಿಯ ಹಸುಗಳು',
    'vaccines_due': 'ಬಾಕಿ ಲಸಿಕೆಗಳು',
    'pregnant': 'ಗರ್ಭ ಧರಿಸಿದವು',
    'in_treatment': 'ಚಿಕಿತ್ಸೆಯಲ್ಲಿವೆ',
    'view_cattle': 'ಹಸುಗಳ\nಪಟ್ಟಿ',
    'add_cow': 'ಹೊಸ ಹಸು\nಸೇರಿಸಿ',
    'add_farmer': 'ರೈತರ\nನೋಂದಣಿ',
    'scan_tag': 'ಟ್ಯಾಗ್ ಸ್ಕ್ಯಾನ್',
    'dairy_member_directory': 'ಡೈರಿ ಸದಸ್ಯರ ಡೈರೆಕ್ಟರಿ',
    'dairy_directory_sub': 'ನೋಂದಾಯಿತ ಬಳಕೆದಾರರ ವಿವರ ಮತ್ತು ರೈತರ ಮಾಹಿತಿ ಬದಲಾವಣೆ',
    'view_users': 'ಬಳಕೆದಾರರನ್ನು ವೀಕ್ಷಿಸಿ',
    'scheduled_reminders': 'ಮುನ್ನೆಚ್ಚರಿಕೆ ಮತ್ತು ಜ್ಞಾಪನೆಗಳು',
    'confirm_pregnancy_window': 'ಗರ್ಭಧಾರಣೆ ದೃಢೀಕರಣ (70–85 ದಿನಗಳ ಅವಧಿ)',
    'quick_tag_lookup': 'ತ್ವರಿತ ಟ್ಯಾಗ್ ಹುಡುಕಾಟ',
    'enter_tag_to_search': 'ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ ನಮೂದಿಸಿ (ಉದಾ: CC-001):',
    'search': 'ಹುಡುಕಿ',
    'cancel': 'ರದ್ದುಮಾಡಿ',
    'logout': 'ಲಾಗ್ ಔಟ್',
    'refresh': 'ನವೀಕರಿಸಿ',

    // Cattle List & Details
    'cattle_herd_title': 'ಹೈನು ಹಸುಗಳ ಪಟ್ಟಿ',
    'all': 'ಎಲ್ಲವೂ',
    'active': 'ಸಕ್ರಿಯ',
    'quarantined': 'ಪ್ರತ್ಯೇಕಿಸಲಾಗಿದೆ',
    'sold': 'ಮಾರಾಟವಾಗಿದೆ',
    'deceased': 'ಮೃತಪಟ್ಟಿದೆ',
    'ear_tag': 'ಕಿವಿ ಟ್ಯಾಗ್',
    'breed': 'ತಳಿ',
    'gender': 'ಲಿಂಗ',
    'female': 'ಹೆಣ್ಣು',
    'male': 'ಗಂಡು',
    'status': 'ಸ್ಥಿತಿ',
    'valuation_amount': 'ಅಂದಾಜು ಮೌಲ್ಯ (ಡೈರಿ ನಿಗದಿ)',
    'not_valued_yet': 'ಇನ್ನೂ ಮೌಲ್ಯಮಾಪನ ಮಾಡಿಲ್ಲ',
    'date_of_birth': 'ಜನನ ದಿನಾಂಕ',
    'shed_stall': 'ಕೊಟ್ಟಿಗೆ / ಶೆಡ್',
    'notes': 'ಟಿಪ್ಪಣಿಗಳು',
    'edit_valuation': 'ಬದಲಾವಣೆ / ಮೌಲ್ಯಮಾಪನ',
    'edit_profile': 'ಮಾಹಿತಿ ಬದಲಾವಣೆ',
    'sell_cow': 'ಹಸು ಮಾರಾಟ',
    'digital_health_cert': 'ಆರೋಗ್ಯ ಪ್ರಮಾಣಪತ್ರ',
    'ear_tag_qr': 'ಕಿವಿ ಟ್ಯಾಗ್ ಕ್ಯೂಆರ್ ಕೋಡ್',

    // Ear Tag Replacement
    'replace_ear_tag': 'ಕಿವಿ ಟ್ಯಾಗ್ ಬದಲಾಯಿಸಿ',
    'change_tag': 'ಟ್ಯಾಗ್ ಬದಲಾವಣೆ',
    'tag_replacement_history': 'ಕಿವಿ ಟ್ಯಾಗ್ ಬದಲಾವಣೆ ಇತಿಹಾಸ',
    'original_ear_tag_notice': 'ಇದು ಮೊದಲಿನ ಮೂಲ ಕಿವಿ ಟ್ಯಾಗ್. ಯಾವುದೇ ಬದಲಾವಣೆ ಆಗಿಲ್ಲ.',
    'current_ear_tag_active': 'ಪ್ರಸ್ತುತ ಸಕ್ರಿಯ ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ',
    'new_ear_tag_label': 'ಹೊಸ ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ *',
    'new_ear_tag_hint': 'ಉದಾ: CC-TAG-882',
    'reason_replacement_label': 'ಬದಲಾವಣೆಗೆ ಕಾರಣ *',
    'reason_damaged': 'ಮುರಿದಿದೆ / ಹಾನಿಯಾಗಿದೆ',
    'reason_outdated': 'ಹಳೆಯದಾಗಿದೆ / ಅಸ್ಪಷ್ಟವಾಗಿದೆ',
    'reason_lost': 'ಕಳೆದುಹೋಗಿದೆ / ಬಿದ್ದಿದೆ',
    'reason_infection': 'ಕಿವಿ ಸೋಂಕು / ದೋಷಪೂರಿತ',
    'reason_other': 'ಇತರೆ ಕಾರಣ',
    'remarks_optional': 'ಹೆಚ್ಚುವರಿ ಟಿಪ್ಪಣಿಗಳು (ಐಚ್ಛಿಕ)',
    'remarks_hint': 'ಉದಾ: ಸಾಗಣೆ ವೇಳೆ ಟ್ಯಾಗ್ ತುಂಡಾಗಿದೆ',
    'save_update_tag': 'ಉಳಿಸಿ ಮತ್ತು ಟ್ಯಾಗ್ ನವೀಕರಿಸಿ',
    'tag_replaced_success': 'ಕಿವಿ ಟ್ಯಾಗ್ ಯಶಸ್ವಿಯಾಗಿ ಬದಲಾಯಿಸಲಾಗಿದೆ!',
    'tag_must_be_different': 'ಪ್ರಸ್ತುತ ಟ್ಯಾಗ್‌ಗಿಂತ ಭಿನ್ನವಾಗಿರಬೇಕು',
    'enter_new_tag_error': 'ದಯವಿಟ್ಟು ಹೊಸ ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ ನಮೂದಿಸಿ',

    // Tabs
    'tab_overview': 'ಅವಲೋಕನ',
    'tab_health': 'ಆರೋಗ್ಯ',
    'tab_vaccines': 'ಲಸಿಕೆಗಳು',
    'tab_breeding': 'ಸಂತಾನೋತ್ಪತ್ತಿ',
    'tab_insurance': 'ವಿಮೆ',
  };
}

extension AppTranslateExtension on String {
  String get tr => AppTranslations.tr(this);
}
