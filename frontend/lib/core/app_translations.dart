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

  static String translateStatus(String status) {
    switch (status.toLowerCase().trim()) {
      case 'all':
        return tr('all');
      case 'active':
        return tr('active');
      case 'inactive':
        return tr('inactive');
      case 'quarantined':
        return tr('quarantined');
      case 'sold':
        return tr('sold');
      case 'deceased':
        return tr('deceased');
      default:
        return status;
    }
  }

  static String translateGender(String gender) {
    switch (gender.toLowerCase().trim()) {
      case 'female':
        return tr('female');
      case 'male':
        return tr('male');
      default:
        return gender;
    }
  }

  static String translateRole(String role) {
    switch (role.toLowerCase().trim()) {
      case 'veterinarian':
        return tr('role_veterinarian');
      case 'field_worker':
        return tr('role_field_worker');
      case 'farmer':
        return tr('role_farmer');
      case 'insurance_agent':
        return tr('role_insurance_agent');
      case 'dairy_person':
        return tr('role_dairy_person');
      case 'admin':
        return tr('role_admin');
      default:
        return role.toUpperCase();
    }
  }

  static String translateRisk(String level) {
    final low = level.toLowerCase();
    if (low.contains('high')) return tr('risk_high');
    if (low.contains('moderate') || low.contains('medium')) {
      return tr('risk_moderate');
    }
    return tr('risk_low');
  }

  static String translateBreed(String breed) {
    if (!isKannada) return breed;
    switch (breed.trim()) {
      case 'Gir':
      case 'Gir Cow':
        return 'ಗಿರ್ ತಳಿ';
      case 'Sahiwal':
      case 'Sahiwal Cow':
        return 'ಸಾಹಿವಾಲ್ ತಳಿ';
      case 'Red Sindhi':
        return 'ರೆಡ್ ಸಿಂಧಿ';
      case 'Holstein Friesian (HF)':
      case 'Holstein (HF)':
        return 'ಹೋಲ್‌ಸ್ಟೈನ್ ಫ್ರೀಸಿಯನ್ (HF)';
      case 'HF Cross':
        return 'ಎಚ್.ಎಫ್. ಮಿಶ್ರತಳಿ';
      case 'Jersey':
      case 'Jersey Cow':
        return 'ಜರ್ಸಿ ತಳಿ';
      case 'Kankrej':
      case 'Kankrej / Zebu':
        return 'ಕಾಂಕ್ರೇಜ್ ತಳಿ';
      case 'Tharparkar':
        return 'ಥಾರ್‌ಪಾರ್ಕರ್';
      case 'Murrah (Buffalo)':
        return 'ಮುರ್ರಾ (ಎಮ್ಮೆ)';
      case 'Hallikar':
        return 'ಹಳ್ಳಿಕಾರ್';
      case 'Amritmahal':
        return 'ಅಮೃತ್‌ಮಹಲ್';
      case 'Malnad Gidda':
        return 'ಮಲೆನಾಡು ಗಿಡ್ಡ';
      case 'Other Breed':
        return 'ಇತರೆ ತಳಿ';
      default:
        return breed;
    }
  }

  static String translateTagReason(String reason) {
    if (!isKannada) return reason;
    if (reason.contains('Damaged') || reason.contains('Broken')) {
      return tr('reason_damaged');
    }
    if (reason.contains('Outdated') || reason.contains('Illegible')) {
      return tr('reason_outdated');
    }
    if (reason.contains('Lost') || reason.contains('Fell')) {
      return tr('reason_lost');
    }
    if (reason.contains('Infection') || reason.contains('Defective')) {
      return tr('reason_infection');
    }
    if (reason == 'Other') return tr('reason_other');
    return reason;
  }

  static String translateDynamicInfo(String text) {
    if (!isKannada) return text;
    var res = text;
    res = res.replaceAll('Vaccination Due:', tr('vac_due_prefix'));
    res = res.replaceAll('Pregnancy Check Due (70-85d):', tr('preg_check_prefix'));
    res = res.replaceAll('Pregnancy Check Due (70–85d):', tr('preg_check_prefix'));
    res = res.replaceAll('Calving Expected:', tr('calving_expected_prefix'));
    res = res.replaceAll('General Herd', tr('general_herd'));
    res = res.replaceAll('Not recorded', tr('not_recorded'));
    res = res.replaceAll('Registered Dairy Farm', tr('registered_dairy_farm'));
    res = res.replaceAll('Normal routine care recommended.', tr('rec_normal_care'));
    res = res.replaceAll('Schedule follow-up veterinary checkup.', tr('rec_followup_vet'));
    res = res.replaceAll('Keep vaccinations up to date.', tr('rec_keep_vaccines'));
    return res;
  }

  static final Map<String, String> _english = {
    // App & Language
    'app_name': 'CattleCare',
    'app_subtitle': 'Smart Mother & Calf Dairy Information System',
    'language': 'Language',
    'kannada': 'ಕನ್ನಡ',
    'english': 'English',
    'lang_switched': 'Language switched to English',
    'ok': 'OK',
    'save': 'Save',
    'cancel': 'Cancel',
    'close': 'Close',
    'retry': 'Retry',
    'clear': 'Clear',
    'refresh': 'Refresh',
    'logout': 'Logout',
    'search': 'Search',
    'open': 'Open',
    'total': 'Total',
    'yes': 'YES',
    'no': 'NO',
    'na': 'N/A',
    'recorded': 'Recorded',
    'general_herd': 'General Herd',
    'not_recorded': 'Not recorded',
    'registered_dairy_farm': 'Registered Dairy Farm',
    'required_field': 'Required',
    'network_error': 'Network error. Please check server connection.',

    // Roles
    'role_veterinarian': 'Veterinary Doctor',
    'role_field_worker': 'Field Worker (Field Vet)',
    'role_farmer': 'Dairy Farmer',
    'role_insurance_agent': 'Insurance Officer',
    'role_dairy_person': 'Dairy Officer',
    'role_admin': 'System Admin',
    'auto_detect_role': 'Auto-Detect Role from Unique ID',
    'select_role': 'Select Login Role',

    // Auth / Login / Register / Server Settings
    'sign_in': 'Sign In',
    'login_title': 'Welcome Back',
    'login_subtitle': 'Access your dairy & cattle care portal',
    'user_id_label': 'User ID (Unique ID) or Email *',
    'user_id_hint': 'e.g. DRY-001, FRM-001, VET-001, FLD-001, INS-001',
    'user_id_helper': 'Type your User ID here (or your registered email)',
    'password_label': 'Password *',
    'password_hint': 'Enter your secure password',
    'dont_have_account': "Don't have an account?",
    'register_staff_link': 'Register Staff Account',
    'login_loading': 'Signing in...',
    'login_success': 'Welcome',
    'login_failed': 'Login failed',
    'enter_user_id_error': 'Please enter your User ID or Email',
    'enter_password_error': 'Please enter your password',
    'server_settings_tooltip': 'Server Connection Settings',
    'server_settings_title': 'Server Host Settings',
    'server_settings_help':
        'CattleCare backend runs on port 8000 (not 5000).\n• Real Mobile (Wi-Fi / Hotspot): Use PC IP (e.g. 10.150.167.223:8000)\n• USB Phone (adb reverse): Use 127.0.0.1:8000\n• Android Emulator: Use 10.0.2.2:8000',
    'server_url_label': 'PC IP or Backend API URL',
    'test_connection': 'Test Connection',
    'testing': 'Testing...',
    'auto_find_pc': 'Auto-Find PC',
    'scanning_wifi': 'Scanning local Wi-Fi/Hotspot for port 8000...',
    'staff_registration_title': 'Staff Role Registration',
    'staff_reg_notice':
        'Farmers can ONLY be registered by Dairy People from the Dairy Dashboard. Staff roles can register below and receive a Unique ID.',
    'select_staff_role': 'Select Staff Role *',
    'custom_unique_id_opt': 'Custom Unique ID (Optional — Auto-generated if blank)',
    'full_name_req': 'Full Name *',
    'enter_full_name': 'Enter your full name',
    'email_address_req': 'Email Address *',
    'enter_email': 'Enter email',
    'valid_email': 'Enter a valid email',
    'phone_optional': 'Phone Number (Optional)',
    'password_min6': 'Password (min 6 characters) *',
    'password_min6_err': 'Password must be at least 6 characters',
    'create_staff_btn': 'Create Staff Account & Generate Unique ID',

    // Dashboard
    'namaste': 'Namaste',
    'id_label': 'ID',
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
    'all_schedules_up_to_date':
        'All vaccinations, 70–85 day pregnancy checks, and schedules are up to date!',
    'target_date': 'Target Date',
    'days_short': 'd',
    'quick_tag_lookup': 'Quick Ear-Tag Lookup',
    'quick_tag_desc':
        'Enter the cow\'s unique Ear-Tag ID to jump directly to its health & breeding profile:',
    'enter_tag_to_search': 'e.g., CC-101 or 1111',
    'open_profile': 'Open Profile',
    'no_cow_found_tag': 'No cow found with Ear-Tag',
    'vac_due_prefix': 'Vaccination Due:',
    'preg_check_prefix': 'Pregnancy Check Due (70-85d):',
    'calving_expected_prefix': 'Calving Expected:',

    // Farmer Registration Dialog (Dairy)
    'reg_farmer_dairy_title': 'Register Farmer (Dairy Only)',
    'farmer_full_name_req': 'Farmer Full Name *',
    'farmer_email_req': 'Farmer Email *',
    'phone_number': 'Phone Number',
    'custom_farmer_id_hint': 'Custom Farmer ID (Blank = Auto FRM-XXX)',
    'initial_password_req': 'Initial Password *',
    'min_6_chars': 'Min 6 chars',
    'register_farmer': 'Register Farmer',
    'farmer_registered_msg': 'Farmer Registered! Unique ID:',

    // Cattle List & Add Cattle
    'cattle_directory_title': 'Cattle Herd Directory',
    'search_cattle_hint': 'Search by Ear-Tag ID, Name, or Breed...',
    'no_cattle_found': 'No cattle records found',
    'add_first_cow': 'Add First Cow (Field Vet)',
    'add_cow_vet': 'Add Cow (Field Vet)',
    'register_new_cattle_title': 'Register New Cattle (Field Vet)',
    'ear_tag_id_req': 'Ear-Tag ID *',
    'ear_tag_required_err': 'Ear-Tag ID is required',
    'assigned_farmer_uid': 'Assigned Farmer Unique ID',
    'cow_nickname_opt': 'Name / Nickname (Optional)',
    'breed_req': 'Breed *',
    'cow_id_photo_opt': 'Cow Identification Photo (Optional)',
    'cow_photo_helper':
        'Capture via camera, pick from gallery, or attach a reference image for visual markings.',
    'open_camera': 'Open Camera',
    'gallery': 'Gallery',
    'photo_url_link': 'Photo URL / Image Link',
    'unable_preview_photo': 'Unable to load photo preview',
    'photo_uploaded_ok': 'Cow photo captured & uploaded successfully!',
    'save_cattle_record': 'Save Cattle Record',
    'cattle_registered_ok': 'Cattle registered by Field Veterinary Personnel!',
    'tag_id_label': 'Tag ID',
    'dairy_value_label': 'Dairy Value',
    'sold_label': 'Sold',
    'buyer_label': 'Buyer',
    'cow_prefix': 'Cow',
    'female_cow': 'Female (Cow)',
    'male_bull': 'Male (Bull)',

    // Statuses & Gender
    'all': 'All',
    'active': 'Active',
    'inactive': 'Inactive',
    'quarantined': 'Quarantined',
    'quarantined_full': 'Quarantined / Isolation',
    'sold': 'Sold',
    'deceased': 'Deceased',
    'ear_tag': 'EAR-TAG',
    'breed': 'Breed',
    'gender': 'Gender',
    'female': 'FEMALE',
    'male': 'MALE',
    'status': 'Status',
    'lifecycle_status': 'Lifecycle Status *',
    'valuation_amount': 'Valuable Amount (Dairy)',
    'dairy_valuation_rs': 'Dairy Valuation Amount (₹)',
    'not_valued_yet': 'Not Valued Yet',
    'date_of_birth': 'Date of Birth',
    'date_of_birth_opt': 'Date of Birth (Optional)',
    'shed_stall': 'Shed / Stall',
    'shed_stall_opt': 'Shed / Location (Optional)',
    'notes': 'Notes',
    'health_notes_opt': 'Health / General Notes (Optional)',

    // Cattle Detail & Actions
    'edit_valuation': 'Edit / Valuation',
    'edit_profile': 'Edit Profile',
    'update_cow_valuation': 'Update Cow & Valuation',
    'update_cow_profile': 'Update Cow Profile',
    'cow_name_label': 'Cow Name',
    'save_changes': 'Save Changes',
    'cattle_updated_ok': 'Cattle details updated successfully!',
    'sell_cow': 'Sell Cow',
    'sell_cow_tooltip': 'Sell Cow & Store Sale Data',
    'buyer_name_req': 'Buyer Name *',
    'buyer_phone': 'Buyer Phone / Contact',
    'buyer_uid_opt': 'Buyer Farmer Unique ID (Optional, e.g. FRM-001)',
    'sale_price_req': 'Sale Price (₹) *',
    'sale_date_req': 'Sale Date (YYYY-MM-DD) *',
    'sale_remarks': 'Sale Remarks / Notes',
    'confirm_sale_btn': 'Confirm Sale & Store Data',
    'cow_sold_ok': 'Cow sold & sale record stored in database!',
    'stored_sale_records': 'Stored Cow Sale Record(s)',
    'sold_to': 'Sold to',
    'for_price': 'for',
    'on_date': 'on',
    'phone_short': 'Ph',
    'digital_health_cert': 'Digital Health Certificate',
    'view_digital_cert': 'View Digital Health Certificate',
    'ear_tag_qr': 'Ear-Tag QR Code',
    'ear_tag_qr_title': 'Ear-Tag QR',
    'cow_id_photo_title': 'Cow Identification Photo',
    'cow_photo_dialog_desc':
        'Take a photo using the camera, choose from gallery, or paste a reference URL.',
    'pick_breed_photo': 'Or pick breed reference photo:',
    'save_photo': 'Save Photo',
    'change_photo': 'Change Photo',
    'upload_cow_photo': 'Upload Cow Photo for Identification',
    'cow_photo_updated': 'Cow photo updated for visual identification!',

    // AI Health-Risk Triage
    'ai_health_risk_triage': 'AI Health-Risk Triage',
    'model_confidence': 'Model Confidence',
    'confidence_word': 'confidence',
    'recommendations': 'Recommendations:',
    'risk_low': 'LOW RISK',
    'risk_moderate': 'MODERATE RISK',
    'risk_high': 'HIGH RISK',
    'rec_normal_care': 'Normal routine care recommended.',
    'rec_followup_vet': 'Schedule follow-up veterinary checkup.',
    'rec_keep_vaccines': 'Keep vaccinations up to date.',

    // Ear Tag Replacement
    'replace_ear_tag': 'Replace Ear Tag',
    'replace_ear_tag_tooltip': 'Replace Ear Tag (Damaged / Outdated)',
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
    'replaced_on': 'Replaced on',
    'by_word': 'by',
    'staff_word': 'Staff',
    'remarks_prefix': 'Remarks',

    // Tabs: Health, Vaccines, Breeding, Insurance
    'tab_overview': 'Overview',
    'tab_health': 'Health',
    'tab_vaccines': 'Vaccines',
    'tab_breeding': 'Breeding',
    'tab_insurance': 'Insurance',
    'no_health_records': 'No clinical health records logged yet.',
    'log_health_issue': 'Log Health Issue',
    'log_clinical_health': 'Log Clinical Health Record',
    'diagnosis_req': 'Diagnosis * (e.g. Mastitis)',
    'observed_symptoms': 'Observed Symptoms',
    'treatment_meds': 'Treatment / Medication',
    'vet_name': 'Veterinarian Name',
    'date_label': 'Date',
    'symptoms_label': 'Symptoms',
    'treatment_label': 'Treatment',
    'vet_label': 'Vet',
    'no_vaccines_recorded': 'No vaccinations recorded for this cow.',
    'add_vaccine': 'Add Vaccine',
    'record_vaccination': 'Record Vaccination',
    'vaccine_name_req': 'Vaccine Name * (e.g. FMD, Brucellosis)',
    'batch_number': 'Batch Number',
    'next_booster_due': 'Next Booster Due Date (YYYY-MM-DD)',
    'administered_label': 'Administered',
    'next_due_label': 'Next Due',
    'not_scheduled': 'Not scheduled',
    'batch_label': 'Batch',
    'no_breeding_records': 'No insemination or breeding records yet.',
    'record_insemination': 'Record Insemination',
    'record_insemination_ai': 'Record Insemination (AI)',
    'ai_re_insem_note':
        'Note: Recording a new insemination before calving will automatically drop any older expected calving date while preserving the older insemination date.',
    'insem_date_req': 'Insemination Date (YYYY-MM-DD) *',
    'sire_straw_code': 'Sire / Bull / Semen Straw Code',
    'insem_date_label': 'Insemination Date',
    'pregnant_badge': 'PREGNANT',
    'sire_straw_details': 'Sire / Straw Details',
    'standard_ai': 'Standard AI',
    'expected_calving_dropped':
        'Expected Calving Date: Dropped (Cow re-inseminated before calving — historical insemination date preserved)',
    'expected_calving_283': 'Expected Calving (~283d)',
    'pending_word': 'Pending',
    'preg_check_window': '70–85 Day Pregnancy Check Window',
    'to_word': 'to',
    'day_post_ai': 'Day',
    'post_ai': 'post-AI',
    'confirm_pregnant_btn': 'Confirm Pregnant (70–85d)',
    'no_insurance_policy':
        'No insurance policy recorded for this cow yet.\nInsurance People can add or update the cow\'s insurance amount.',
    'insured_amount': 'Insured Amount',
    'policy_no': 'Policy No',
    'valid_label': 'Valid',
    'premium_label': 'Premium',
    'update_insurance_amount': 'Update Insurance Amount',
    'add_update_insurance': 'Add / Update Cow Insurance Amount',
    'insurance_company_req': 'Insurance Company *',
    'policy_number_req': 'Policy Number *',
    'coverage_amount_req': 'Insurance Coverage Amount (₹) *',
    'premium_amount_rs': 'Premium Amount (₹)',
    'start_date': 'Start Date (YYYY-MM-DD)',
    'expiry_date': 'Expiry Date (YYYY-MM-DD)',
    'save_insurance': 'Save Insurance',
    'insurance_updated_ok': 'Cow insurance amount updated!',

    // Health Certificate & PDF
    'cert_header_banner': 'CATTLECARE DIGITAL HEALTH CERTIFICATE',
    'cert_no': 'Certificate No',
    'issued_label': 'Issued',
    'farm_ownership_details': 'FARM & OWNERSHIP DETAILS',
    'registered_farm': 'Registered Farm',
    'owner_custodian': 'Owner / Custodian',
    'insurance_policy': 'Insurance Policy',
    'clinical_repro_status': 'CLINICAL & REPRODUCTIVE STATUS',
    'ai_triage_assessment': 'AI Triage Assessment',
    'active_treatments': 'Active Treatments',
    'ongoing_logs': 'ongoing',
    'total_logs': 'total logs',
    'pregnancy_status': 'Pregnancy Status',
    'pregnant_expected': 'Pregnant (Expected Calving:',
    'not_pregnant': 'Not Pregnant',
    'immunization_log': 'IMMUNIZATION & VACCINATION LOG',
    'no_vaccines_yet': 'No vaccinations recorded yet.',
    'given_label': 'Given',
    'download_pdf_btn': 'Download Certificate PDF',
    'generating_pdf': 'Generating PDF...',
    'print_preview_pdf': 'Print / Preview PDF',
    'copy_cert_text': 'Copy Certificate Text',
    'cert_copied_ok': 'Health Certificate copied to clipboard!',
    'pdf_saved_ok': 'PDF saved to',
    'share_open_pdf': 'Share / Open',
    'cert_statement_prefix':
        'Official CattleCare Digital Health & Vaccination Certificate for Ear-Tag',
    'cert_statement_suffix':
        'Generated from verified herd medical, immunization, and breeding records.',

    // Registered Users Directory (Dairy)
    'registered_users_title': 'Registered Users & Farmers',
    'search_users_hint': 'Search by Name, Unique ID (FRM-001), Email, or Farm...',
    'total_users': 'Total Users',
    'farmers_word': 'Farmers',
    'vets_field': 'Vets/Field',
    'dairy_ins': 'Dairy/Ins',
    'no_users_found': 'No registered users match your search.',
    'edit_farmer_title': 'Edit Farmer',
    'permanent_uid_label': 'Unique ID',
    'permanent_word': 'Permanent',
    'dairy_farm_name': 'Dairy Farm Name',
    'farm_location_sector': 'Farm Location / Sector',
    'reset_password_opt': 'Reset Password (Leave blank to keep current)',
    'account_status': 'Account Status:',
    'farmer_updated_ok': 'Farmer details updated successfully!',
    'directory_load_failed': 'Failed to load directory',
  };

  static final Map<String, String> _kannada = {
    // App & Language
    'app_name': 'ಕ್ಯಾಟಲ್‌ಕೇರ್',
    'app_subtitle': 'ಸ್ಮಾರ್ಟ್ ಹಸು ಮತ್ತು ಕರು ಡೈರಿ ಮಾಹಿತಿ ವ್ಯವಸ್ಥೆ',
    'language': 'ಭಾಷೆ',
    'kannada': 'ಕನ್ನಡ',
    'english': 'English',
    'lang_switched': 'ಭಾಷೆಯನ್ನು ಕನ್ನಡಕ್ಕೆ ಬದಲಾಯಿಸಲಾಗಿದೆ',
    'ok': 'ಸರಿ',
    'save': 'ಉಳಿಸಿ',
    'cancel': 'ರದ್ದುಮಾಡಿ',
    'close': 'ಮುಚ್ಚಿ',
    'retry': 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ',
    'clear': 'ತೆರವುಗೊಳಿಸಿ',
    'refresh': 'ನವೀಕರಿಸಿ',
    'logout': 'ಲಾಗ್ ಔಟ್',
    'search': 'ಹುಡುಕಿ',
    'open': 'ತೆರೆಯಿರಿ',
    'total': 'ಒಟ್ಟು',
    'yes': 'ಹೌದು',
    'no': 'ಇಲ್ಲ',
    'na': 'ಲಭ್ಯವಿಲ್ಲ',
    'recorded': 'ದಾಖಲಾಗಿದೆ',
    'general_herd': 'ಸಾಮಾನ್ಯ ಹಸುಗಳ ಗುಂಪು',
    'not_recorded': 'ದಾಖಲಾಗಿಲ್ಲ',
    'registered_dairy_farm': 'ನೋಂದಾಯಿತ ಡೈರಿ ಫಾರ್ಮ್',
    'required_field': 'ಅಗತ್ಯವಿದೆ',
    'network_error': 'ನೆಟ್‌ವರ್ಕ್ ದೋಷ. ದಯವಿಟ್ಟು ಸರ್ವರ್ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ.',

    // Roles
    'role_veterinarian': 'ಪಶು ವೈದ್ಯರು',
    'role_field_worker': 'ಕ್ಷೇತ್ರ ಸಿಬ್ಬಂದಿ (ಫೀಲ್ಡ್ ವೆಟ್)',
    'role_farmer': 'ಹೈನುಗಾರ ರೈತ',
    'role_insurance_agent': 'ವಿಮಾ ಅಧಿಕಾರಿ',
    'role_dairy_person': 'ಡೈರಿ ಅಧಿಕಾರಿ / ಸಿಬ್ಬಂದಿ',
    'role_admin': 'ಸಿಸ್ಟಮ್ ನಿರ್ವಾಹಕರು',
    'auto_detect_role': 'ಯೂನಿಕ್ ಐಡಿಯಿಂದ ಪಾತ್ರವನ್ನು ಸ್ವಯಂ-ಗುರುತಿಸಿ',
    'select_role': 'ಲಾಗಿನ್ ಪಾತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ',

    // Auth / Login / Register / Server Settings
    'sign_in': 'ಲಾಗಿನ್ ಮಾಡಿ',
    'login_title': 'ಸ್ವಾಗತ',
    'login_subtitle': 'ನಿಮ್ಮ ಡೈರಿ ಮತ್ತು ಹಸುಗಳ ಖಾತೆಗೆ ಲಾಗಿನ್ ಮಾಡಿ',
    'user_id_label': 'ಬಳಕೆದಾರರ ಐಡಿ (ಯೂನಿಕ್ ಐಡಿ) ಅಥವಾ ಇಮೇಲ್ *',
    'user_id_hint': 'ಉದಾ: DRY-001, FRM-001, VET-001, FLD-001, INS-001',
    'user_id_helper': 'ನಿಮ್ಮ ಯೂಸರ್ ಐಡಿ (ಅಥವಾ ನೋಂದಾಯಿತ ಇಮೇಲ್) ನಮೂದಿಸಿ',
    'password_label': 'ಪಾಸ್‌ವರ್ಡ್ *',
    'password_hint': 'ನಿಮ್ಮ ಸುರಕ್ಷಿತ ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ',
    'dont_have_account': 'ಖಾತೆ ಇಲ್ಲವೇ?',
    'register_staff_link': 'ಸಿಬ್ಬಂದಿ ಖಾತೆ ನೋಂದಣಿ',
    'login_loading': 'ಲಾಗಿನ್ ಆಗುತ್ತಿದೆ...',
    'login_success': 'ಸ್ವಾಗತ',
    'login_failed': 'ಲಾಗಿನ್ ವಿಫಲವಾಗಿದೆ',
    'enter_user_id_error': 'ದಯವಿಟ್ಟು ಯೂಸರ್ ಐಡಿ ಅಥವಾ ಇಮೇಲ್ ನಮೂದಿಸಿ',
    'enter_password_error': 'ದಯವಿಟ್ಟು ಪಾಸ್‌ವರ್ಡ್ ನಮೂದಿಸಿ',
    'server_settings_tooltip': 'ಸರ್ವರ್ ಸಂಪರ್ಕ ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
    'server_settings_title': 'ಸರ್ವರ್ ಹೋಸ್ಟ್ ಸೆಟ್ಟಿಂಗ್‌ಗಳು',
    'server_settings_help':
        'ಕ್ಯಾಟಲ್‌ಕೇರ್ ಬ್ಯಾಕೆಂಡ್ ಪೋರ್ಟ್ 8000 ರಲ್ಲಿ ಕಾರ್ಯನಿರ್ವಹಿಸುತ್ತದೆ.\n• ಮೊಬೈಲ್ (Wi-Fi / ಹಾಟ್‌ಸ್ಪಾಟ್): ಪಿಸಿ ಐಪಿ ಬಳಸಿ (ಉದಾ. 10.150.167.223:8000)\n• ಯುಎಸ್‌ಬಿ ಕೇಬಲ್ (adb reverse): 127.0.0.1:8000 ಬಳಸಿ\n• ಆಂಡ್ರಾಯ್ಡ್ ಎಮ್ಯುಲೇಟರ್: 10.0.2.2:8000 ಬಳಸಿ',
    'server_url_label': 'ಪಿಸಿ ಐಪಿ ಅಥವಾ ಸರ್ವರ್ ಯುಆರ್‌ಎಲ್',
    'test_connection': 'ಸಂಪರ್ಕ ಪರೀಕ್ಷಿಸಿ',
    'testing': 'ಪರೀಕ್ಷಿಸಲಾಗುತ್ತಿದೆ...',
    'auto_find_pc': 'ಸ್ವಯಂ ಪಿಸಿ ಹುಡುಕಿ',
    'scanning_wifi': 'ಸ್ಥಳೀಯ Wi-Fi/ಹಾಟ್‌ಸ್ಪಾಟ್‌ನಲ್ಲಿ ಪೋರ್ಟ್ 8000 ಹುಡುಕಲಾಗುತ್ತಿದೆ...',
    'staff_registration_title': 'ಸಿಬ್ಬಂದಿ ನೋಂದಣಿ',
    'staff_reg_notice':
        'ರೈತರನ್ನು ಡೈರಿ ಅಧಿಕಾರಿಗಳು ಮಾತ್ರ ಡೈರಿ ಡ್ಯಾಶ್‌ಬೋರ್ಡ್‌ನಿಂದ ನೋಂದಾಯಿಸಬಹುದು. ಸಿಬ್ಬಂದಿ ಕೆಳಗೆ ನೋಂದಾಯಿಸಿ ಯೂನಿಕ್ ಐಡಿ ಪಡೆಯಬಹುದು.',
    'select_staff_role': 'ಸಿಬ್ಬಂದಿ ಪಾತ್ರವನ್ನು ಆಯ್ಕೆಮಾಡಿ *',
    'custom_unique_id_opt': 'ಕಸ್ಟಮ್ ಯೂನಿಕ್ ಐಡಿ (ಐಚ್ಛಿಕ — ಖಾಲಿ ಬಿಟ್ಟರೆ ಸ್ವಯಂ ರಚನೆ)',
    'full_name_req': 'ಪೂರ್ಣ ಹೆಸರು *',
    'enter_full_name': 'ನಿಮ್ಮ ಪೂರ್ಣ ಹೆಸರನ್ನು ನಮೂದಿಸಿ',
    'email_address_req': 'ಇಮೇಲ್ ವಿಳಾಸ *',
    'enter_email': 'ಇಮೇಲ್ ನಮೂದಿಸಿ',
    'valid_email': 'ಮಾನ್ಯವಾದ ಇಮೇಲ್ ನಮೂದಿಸಿ',
    'phone_optional': 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ (ಐಚ್ಛಿಕ)',
    'password_min6': 'ಪಾಸ್‌ವರ್ಡ್ (ಕನಿಷ್ಠ 6 ಅಕ್ಷರಗಳು) *',
    'password_min6_err': 'ಪಾಸ್‌ವರ್ಡ್ ಕನಿಷ್ಠ 6 ಅಕ್ಷರಗಳನ್ನು ಹೊಂದಿರಬೇಕು',
    'create_staff_btn': 'ಸಿಬ್ಬಂದಿ ಖಾತೆ ರಚಿಸಿ ಮತ್ತು ಯೂನಿಕ್ ಐಡಿ ಪಡೆಯಿರಿ',

    // Dashboard
    'namaste': 'ನಮಸ್ಕಾರ',
    'id_label': 'ಐಡಿ',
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
    'all_schedules_up_to_date':
        'ಎಲ್ಲಾ ಲಸಿಕೆಗಳು, 70–85 ದಿನಗಳ ಗರ್ಭಧಾರಣೆ ಪರೀಕ್ಷೆ ಮತ್ತು ವೇಳಾಪಟ್ಟಿಗಳು ನವೀಕೃತವಾಗಿವೆ!',
    'target_date': 'ನಿಗದಿತ ದಿನಾಂಕ',
    'days_short': 'ದಿನ',
    'quick_tag_lookup': 'ತ್ವರಿತ ಕಿವಿ ಟ್ಯಾಗ್ ಹುಡುಕಾಟ',
    'quick_tag_desc':
        'ಹಸುವಿನ ಆರೋಗ್ಯ ಮತ್ತು ಸಂತಾನೋತ್ಪತ್ತಿ ವಿವರಗಳನ್ನು ನೇರವಾಗಿ ನೋಡಲು ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ ನಮೂದಿಸಿ:',
    'enter_tag_to_search': 'ಉದಾ: CC-101 ಅಥವಾ 1111',
    'open_profile': 'ವಿವರ ತೆರೆಯಿರಿ',
    'no_cow_found_tag': 'ಈ ಕಿವಿ ಟ್ಯಾಗ್‌ನ ಹಸು ಕಂಡುಬಂದಿಲ್ಲ:',
    'vac_due_prefix': 'ಬಾಕಿ ಇರುವ ಲಸಿಕೆ:',
    'preg_check_prefix': 'ಗರ್ಭಧಾರಣೆ ಪರೀಕ್ಷೆ (70-85 ದಿನ):',
    'calving_expected_prefix': 'ನಿರೀಕ್ಷಿತ ಕರು ಹಾಕುವ ದಿನ:',

    // Farmer Registration Dialog (Dairy)
    'reg_farmer_dairy_title': 'ರೈತರ ನೋಂದಣಿ (ಡೈರಿ ಮಾತ್ರ)',
    'farmer_full_name_req': 'ರೈತರ ಪೂರ್ಣ ಹೆಸರು *',
    'farmer_email_req': 'ರೈತರ ಇಮೇಲ್ *',
    'phone_number': 'ಮೊಬೈಲ್ ಸಂಖ್ಯೆ',
    'custom_farmer_id_hint': 'ಕಸ್ಟಮ್ ರೈತ ಐಡಿ (ಖಾಲಿ = ಸ್ವಯಂ FRM-XXX)',
    'initial_password_req': 'ಆರಂಭಿಕ ಪಾಸ್‌ವರ್ಡ್ *',
    'min_6_chars': 'ಕನಿಷ್ಠ 6 ಅಕ್ಷರಗಳು',
    'register_farmer': 'ರೈತರನ್ನು ನೋಂದಾಯಿಸಿ',
    'farmer_registered_msg': 'ರೈತರು ನೋಂದಣಿಯಾಗಿದ್ದಾರೆ! ಯೂನಿಕ್ ಐಡಿ:',

    // Cattle List & Add Cattle
    'cattle_directory_title': 'ಹಸುಗಳ ಪಟ್ಟಿ ಮತ್ತು ಡೈರೆಕ್ಟರಿ',
    'search_cattle_hint': 'ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ, ಹೆಸರು ಅಥವಾ ತಳಿಯಿಂದ ಹುಡುಕಿ...',
    'no_cattle_found': 'ಯಾವುದೇ ಹಸುಗಳ ದಾಖಲೆಗಳು ಕಂಡುಬಂದಿಲ್ಲ',
    'add_first_cow': 'ಮೊದಲ ಹಸುವನ್ನು ಸೇರಿಸಿ (ಫೀಲ್ಡ್ ವೆಟ್)',
    'add_cow_vet': 'ಹೊಸ ಹಸು ಸೇರಿಸಿ (ಫೀಲ್ಡ್ ವೆಟ್)',
    'register_new_cattle_title': 'ಹೊಸ ಹಸು ನೋಂದಣಿ (ಫೀಲ್ಡ್ ವೆಟ್)',
    'ear_tag_id_req': 'ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ *',
    'ear_tag_required_err': 'ಕಿವಿ ಟ್ಯಾಗ್ ಐಡಿ ಕಡ್ಡಾಯವಾಗಿದೆ',
    'assigned_farmer_uid': 'ರೈತರ ಯೂನಿಕ್ ಐಡಿ',
    'cow_nickname_opt': 'ಹಸುವಿನ ಹೆಸರು (ಐಚ್ಛಿಕ)',
    'breed_req': 'ತಳಿ *',
    'cow_id_photo_opt': 'ಹಸುವಿನ ಗುರುತಿನ ಫೋಟೋ (ಐಚ್ಛಿಕ)',
    'cow_photo_helper':
        'ಕ್ಯಾಮೆರಾ ಮೂಲಕ ಫೋಟೋ ತೆಗೆಯಿರಿ, ಗ್ಯಾಲರಿಯಿಂದ ಆರಿಸಿ ಅಥವಾ ಮಾದರಿ ತಳಿ ಫೋಟೋ ಆಯ್ಕೆಮಾಡಿ.',
    'open_camera': 'ಕ್ಯಾಮೆರಾ ತೆರೆಯಿರಿ',
    'gallery': 'ಗ್ಯಾಲರಿ',
    'photo_url_link': 'ಫೋಟೋ ಲಿಂಕ್ (URL)',
    'unable_preview_photo': 'ಫೋಟೋ ಪೂರ್ವವೀಕ್ಷಣೆ ಲೋಡ್ ಆಗಲಿಲ್ಲ',
    'photo_uploaded_ok': 'ಹಸುವಿನ ಫೋಟೋ ಯಶಸ್ವಿಯಾಗಿ ಅಪ್‌ಲೋಡ್ ಆಗಿದೆ!',
    'save_cattle_record': 'ಹಸುವಿನ ದಾಖಲೆ ಉಳಿಸಿ',
    'cattle_registered_ok': 'ಕ್ಷೇತ್ರ ಪಶು ವೈದ್ಯಕೀಯ ಸಿಬ್ಬಂದಿಯಿಂದ ಹಸು ನೋಂದಾಯಿಸಲ್ಪಟ್ಟಿದೆ!',
    'tag_id_label': 'ಟ್ಯಾಗ್ ಐಡಿ',
    'dairy_value_label': 'ಡೈರಿ ಮೌಲ್ಯ',
    'sold_label': 'ಮಾರಾಟ',
    'buyer_label': 'ಖರೀದಿದಾರರು',
    'cow_prefix': 'ಹಸು',
    'female_cow': 'ಹೆಣ್ಣು (ಹಸು)',
    'male_bull': 'ಗಂಡು (ಎತ್ತು/ಹೋರಿ)',

    // Statuses & Gender
    'all': 'ಎಲ್ಲವೂ',
    'active': 'ಸಕ್ರಿಯ',
    'inactive': 'ನಿಷ್ಕ್ರಿಯ',
    'quarantined': 'ಪ್ರತ್ಯೇಕಿಸಲಾಗಿದೆ',
    'quarantined_full': 'ಪ್ರತ್ಯೇಕಿಸಲಾಗಿದೆ / ಐಸೋಲೇಶನ್',
    'sold': 'ಮಾರಾಟವಾಗಿದೆ',
    'deceased': 'ಮೃತಪಟ್ಟಿದೆ',
    'ear_tag': 'ಕಿವಿ ಟ್ಯಾಗ್',
    'breed': 'ತಳಿ',
    'gender': 'ಲಿಂಗ',
    'female': 'ಹೆಣ್ಣು',
    'male': 'ಗಂಡು',
    'status': 'ಸ್ಥಿತಿ',
    'lifecycle_status': 'ಪ್ರಸ್ತುತ ಸ್ಥಿತಿ *',
    'valuation_amount': 'ಅಂದಾಜು ಮೌಲ್ಯ (ಡೈರಿ ನಿಗದಿ)',
    'dairy_valuation_rs': 'ಡೈರಿ ಅಂದಾಜು ಮೌಲ್ಯ (₹)',
    'not_valued_yet': 'ಇನ್ನೂ ಮೌಲ್ಯಮಾಪನ ಮಾಡಿಲ್ಲ',
    'date_of_birth': 'ಜನನ ದಿನಾಂಕ',
    'date_of_birth_opt': 'ಜನನ ದಿನಾಂಕ (ಐಚ್ಛಿಕ)',
    'shed_stall': 'ಕೊಟ್ಟಿಗೆ / ಶೆಡ್',
    'shed_stall_opt': 'ಕೊಟ್ಟಿಗೆ / ಸ್ಥಳ (ಐಚ್ಛಿಕ)',
    'notes': 'ಟಿಪ್ಪಣಿಗಳು',
    'health_notes_opt': 'ಆರೋಗ್ಯ / ಸಾಮಾನ್ಯ ಟಿಪ್ಪಣಿಗಳು (ಐಚ್ಛಿಕ)',

    // Cattle Detail & Actions
    'edit_valuation': 'ಬದಲಾವಣೆ / ಮೌಲ್ಯಮಾಪನ',
    'edit_profile': 'ಮಾಹಿತಿ ಬದಲಾವಣೆ',
    'update_cow_valuation': 'ಹಸು ಮತ್ತು ಮೌಲ್ಯ ನವೀಕರಿಸಿ',
    'update_cow_profile': 'ಹಸುವಿನ ಮಾಹಿತಿ ನವೀಕರಿಸಿ',
    'cow_name_label': 'ಹಸುವಿನ ಹೆಸರು',
    'save_changes': 'ಬದಲಾವಣೆಗಳನ್ನು ಉಳಿಸಿ',
    'cattle_updated_ok': 'ಹಸುವಿನ ವಿವರಗಳನ್ನು ಯಶಸ್ವಿಯಾಗಿ ನವೀಕರಿಸಲಾಗಿದೆ!',
    'sell_cow': 'ಹಸು ಮಾರಾಟ',
    'sell_cow_tooltip': 'ಹಸು ಮಾರಾಟ ಮಾಡಿ ಮತ್ತು ವಿವರ ಉಳಿಸಿ',
    'buyer_name_req': 'ಖರೀದಿದಾರರ ಹೆಸರು *',
    'buyer_phone': 'ಖರೀದಿದಾರರ ಫೋನ್ ಸಂಖ್ಯೆ',
    'buyer_uid_opt': 'ಖರೀದಿದಾರ ರೈತರ ಯೂನಿಕ್ ಐಡಿ (ಐಚ್ಛಿಕ, ಉದಾ. FRM-001)',
    'sale_price_req': 'ಮಾರಾಟ ಬೆಲೆ (₹) *',
    'sale_date_req': 'ಮಾರಾಟ ದಿನಾಂಕ (YYYY-MM-DD) *',
    'sale_remarks': 'ಮಾರಾಟದ ಟಿಪ್ಪಣಿಗಳು',
    'confirm_sale_btn': 'ಮಾರಾಟ ದೃಢೀಕರಿಸಿ ಮತ್ತು ಉಳಿಸಿ',
    'cow_sold_ok': 'ಹಸು ಮಾರಾಟವಾಗಿದೆ ಮತ್ತು ವಿವರವನ್ನು ಡೇಟಾಬೇಸ್‌ನಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ!',
    'stored_sale_records': 'ದಾಖಲಾದ ಹಸು ಮಾರಾಟ ವಿವರಗಳು',
    'sold_to': 'ಖರೀದಿದಾರರು:',
    'for_price': 'ಬೆಲೆ:',
    'on_date': 'ದಿನಾಂಕ:',
    'phone_short': 'ದೂ',
    'digital_health_cert': 'ಡಿಜಿಟಲ್ ಆರೋಗ್ಯ ಪ್ರಮಾಣಪತ್ರ',
    'view_digital_cert': 'ಡಿಜಿಟಲ್ ಆರೋಗ್ಯ ಪ್ರಮಾಣಪತ್ರ ನೋಡಿ',
    'ear_tag_qr': 'ಕಿವಿ ಟ್ಯಾಗ್ ಕ್ಯೂಆರ್ ಕೋಡ್',
    'ear_tag_qr_title': 'ಕಿವಿ ಟ್ಯಾಗ್ ಕ್ಯೂಆರ್',
    'cow_id_photo_title': 'ಹಸುವಿನ ಗುರುತಿನ ಫೋಟೋ',
    'cow_photo_dialog_desc':
        'ಕ್ಯಾಮೆರಾದಿಂದ ಫೋಟೋ ತೆಗೆಯಿರಿ, ಗ್ಯಾಲರಿಯಿಂದ ಆರಿಸಿ ಅಥವಾ ಫೋಟೋ ಲಿಂಕ್ ನಮೂದಿಸಿ.',
    'pick_breed_photo': 'ಅಥವಾ ತಳಿ ಮಾದರಿ ಫೋಟೋ ಆಯ್ಕೆಮಾಡಿ:',
    'save_photo': 'ಫೋಟೋ ಉಳಿಸಿ',
    'change_photo': 'ಫೋಟೋ ಬದಲಾಯಿಸಿ',
    'upload_cow_photo': 'ಗುರುತಿಗಾಗಿ ಹಸುವಿನ ಫೋಟೋ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ',
    'cow_photo_updated': 'ಗುರುತಿಗಾಗಿ ಹಸುವಿನ ಫೋಟೋ ನವೀಕರಿಸಲಾಗಿದೆ!',

    // AI Health-Risk Triage
    'ai_health_risk_triage': 'AI ಆರೋಗ್ಯ-ಅಪಾಯ ವಿಶ್ಲೇಷಣೆ',
    'model_confidence': 'ಮಾಡೆಲ್ ನಿಖರತೆ',
    'confidence_word': 'ನಿಖರತೆ',
    'recommendations': 'ಶಿಫಾರಸುಗಳು:',
    'risk_low': 'ಕಡಿಮೆ ಅಪಾಯ',
    'risk_moderate': 'ಮಧ್ಯಮ ಅಪಾಯ',
    'risk_high': 'ಹೆಚ್ಚು ಅಪಾಯ',
    'rec_normal_care': 'ಸಾಮಾನ್ಯ ದೈನಂದಿನ ಆರೈಕೆ ಶಿಫಾರಸು ಮಾಡಲಾಗಿದೆ.',
    'rec_followup_vet': 'ಮುಂದಿನ ಪಶು ವೈದ್ಯಕೀಯ ತಪಾಸಣೆ ನಿಗದಿಪಡಿಸಿ.',
    'rec_keep_vaccines': 'ಲಸಿಕೆಗಳನ್ನು ಸಮಯಕ್ಕೆ ಸರಿಯಾಗಿ ಹಾಕಿಸಿ.',

    // Ear Tag Replacement
    'replace_ear_tag': 'ಕಿವಿ ಟ್ಯಾಗ್ ಬದಲಾಯಿಸಿ',
    'replace_ear_tag_tooltip': 'ಕಿವಿ ಟ್ಯಾಗ್ ಬದಲಾಯಿಸಿ (ಹಾನಿ / ಹಳೆಯದು)',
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
    'replaced_on': 'ಬದಲಾಯಿಸಿದ ದಿನಾಂಕ',
    'by_word': 'ಮೂಲಕ:',
    'staff_word': 'ಸಿಬ್ಬಂದಿ',
    'remarks_prefix': 'ಟಿಪ್ಪಣಿ',

    // Tabs: Health, Vaccines, Breeding, Insurance
    'tab_overview': 'ಅವಲೋಕನ',
    'tab_health': 'ಆರೋಗ್ಯ',
    'tab_vaccines': 'ಲಸಿಕೆಗಳು',
    'tab_breeding': 'ಸಂತಾನೋತ್ಪತ್ತಿ',
    'tab_insurance': 'ವಿಮೆ',
    'no_health_records': 'ಇನ್ನೂ ಯಾವುದೇ ಆರೋಗ್ಯ ತಪಾಸಣೆ ದಾಖಲಾಗಿಲ್ಲ.',
    'log_health_issue': 'ಆರೋಗ್ಯ ಸಮಸ್ಯೆ ದಾಖಲಿಸಿ',
    'log_clinical_health': 'ವೈದ್ಯಕೀಯ ಆರೋಗ್ಯ ದಾಖಲೆ ಸೇರಿಸಿ',
    'diagnosis_req': 'ರೋಗನಿರ್ಣಯ * (ಉದಾ. ಕೆಚ್ಚಲು ಬಾವು)',
    'observed_symptoms': 'ಕಂಡುಬಂದ ರೋಗಲಕ್ಷಣಗಳು',
    'treatment_meds': 'ಚಿಕಿತ್ಸೆ / ಔಷಧಿ',
    'vet_name': 'ಪಶು ವೈದ್ಯರ ಹೆಸರು',
    'date_label': 'ದಿನಾಂಕ',
    'symptoms_label': 'ರೋಗಲಕ್ಷಣಗಳು',
    'treatment_label': 'ಚಿಕಿತ್ಸೆ',
    'vet_label': 'ವೈದ್ಯರು',
    'no_vaccines_recorded': 'ಈ ಹಸುವಿಗೆ ಇನ್ನೂ ಯಾವುದೇ ಲಸಿಕೆ ದಾಖಲಾಗಿಲ್ಲ.',
    'add_vaccine': 'ಲಸಿಕೆ ಸೇರಿಸಿ',
    'record_vaccination': 'ಲಸಿಕೆ ವಿವರ ದಾಖಲಿಸಿ',
    'vaccine_name_req': 'ಲಸಿಕೆಯ ಹೆಸರು * (ಉದಾ. ಕಾಲುಬಾಯಿ ಜ್ವರ, ಬ್ರೂಸೆಲ್ಲಾ)',
    'batch_number': 'ಬ್ಯಾಚ್ ಸಂಖ್ಯೆ',
    'next_booster_due': 'ಮುಂದಿನ ಲಸಿಕೆ ದಿನಾಂಕ (YYYY-MM-DD)',
    'administered_label': 'ಹಾಕಿದ ದಿನಾಂಕ',
    'next_due_label': 'ಮುಂದಿನ ದಿನಾಂಕ',
    'not_scheduled': 'ನಿಗದಿಯಾಗಿಲ್ಲ',
    'batch_label': 'ಬ್ಯಾಚ್',
    'no_breeding_records': 'ಇನ್ನೂ ಯಾವುದೇ ಕೃತಕ ಗರ್ಭಧಾರಣೆ ದಾಖಲೆಗಳಿಲ್ಲ.',
    'record_insemination': 'ಗರ್ಭಧಾರಣೆ ದಾಖಲಿಸಿ',
    'record_insemination_ai': 'ಕೃತಕ ಗರ್ಭಧಾರಣೆ (AI) ದಾಖಲಿಸಿ',
    'ai_re_insem_note':
        'ಸೂಚನೆ: ಕರು ಹಾಕುವ ಮೊದಲು ಹೊಸ ಗರ್ಭಧಾರಣೆಯನ್ನು ದಾಖಲಿಸಿದರೆ, ಹಳೆಯ ನಿರೀಕ್ಷಿತ ಕರು ಹಾಕುವ ದಿನಾಂಕವನ್ನು ಕೈಬಿಟ್ಟು ಹಳೆಯ AI ದಿನಾಂಕವನ್ನು ಉಳಿಸಲಾಗುತ್ತದೆ.',
    'insem_date_req': 'ಗರ್ಭಧಾರಣೆ ದಿನಾಂಕ (YYYY-MM-DD) *',
    'sire_straw_code': 'ಹೋರಿ / ವೀರ್ಯ ಸ್ಟ್ರಾ ಕೋಡ್',
    'insem_date_label': 'ಗರ್ಭಧಾರಣೆ ದಿನಾಂಕ',
    'pregnant_badge': 'ಗರ್ಭಿಣಿ',
    'sire_straw_details': 'ಹೋರಿ / ಸ್ಟ್ರಾ ವಿವರ',
    'standard_ai': 'ಸಾಮಾನ್ಯ AI',
    'expected_calving_dropped':
        'ನಿರೀಕ್ಷಿತ ಕರು ಹಾಕುವ ದಿನಾಂಕ: ಕೈಬಿಡಲಾಗಿದೆ (ಮರು-ಗರ್ಭಧಾರಣೆ ದಾಖಲಾಗಿದೆ)',
    'expected_calving_283': 'ನಿರೀಕ್ಷಿತ ಕರು ಹಾಕುವ ದಿನಾಂಕ (~283 ದಿನ)',
    'pending_word': 'ಬಾಕಿ ಇದೆ',
    'preg_check_window': '70–85 ದಿನಗಳ ಗರ್ಭಧಾರಣೆ ಪರೀಕ್ಷಾ ಅವಧಿ',
    'to_word': 'ರಿಂದ',
    'day_post_ai': 'ದಿನ',
    'post_ai': 'AI ನಂತರ',
    'confirm_pregnant_btn': 'ಗರ್ಭಿಣಿ ಎಂದು ದೃಢೀಕರಿಸಿ (70–85 ದಿನ)',
    'no_insurance_policy':
        'ಈ ಹಸುವಿಗೆ ಇನ್ನೂ ವಿಮಾ ಪಾಲಿಸಿ ದಾಖಲಾಗಿಲ್ಲ.\nವಿಮಾ ಅಧಿಕಾರಿಗಳು ಹಸುವಿನ ವಿಮಾ ಮೊತ್ತವನ್ನು ಸೇರಿಸಬಹುದು ಅಥವಾ ನವೀಕರಿಸಬಹುದು.',
    'insured_amount': 'ವಿಮಾ ಮೊತ್ತ',
    'policy_no': 'ಪಾಲಿಸಿ ಸಂಖ್ಯೆ',
    'valid_label': 'ಮಾನ್ಯತೆ',
    'premium_label': 'ಪ್ರೀಮಿಯಂ',
    'update_insurance_amount': 'ವಿಮಾ ಮೊತ್ತ ನವೀಕರಿಸಿ',
    'add_update_insurance': 'ಹಸುವಿನ ವಿಮಾ ಮೊತ್ತ ಸೇರಿಸಿ / ನವೀಕರಿಸಿ',
    'insurance_company_req': 'ವಿಮಾ ಕಂಪನಿ *',
    'policy_number_req': 'ಪಾಲಿಸಿ ಸಂಖ್ಯೆ *',
    'coverage_amount_req': 'ವಿಮಾ ರಕ್ಷಣಾ ಮೊತ್ತ (₹) *',
    'premium_amount_rs': 'ಪ್ರೀಮಿಯಂ ಮೊತ್ತ (₹)',
    'start_date': 'ಪ್ರಾರಂಭ ದಿನಾಂಕ (YYYY-MM-DD)',
    'expiry_date': 'ಮುಕ್ತಾಯ ದಿನಾಂಕ (YYYY-MM-DD)',
    'save_insurance': 'ವಿಮೆ ಉಳಿಸಿ',
    'insurance_updated_ok': 'ಹಸುವಿನ ವಿಮಾ ಮೊತ್ತವನ್ನು ನವೀಕರಿಸಲಾಗಿದೆ!',

    // Health Certificate & PDF
    'cert_header_banner': 'ಕ್ಯಾಟಲ್‌ಕೇರ್ ಡಿಜಿಟಲ್ ಆರೋಗ್ಯ ಪ್ರಮಾಣಪತ್ರ',
    'cert_no': 'ಪ್ರಮಾಣಪತ್ರ ಸಂಖ್ಯೆ',
    'issued_label': 'ನೀಡಿದ ದಿನಾಂಕ',
    'farm_ownership_details': 'ಡೈರಿ ಫಾರ್ಮ್ ಮತ್ತು ಮಾಲೀಕರ ವಿವರಗಳು',
    'registered_farm': 'ನೋಂದಾಯಿತ ಫಾರ್ಮ್',
    'owner_custodian': 'ಮಾಲೀಕರು / ಪಾಲಕರು',
    'insurance_policy': 'ವಿಮಾ ಪಾಲಿಸಿ',
    'clinical_repro_status': 'ವೈದ್ಯಕೀಯ ಮತ್ತು ಸಂತಾನೋತ್ಪತ್ತಿ ಸ್ಥಿತಿ',
    'ai_triage_assessment': 'AI ಆರೋಗ್ಯ ಮೌಲ್ಯಮಾಪನ',
    'active_treatments': 'ಪ್ರಸ್ತುತ ಚಿಕಿತ್ಸೆಗಳು',
    'ongoing_logs': 'ಚಾಲನೆಯಲ್ಲಿವೆ',
    'total_logs': 'ಒಟ್ಟು ದಾಖಲೆಗಳು',
    'pregnancy_status': 'ಗರ್ಭಧಾರಣೆ ಸ್ಥಿತಿ',
    'pregnant_expected': 'ಗರ್ಭಿಣಿ (ನಿರೀಕ್ಷಿತ ಕರು ಹಾಕುವ ದಿನಾಂಕ:',
    'not_pregnant': 'ಗರ್ಭಿಣಿಯಲ್ಲ',
    'immunization_log': 'ಲಸಿಕೆ ಮತ್ತು ರೋಗನಿರೋಧಕ ದಾಖಲೆ',
    'no_vaccines_yet': 'ಇನ್ನೂ ಯಾವುದೇ ಲಸಿಕೆಗಳು ದಾಖಲಾಗಿಲ್ಲ.',
    'given_label': 'ನೀಡಿದ ದಿನಾಂಕ',
    'download_pdf_btn': 'ಪ್ರಮಾಣಪತ್ರ PDF ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ',
    'generating_pdf': 'PDF ಸಿದ್ಧವಾಗುತ್ತಿದೆ...',
    'print_preview_pdf': 'ಪ್ರಿಂಟ್ / PDF ಪೂರ್ವವೀಕ್ಷಣೆ',
    'copy_cert_text': 'ಪ್ರಮಾಣಪತ್ರ ಪಠ್ಯ ನಕಲಿಸಿ',
    'cert_copied_ok': 'ಆರೋಗ್ಯ ಪ್ರಮಾಣಪತ್ರ ಕ್ಲಿಪ್‌ಬೋರ್ಡ್‌ಗೆ ನಕಲಾಗಿದೆ!',
    'pdf_saved_ok': 'PDF ಉಳಿಸಲಾಗಿದೆ:',
    'share_open_pdf': 'ಹಂಚಿಕೊಳ್ಳಿ / ತೆರೆಯಿರಿ',
    'cert_statement_prefix': 'ಕಿವಿ ಟ್ಯಾಗ್‌ಗಾಗಿ ಅಧಿಕೃತ ಕ್ಯಾಟಲ್‌ಕೇರ್ ಡಿಜಿಟಲ್ ಆರೋಗ್ಯ ಮತ್ತು ಲಸಿಕೆ ಪ್ರಮಾಣಪತ್ರ:',
    'cert_statement_suffix':
        'ಪರಿಶೀಲಿಸಿದ ವೈದ್ಯಕೀಯ, ಲಸಿಕೆ ಮತ್ತು ಸಂತಾನೋತ್ಪತ್ತಿ ದಾಖಲೆಗಳಿಂದ ರಚಿಸಲಾಗಿದೆ.',

    // Registered Users Directory (Dairy)
    'registered_users_title': 'ನೋಂದಾಯಿತ ಬಳಕೆದಾರರು ಮತ್ತು ರೈತರು',
    'search_users_hint': 'ಹೆಸರು, ಯೂನಿಕ್ ಐಡಿ (FRM-001), ಇಮೇಲ್ ಅಥವಾ ಫಾರ್ಮ್ ಹುಡುಕಿ...',
    'total_users': 'ಒಟ್ಟು ಬಳಕೆದಾರರು',
    'farmers_word': 'ರೈತರು',
    'vets_field': 'ವೈದ್ಯರು/ಸಿಬ್ಬಂದಿ',
    'dairy_ins': 'ಡೈರಿ/ವಿಮೆ',
    'no_users_found': 'ನಿಮ್ಮ ಹುಡುಕಾಟಕ್ಕೆ ಯಾವುದೇ ಬಳಕೆದಾರರು ಕಂಡುಬಂದಿಲ್ಲ.',
    'edit_farmer_title': 'ರೈತರ ವಿವರ ತಿದ್ದುಪಡಿ',
    'permanent_uid_label': 'ಯೂನಿಕ್ ಐಡಿ',
    'permanent_word': 'ಶಾಶ್ವತ',
    'dairy_farm_name': 'ಡೈರಿ ಫಾರ್ಮ್ ಹೆಸರು',
    'farm_location_sector': 'ಫಾರ್ಮ್ ಸ್ಥಳ / ವಿಭಾಗ',
    'reset_password_opt': 'ಹೊಸ ಪಾಸ್‌ವರ್ಡ್ (ಬದಲಾಯಿಸದಿದ್ದರೆ ಖಾಲಿ ಬಿಡಿ)',
    'account_status': 'ಖಾತೆ ಸ್ಥಿತಿ:',
    'farmer_updated_ok': 'ರೈತರ ವಿವರಗಳನ್ನು ಯಶಸ್ವಿಯಾಗಿ ನವೀಕರಿಸಲಾಗಿದೆ!',
    'directory_load_failed': 'ಡೈರೆಕ್ಟರಿ ಲೋಡ್ ಮಾಡಲು ವಿಫಲವಾಗಿದೆ',
  };
}

extension AppTranslateExtension on String {
  String get tr => AppTranslations.tr(this);
}
