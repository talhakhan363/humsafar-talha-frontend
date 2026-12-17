// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ہمسفر';

  @override
  String get guardianAppTitle => 'ہوم';

  @override
  String get dependentAppTitle => 'زیرِ نگہداشت فرد ایپ';

  @override
  String get devRoleSwitcherTitle => 'ہمسفر — ڈیو رول سوئچر';

  @override
  String get devRoleSwitcherBody =>
      'عارضی اسکرین — اسے اصل لاگ ان (ٹاسک 1.11 / 2.5) سے تبدیل کیا جائے گا۔';

  @override
  String get continueAsGuardian => 'بطور سرپرست جاری رکھیں';

  @override
  String get continueAsDependent => 'بطور زیرِ نگہداشت فرد جاری رکھیں';

  @override
  String get welcomeScreenTitle => 'خوش آمدید';

  @override
  String get welcomeTagline => 'اپنوں کا ساتھ، ہر لمحہ';

  @override
  String get welcomeWhoIsUsingPrompt => 'اس فون کو کون استعمال کر رہا ہے؟';

  @override
  String get welcomeGuardianCardTitle => 'میں ایک سرپرست ہوں';

  @override
  String get welcomeGuardianCardSubtitle => 'میں کسی کا خیال رکھتا ہوں';

  @override
  String get welcomeDependentCardTitle => 'میں ایک زیرِ نگہداشت فرد ہوں';

  @override
  String get welcomeDependentCardSubtitle => 'کوئی میرا خیال رکھتا ہے';

  @override
  String get welcomeAlreadyHaveAccountPrompt => 'پہلے سے اکاؤنٹ ہے؟';

  @override
  String get guardianHomePlaceholder =>
      'سرپرست ہوم اسکرین کی جگہ نما۔\nاصل ڈیش بورڈ مواد فیز 2 سے شامل ہوگا۔';

  @override
  String get switchModeTooltip => 'موڈ تبدیل کریں (صرف ڈیو)';

  @override
  String get switchToStandardView => 'معیاری ویو پر جائیں';

  @override
  String get switchToAccessibleView => 'بڑے حروف، ہائی کنٹراسٹ ویو پر جائیں';

  @override
  String get previewLoginLink => 'پیش منظر: لاگ ان اسکرین (ٹاسک 1.11)';

  @override
  String get previewRegisterLink => 'پیش منظر: رجسٹر اسکرین (ٹاسک 1.11)';

  @override
  String get registerScreenTitle => 'اکاؤنٹ بنائیں';

  @override
  String get loginScreenTitle => 'لاگ ان';

  @override
  String get guardianVerificationTitle => 'سرپرست کی تصدیق';

  @override
  String get dependentKycTitle => 'زیرِ نگہداشت فرد کی تصدیق';

  @override
  String get fullNameLabel => 'پورا نام';

  @override
  String get emailLabel => 'ای میل';

  @override
  String get phoneLabel => 'فون نمبر';

  @override
  String get passwordLabel => 'پاس ورڈ';

  @override
  String get confirmPasswordLabel => 'پاس ورڈ کی تصدیق کریں';

  @override
  String get showPasswordTooltip => 'پاس ورڈ دکھائیں';

  @override
  String get hidePasswordTooltip => 'پاس ورڈ چھپائیں';

  @override
  String get registeringAsLabel => 'بطور رجسٹر ہو رہے ہیں';

  @override
  String get roleGuardianOption => 'سرپرست';

  @override
  String get roleDependentOption => 'زیرِ نگہداشت فرد';

  @override
  String get registerButton => 'رجسٹر کریں';

  @override
  String get loginButton => 'لاگ ان کریں';

  @override
  String get alreadyHaveAccountPrompt => 'پہلے سے اکاؤنٹ ہے؟ لاگ ان کریں';

  @override
  String get dontHaveAccountPrompt => 'اکاؤنٹ نہیں ہے؟ رجسٹر کریں';

  @override
  String get fieldRequiredError => 'یہ خانہ ضروری ہے';

  @override
  String get invalidEmailError => 'درست ای میل ایڈریس درج کریں';

  @override
  String get passwordTooShortError => 'پاس ورڈ کم از کم 8 حروف کا ہونا چاہیے';

  @override
  String get passwordTooWeakError =>
      'پاس ورڈ میں کم از کم ایک حرف اور ایک ہندسہ ہونا ضروری ہے';

  @override
  String get passwordsDoNotMatchError => 'پاس ورڈ مماثل نہیں ہیں';

  @override
  String get invalidPhoneError =>
      'درست پاکستانی فون نمبر درج کریں (مثلاً 03XXXXXXXXX)';

  @override
  String get invalidCnicError =>
      'شناختی کارڈ نمبر اس فارمیٹ میں درج کریں: XXXXX-XXXXXXX-X';

  @override
  String get cnicLabel => 'شناختی کارڈ نمبر';

  @override
  String get cnicHint => 'XXXXX-XXXXXXX-X';

  @override
  String get sendOtpButton => 'OTP بھیجیں';

  @override
  String get otpSentDummyMessage =>
      'OTP بھیج دیا گیا (نمائشی — ٹاسک 1.11 صرف یو آئی)';

  @override
  String get otpLabel => 'OTP درج کریں';

  @override
  String get verifyAndContinueButton => 'تصدیق کریں اور جاری رکھیں';

  @override
  String get noLivenessRequiredNote =>
      'سرپرست کی تصدیق کے لیے لائیونیس تصویر درکار نہیں۔';

  @override
  String get captureLivenessButton => 'لائیونیس تصویر لیں';

  @override
  String get livenessCapturedConfirmation =>
      'لائیونیس تصویر لے لی گئی (نمائشی)';

  @override
  String get submitForVerificationButton => 'تصدیق کے لیے بھیجیں';

  @override
  String get genericValidationError =>
      'براہ کرم خانے چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get cantReachServerError =>
      'سرور تک رسائی نہیں ہو سکی۔ اپنا انٹرنیٹ چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get retryButton => 'دوبارہ کوشش کریں';

  @override
  String get tryAgainButton => 'دوبارہ کوشش کریں';

  @override
  String get goToLoginButton => 'لاگ ان پر جائیں';

  @override
  String get cancelButton => 'منسوخ کریں';

  @override
  String get saveButtonLabel => 'محفوظ کریں';

  @override
  String get exitAppConfirmTitle => 'ایپ بند کریں؟';

  @override
  String get exitAppConfirmBody => 'کیا آپ واقعی ہمسفر ایپ بند کرنا چاہتے ہیں؟';

  @override
  String get exitAppButtonLabel => 'بند کریں';

  @override
  String get yesLabel => 'جی ہاں';

  @override
  String get notYetLabel => 'ابھی نہیں';

  @override
  String get primaryRoleLabel => 'پرائمری';

  @override
  String get secondaryRoleLabel => 'سیکنڈری';

  @override
  String get primaryGuardianFullLabel => 'پرائمری سرپرست';

  @override
  String get secondaryGuardianFullLabel => 'سیکنڈری سرپرست';

  @override
  String get verifiedLabel => 'تصدیق شدہ';

  @override
  String get notVerifiedLabel => 'غیر تصدیق شدہ';

  @override
  String get guardianVerifyEitherOptionNote =>
      'دونوں میں سے کوئی ایک طریقہ اپنانا کافی ہے — آپ کو دونوں کرنے کی ضرورت نہیں۔';

  @override
  String get guardianVerifyOptionAHeader =>
      'طریقہ الف: فون OTP کے ذریعے تصدیق کریں';

  @override
  String get guardianVerifyOptionBHeader =>
      'طریقہ ب: شناختی کارڈ (CNIC) کے ذریعے تصدیق کریں';

  @override
  String get resendOtpButton => 'OTP دوبارہ بھیجیں';

  @override
  String get otpSentSnackbar => 'آپ کے رجسٹرڈ فون نمبر پر OTP بھیج دیا گیا۔';

  @override
  String get otpNotVerifiedYetSnackbar =>
      'ابھی تصدیق نہیں ہوئی — نیچے CNIC چیک آزمائیں۔';

  @override
  String get otpInvalidError =>
      'یہ کوڈ غلط ہے یا میعاد ختم ہو چکی ہے۔ دوبارہ کوشش کریں یا دوبارہ بھیجیں۔';

  @override
  String get cnicCheckFailedSnackbar =>
      'CNIC چیک ناکام ہوگیا — اوپر فون OTP آزمائیں۔';

  @override
  String get openingCameraLabel => 'کیمرہ کھل رہا ہے...';

  @override
  String get lostRegistrationDetailsError =>
      'آپ کی رجسٹریشن کی تفصیلات محفوظ نہیں رہیں (یہ اس وقت ہوتا ہے جب ایپ بند ہو جائے)۔ جاری رکھنے کے لیے دوبارہ رجسٹر کریں۔';

  @override
  String get kycInvalidCredentialsError =>
      'آپ کے اکاؤنٹ کی تفصیلات میں کچھ غلط ہے - براہ کرم دوبارہ رجسٹر کریں۔';

  @override
  String get kycAlreadyVerifiedError =>
      'آپ کی تصدیق پہلے ہی ہو چکی ہے۔ سرپرست کے لنک کرنے کے بعد لاگ ان کرنے کی کوشش کریں۔';

  @override
  String get cnicAlreadyRegisteredError =>
      'یہ شناختی کارڈ نمبر پہلے ہی کسی اور اکاؤنٹ سے رجسٹرڈ ہے۔';

  @override
  String get kycValidationError =>
      'براہ کرم CNIC اور تصویر چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get kycVerifiedWaitingDefaultMessage =>
      'تصدیق ہوگئی۔ آپ کے پرائمری سرپرست کے لنک کرنے کا انتظار ہے۔';

  @override
  String get shareIdWithGuardianLabel =>
      'یہ ID اپنے سرپرست کے ساتھ شیئر کریں تاکہ وہ آپ کو لنک کر سکیں:';

  @override
  String get kycVerifiedActiveDefaultMessage =>
      'آپ کی تصدیق ہو چکی ہے اور اکاؤنٹ فعال ہے۔';

  @override
  String get kycPendingDefaultMessage =>
      'ابھی زیرِ التوا ہے - براہ کرم دوبارہ جمع کروائیں۔';

  @override
  String get kycFailedDefaultMessage =>
      'تصدیق ناکام ہوگئی - براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get cancelRegistrationButton => 'رجسٹریشن منسوخ کریں';

  @override
  String get abandonKycConfirmTitle => 'یہ رجسٹریشن منسوخ کریں؟';

  @override
  String get abandonKycConfirmBody =>
      'آپ کو دوبارہ شروع سے رجسٹر کرنا ہوگا۔ ابھی تک کسی اکاؤنٹ میں کچھ محفوظ نہیں ہوا۔';

  @override
  String get abandonKycButtonLabel => 'رجسٹریشن منسوخ کریں';

  @override
  String get inviteCodeOptionalLabel => 'دعوتی کوڈ (اختیاری)';

  @override
  String get inviteCodeHelperText =>
      'صرف اس صورت میں جب کسی پرائمری سرپرست نے آپ کو سیکنڈری سرپرست کے طور پر مدعو کیا ہو۔';

  @override
  String get roleLockedToGuardianNote =>
      'دعوتی کوڈ درج ہونے پر کردار سرپرست تک محدود ہے۔';

  @override
  String get inviteInvalidError => 'یہ دعوتی کوڈ درست نہیں ہے۔';

  @override
  String get inviteExpiredError =>
      'اس دعوتی کوڈ کی میعاد ختم ہو چکی ہے - نیا کوڈ طلب کریں۔';

  @override
  String get inviteNotForYouRegisterError =>
      'یہ دعوت کسی اور فون نمبر پر بھیجی گئی تھی - وہی نمبر استعمال کریں جس پر یہ بھیجی گئی تھی۔';

  @override
  String get guardianCapReachedError =>
      'اس زیرِ نگہداشت فرد کے پاس پہلے ہی زیادہ سے زیادہ 3 سرپرست موجود ہیں۔';

  @override
  String get emailAlreadyRegisteredError =>
      'یہ ای میل پہلے ہی رجسٹرڈ ہے۔ اس کے بجائے لاگ ان کرنے کی کوشش کریں۔';

  @override
  String get phoneAlreadyRegisteredError => 'یہ فون نمبر پہلے ہی رجسٹرڈ ہے۔';

  @override
  String get accountAlreadyRegisteredError =>
      'یہ اکاؤنٹ پہلے سے موجود ہے۔ اس کے بجائے لاگ ان کرنے کی کوشش کریں۔';

  @override
  String get invalidCredentialsError => 'غلط ای میل یا پاس ورڈ۔';

  @override
  String get accountNotActivatedError =>
      'آپ کا اکاؤنٹ ابھی فعال نہیں ہوا — KYC مکمل کریں اور اپنے سرپرست کے لنک کرنے کا انتظار کریں۔';

  @override
  String get haveInviteCodeButton => 'دعوتی کوڈ ہے؟';

  @override
  String get linkADependentLabel => 'زیرِ نگہداشت فرد کو جوڑیں';

  @override
  String get noDependentsLinkedMessage =>
      'آپ ابھی تک کسی زیرِ نگہداشت فرد سے لنک نہیں ہیں۔ شروع کرنے کے لیے نیچے \"زیرِ نگہداشت فرد لنک کریں\" کا استعمال کریں۔';

  @override
  String get kycStatusPrefixLabel => 'KYC';

  @override
  String get accountActiveLabel => 'فعال';

  @override
  String get accountNotActiveLabel => 'ابھی فعال نہیں';

  @override
  String get kycStatusPending => 'زیرِ التوا';

  @override
  String get kycStatusVerified => 'تصدیق شدہ';

  @override
  String get kycStatusFailed => 'ناکام';

  @override
  String get linkDependentInstructions =>
      'زیرِ نگہداشت فرد سے ان کی \"میری آئی ڈی\" اسکرین پر دکھائی گئی ID مانگیں، پھر اسے نیچے درج کریں، یا ان کا QR کوڈ اسکین کریں۔';

  @override
  String get dependentIdLabel => 'زیرِ نگہداشت فرد کی ID';

  @override
  String get linkButton => 'لنک کریں';

  @override
  String get scanQrCodeButtonLabel => 'QR کوڈ اسکین کریں';

  @override
  String get scanDependentQrTitle => 'زیرِ نگہداشت فرد کا QR کوڈ اسکین کریں';

  @override
  String get scanDependentQrInstructions =>
      'زیرِ نگہداشت فرد کی \"میری آئی ڈی\" اسکرین پر موجود QR کوڈ کی طرف کیمرہ کریں۔';

  @override
  String get cameraPermissionDeniedMessage =>
      'QR کوڈ اسکین کرنے کے لیے کیمرے کی اجازت درکار ہے۔';

  @override
  String get linkedSuccessSnackbar =>
      'لنک ہوگیا! اب آپ اپنی ہوم اسکرین پر یہ زیرِ نگہداشت فرد دیکھ سکتے ہیں۔';

  @override
  String get guardianNotVerifiedLinkError =>
      'زیرِ نگہداشت فرد لنک کرنے سے پہلے آپ کو اپنے اکاؤنٹ کی تصدیق کرنی ہوگی۔';

  @override
  String get secondaryCannotLinkError =>
      'صرف پرائمری سرپرست ہی زیرِ نگہداشت فرد لنک کر سکتا ہے - آپ کا اکاؤنٹ سیکنڈری ہے۔';

  @override
  String get dependentNotFoundError =>
      'اس ID کے ساتھ کوئی اکاؤنٹ نہیں ملا - دوبارہ چیک کریں اور کوشش کریں۔';

  @override
  String get alreadyLinkedError => 'آپ پہلے ہی اس زیرِ نگہداشت فرد سے لنک ہیں۔';

  @override
  String get primaryAlreadyExistsError =>
      'اس زیرِ نگہداشت فرد کا پہلے ہی ایک پرائمری سرپرست موجود ہے۔';

  @override
  String get yourRoleLabel => 'آپ کا کردار:';

  @override
  String get kycStatusColonLabel => 'KYC حیثیت:';

  @override
  String get accountActiveColonLabel => 'اکاؤنٹ فعال:';

  @override
  String get linkedGuardiansHeader => 'لنک شدہ سرپرست';

  @override
  String get inviteASecondaryButton => 'سیکنڈری سرپرست کو مدعو کریں';

  @override
  String get managePermissionsButton => 'اجازتیں منظم کریں';

  @override
  String get myAccessButton => 'میری رسائی';

  @override
  String get invitePhoneInstructions =>
      'سیکنڈری سرپرست کا فون نمبر درج کریں۔ انہیں اس سے بننے والا کوڈ درکار ہوگا۔';

  @override
  String get sendInviteButton => 'دعوت بھیجیں';

  @override
  String get guardianNotVerifiedGenericError =>
      'پہلے اپنے اکاؤنٹ کی تصدیق کرنی ہوگی۔';

  @override
  String get notPrimaryGuardianError =>
      'آپ اس زیرِ نگہداشت فرد کے پرائمری سرپرست نہیں ہیں۔';

  @override
  String get inviteeNotEligibleError =>
      'اس نمبر کو مدعو نہیں کیا جا سکتا (یہ پہلے سے کسی اکاؤنٹ سے منسلک ہو سکتا ہے، یا یہ خود زیرِ نگہداشت فرد کا نمبر ہو سکتا ہے)۔';

  @override
  String get invitePhoneValidationError =>
      'براہ کرم فون نمبر چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String inviteCreatedMessage(int days) {
    return 'دعوت بن گئی - $days دن کے لیے درست ہے۔ یہ کوڈ ان کے ساتھ شیئر کریں:';
  }

  @override
  String get copyCodeButton => 'کوڈ کاپی کریں';

  @override
  String get copiedSnackbar => 'کاپی ہوگیا۔';

  @override
  String get inviteShareFooterNote =>
      'وہ رجسٹریشن کے دوران یہ درج کریں گے (اگر نئے ہیں) یا \"دعوتی کوڈ ہے؟\" اسکرین پر (اگر پہلے سے سیکنڈری اکاؤنٹ رکھتے ہیں)۔';

  @override
  String get noSecondariesYetMessage =>
      'ابھی تک کوئی سیکنڈری سرپرست نہیں ہے - پہلے ایک کو مدعو کریں۔';

  @override
  String get secondaryNotFoundError =>
      'وہ سرپرست اب اس زیرِ نگہداشت فرد سے لنک نہیں ہے۔';

  @override
  String get moduleLiveLocation => 'لائیو لوکیشن';

  @override
  String get moduleHealthRecords => 'صحت کا ریکارڈ';

  @override
  String get moduleCommunication => 'رابطہ';

  @override
  String get moduleEmergencyAlerts => 'ایمرجنسی الرٹس';

  @override
  String get moduleCameraViewing => 'کیمرہ دیکھنا';

  @override
  String get moduleMedicationManagement => 'دوا کا انتظام';

  @override
  String get roleColonLabel => 'کردار:';

  @override
  String get notLinkedToDependentError =>
      'آپ اس زیرِ نگہداشت فرد سے لنک نہیں ہیں۔';

  @override
  String get acceptAnInviteTitle => 'دعوت قبول کریں';

  @override
  String get pasteInviteCodeInstructions =>
      'وہ دعوتی کوڈ پیسٹ کریں جو پرائمری سرپرست نے آپ کے ساتھ شیئر کیا۔';

  @override
  String get inviteCodeLabel => 'دعوتی کوڈ';

  @override
  String get acceptButton => 'قبول کریں';

  @override
  String get inviteAcceptedSnackbar =>
      'قبول ہوگیا! یہ زیرِ نگہداشت فرد اب آپ کی ہوم اسکرین پر نظر آئے گا۔';

  @override
  String get primaryCannotAcceptInviteError =>
      'پرائمری سرپرست اکاؤنٹ سیکنڈری دعوت قبول نہیں کر سکتا۔';

  @override
  String get inviteNotForYouAcceptError =>
      'یہ کوڈ آپ کے اکاؤنٹ کے نمبر سے مختلف نمبر پر بھیجا گیا تھا۔';

  @override
  String get liveMapButton => 'لائیو میپ';

  @override
  String get noLocationYetMessage => 'ابھی تک کوئی مقام موصول نہیں ہوا۔';

  @override
  String get justNowLabel => 'ابھی ابھی';

  @override
  String lastSeenMinutesMessage(int minutes) {
    return 'آخری بار $minutes منٹ پہلے دیکھا گیا';
  }

  @override
  String get locationStaleWarning => 'یہ مقام پرانا ہو سکتا ہے۔';

  @override
  String get zoneStatusInside => 'محفوظ زون کے اندر';

  @override
  String get zoneStatusOutside => 'تمام محفوظ زونز سے باہر';

  @override
  String get zoneStatusNoZones => 'ابھی تک کوئی محفوظ زون سیٹ اپ نہیں ہوا';

  @override
  String get zoneStatusUnknown => 'مقام کی حیثیت نامعلوم ہے';

  @override
  String get moduleAccessDeniedLiveMapError =>
      'آپ کو اس زیرِ نگہداشت فرد کا مقام دیکھنے کی اجازت نہیں ہے۔';

  @override
  String get locationSharingActiveLabel => 'مقام کا اشتراک: فعال';

  @override
  String get locationPermissionNeededMessage =>
      'آپ کے سرپرست کو آپ کا مقام دیکھنے کے لیے لوکیشن کی اجازت درکار ہے۔';

  @override
  String get grantLocationPermissionButton => 'اجازت دیں';

  @override
  String get locationPermissionDeniedForeverMessage =>
      'لوکیشن کی اجازت مستقل طور پر مسترد کر دی گئی ہے۔ براہ کرم اسے اپنے فون کی سیٹنگز سے فعال کریں۔';

  @override
  String get locationServiceDisabledMessage =>
      'اپنا مقام شیئر کرنے کے لیے براہ کرم اپنے فون کی سیٹنگز میں لوکیشن سروسز آن کریں۔';

  @override
  String get openSettingsButton => 'سیٹنگز کھولیں';

  @override
  String get notNowButton => 'ابھی نہیں';

  @override
  String get fullScreenAlarmPermissionTitle => 'فل اسکرین الرٹس کی اجازت دیں';

  @override
  String get fullScreenAlarmPermissionBody =>
      'ریموٹ الارم اور کالز کو بجنے اور فون لاک ہونے کے باوجود اسکرین جگانے کے لیے فل اسکرین الرٹس درکار ہیں۔ براہ کرم اپنے فون کی سیٹنگز میں اسے اجازت دیں۔';

  @override
  String get dependentHomeTitle => 'ہوم';

  @override
  String dependentHomeGreeting(String name) {
    return 'السلام علیکم، $name';
  }

  @override
  String get panicButtonLabel => 'مدد';

  @override
  String get panicButtonSubtitle => 'مدد کے لیے دبائیں';

  @override
  String get iAmOkButtonLabel => 'میں ٹھیک ہوں';

  @override
  String get myMedicineButtonLabel => 'میری دوا';

  @override
  String nextWellnessCheckMessage(String time) {
    return 'اگلی جانچ: $time';
  }

  @override
  String get noWellnessCheckScheduledMessage => 'کوئی ویلنیس چیک شیڈول نہیں ہے';

  @override
  String get wellnessCheckDueNowLabel =>
      'چیک اب واجب ہے — جواب دینے کے لیے دبائیں';

  @override
  String nextMedicationMessage(String drug, String time) {
    return 'اگلی دوا: $drug، $time بجے';
  }

  @override
  String medicineDueNowSubtitle(String drug, String dosage, String time) {
    return '$drug $dosage · $time کو واجب';
  }

  @override
  String get noMedicationScheduledMessage => 'کوئی دوا شیڈول نہیں ہے';

  @override
  String get panicScreenTitle => 'مدد';

  @override
  String get panicNeedHelpTitle => 'مدد چاہیے؟';

  @override
  String get panicHoldInstructions => 'بٹن کو 2 سیکنڈ تک دبائے رکھیں';

  @override
  String get panicHoldButtonLabel => 'دبائے رکھیں';

  @override
  String get panicHoldButtonSubtitle => 'مدد بھیجنے کے لیے';

  @override
  String get panicHoldButtonSemanticsLabel =>
      'اپنے سرپرستوں کو مدد بھیجنے کے لیے 2 سیکنڈ تک دبائے رکھیں';

  @override
  String get panicSendingLabel => 'الرٹ بھیجا جا رہا ہے...';

  @override
  String get panicAllGuardiansToldNote =>
      'آپ کے تمام سرپرستوں کو فوراً بتا دیا جائے گا۔';

  @override
  String get panicHoldStopsAccidentNote =>
      'دبائے رکھنے سے غلطی سے الرٹ نہیں جاتا۔';

  @override
  String get panicHelpIsComingTitle => 'مدد آ رہی ہے';

  @override
  String panicToldCountMessage(int count) {
    return 'ہم نے $count سرپرست کو بتا دیا';
  }

  @override
  String panicTriggeredAtMessage(String time) {
    return '$time بجے';
  }

  @override
  String panicAcknowledgedAtMessage(String time) {
    return '$time پر سرپرست نے دیکھ لیا';
  }

  @override
  String get panicWaitingForAckMessage => 'سرپرست کے دیکھنے کا انتظار ہے';

  @override
  String get panicEscalatedMessage => 'یہ آپ کے ایمرجنسی رابطے تک پہنچ گیا ہے۔';

  @override
  String get panicAutoEscalateNote =>
      'اگر 5 منٹ میں کوئی جواب نہ دے تو آپ کے ایمرجنسی رابطے کو بتایا جائے گا۔';

  @override
  String get iAmSafeNowButton => 'میں اب محفوظ ہوں';

  @override
  String get panicResolvedSnackbar =>
      'محفوظ کے طور پر نشان زد کر دیا گیا۔ خوشی ہوئی کہ آپ ٹھیک ہیں۔';

  @override
  String get panicTriggerFailedSnackbar =>
      'الرٹ نہیں بھیجا جا سکا۔ اپنا کنکشن چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get panicResolveFailedSnackbar =>
      'آپ کو محفوظ نشان زد نہیں کیا جا سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get wellnessCheckScreenTitle => 'خیریت کی جانچ';

  @override
  String get areYouOkTitle => 'کیا آپ ٹھیک ہیں؟';

  @override
  String get familyCheckingOnYouMessage =>
      'آپ کے گھر والے آپ کی خیریت پوچھ رہے ہیں';

  @override
  String answerWithinMessage(String time) {
    return '$time کے اندر جواب دیں';
  }

  @override
  String get yesIAmOkButton => 'جی ہاں، میں ٹھیک ہوں';

  @override
  String get iNeedHelpButton => 'مجھے مدد چاہیے';

  @override
  String get iNeedHelpOpensPanicNote =>
      '\'مجھے مدد چاہیے\' مدد اسکرین کھولتا ہے۔';

  @override
  String get noAnswerGuardianToldNote =>
      'جواب نہ دیا تو ← آپ کے سرپرست کو بتایا جائے گا۔';

  @override
  String get noWellnessCheckPendingMessage =>
      'ابھی کوئی ویلنیس چیک جواب کا منتظر نہیں ہے۔';

  @override
  String get wellnessCheckTimeUpNote =>
      'وقت ختم ہوگیا — آپ کے سرپرست کو مطلع کیا جا سکتا ہے۔ آپ اب بھی نیچے جواب دے سکتے ہیں۔';

  @override
  String get wellnessCheckRespondedSnackbar =>
      'شکریہ — ٹھیک کے طور پر نشان زد کر دیا گیا۔';

  @override
  String get wellnessCheckRespondFailedSnackbar =>
      'آپ کا جواب نہیں بھیجا جا سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get medicationScreenTitle => 'میری دوا';

  @override
  String get medicineStep1OfTwoLabel => 'میں نے دوا لے لی · مرحلہ 1 از 2';

  @override
  String get noMedicineDueMessage => 'ابھی کوئی دوا کا وقت نہیں ہے۔';

  @override
  String get medicineTimePromptTitle => 'آپ کی دوا کا وقت ہوگیا ہے';

  @override
  String medicineTimePromptMessage(String drug, String dosage) {
    return '$drug ($dosage) — کیا آپ نے لے لی؟';
  }

  @override
  String get medicineTookItButtonLabel => 'میں نے لے لی';

  @override
  String get medicineConfirmTitle => 'تصدیق کریں کہ آپ نے لی ہے';

  @override
  String medicineConfirmMessage(String drug, String dosage) {
    return 'براہ کرم تصدیق کریں: $drug ($dosage)';
  }

  @override
  String medicineConfirmExpiresNote(String time) {
    return 'یہ تصدیق $time میں ختم ہوجائے گی';
  }

  @override
  String get medicineConfirmButtonLabel => 'جی ہاں، لے لی';

  @override
  String get medicineConfirmExpiredMessage => 'تصدیق کا وقت ختم ہوگیا۔';

  @override
  String get medicineTryAgainButtonLabel => 'دوبارہ کوشش کریں';

  @override
  String get medicineTakenTitle => 'لی گئی کے طور پر نشان زد';

  @override
  String medicineTakenMessage(String drug) {
    return '$drug کو لی گئی کے طور پر نشان زد کر دیا گیا ہے۔';
  }

  @override
  String get medicineDoneButtonLabel => 'ہوگیا';

  @override
  String get medicineConfirmRequestFailedSnackbar =>
      'تصدیق شروع نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get medicineConfirmFailedSnackbar =>
      'تصدیق نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get medicationScheduleButton => 'دوا کا شیڈول';

  @override
  String get wellnessScheduleButton => 'ویلنیس چیک شیڈول';

  @override
  String get medicationScheduleScreenTitle => 'دوا کا شیڈول';

  @override
  String get wellnessScheduleScreenTitle => 'ویلنیس چیک شیڈول';

  @override
  String get careSchedulesButton => 'نگہداشت کا شیڈول';

  @override
  String get careSchedulesScreenTitle => 'نگہداشت کا شیڈول';

  @override
  String get medicinesTabLabel => 'ادویات';

  @override
  String get wellnessChecksTabLabel => 'ویلنیس چیکس';

  @override
  String get noMedicationSchedulesMessage =>
      'ابھی تک کوئی دوا شیڈول نہیں کی گئی۔';

  @override
  String get noWellnessSchedulesMessage =>
      'ابھی تک کوئی ویلنیس چیک کا وقت شیڈول نہیں کیا گیا۔';

  @override
  String get useDefaultScheduleButton =>
      'ڈیفالٹ شیڈول استعمال کریں (صبح 8، دوپہر 2، رات 8)';

  @override
  String get medicationManagementDeniedNote =>
      'آپ کو دوا کا انتظام کرنے کی اجازت نہیں ہے۔ پرائمری سرپرست سے پوچھیں۔';

  @override
  String get wellnessManagementDeniedNote =>
      'آپ کو ویلنیس چیک کا انتظام کرنے کی اجازت نہیں ہے۔ پرائمری سرپرست سے پوچھیں۔';

  @override
  String get drugNameFieldLabel => 'دوا کا نام';

  @override
  String get dosageFieldLabel => 'خوراک';

  @override
  String get timeFieldLabel => 'وقت';

  @override
  String get frequencyFieldLabel => 'تکرار';

  @override
  String get dailyLabel => 'روزانہ';

  @override
  String get weeklyLabel => 'ہفتہ وار';

  @override
  String get gracePeriodFieldLabel => 'رعایتی وقت (منٹ)';

  @override
  String gracePeriodMinutesMessage(int minutes) {
    return 'رعایتی وقت: $minutes منٹ';
  }

  @override
  String get addMedicationScheduleTitle => 'دوا شامل کریں';

  @override
  String get editMedicationScheduleTitle => 'دوا میں ترمیم کریں';

  @override
  String get addWellnessCheckTitle => 'چیک کا وقت شامل کریں';

  @override
  String get editWellnessCheckTitle => 'چیک کے وقت میں ترمیم کریں';

  @override
  String get scheduleSavedSnackbar => 'محفوظ ہوگیا۔';

  @override
  String get scheduleSaveFailedSnackbar =>
      'محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get scheduleUpdateFailedSnackbar =>
      'اپڈیٹ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get weeklyDaysRequiredError =>
      'ہفتہ وار شیڈول کے لیے کم از کم ایک دن منتخب کریں۔';

  @override
  String get wellnessLimitReachedError =>
      'آپ زیادہ سے زیادہ 3 ویلنیس چیک کے اوقات رکھ سکتے ہیں۔';

  @override
  String get wellnessTimeExistsError => 'اس وقت پر پہلے سے ایک چیک موجود ہے۔';

  @override
  String get dayMonLabel => 'پیر';

  @override
  String get dayTueLabel => 'منگل';

  @override
  String get dayWedLabel => 'بدھ';

  @override
  String get dayThuLabel => 'جمعرات';

  @override
  String get dayFriLabel => 'جمعہ';

  @override
  String get daySatLabel => 'ہفتہ';

  @override
  String get daySunLabel => 'اتوار';

  @override
  String get goBackButtonLabel => 'واپس جائیں';

  @override
  String get alertTypePanic => 'مدد الرٹ';

  @override
  String get alertTypeMissedDose => 'دوا چھوٹ گئی';

  @override
  String get alertTypeWellnessCheck => 'خیریت کا جواب نہیں آیا';

  @override
  String get alertTypeGeofenceBreach => 'محفوظ علاقے سے باہر';

  @override
  String get alertTypeLowBattery => 'بیٹری کم ہے';

  @override
  String get alertTypeDeviceOffline => 'فون آف لائن ہے';

  @override
  String get alertTypeExternalContact => 'ایمرجنسی رابطہ الرٹ';

  @override
  String get alertTypeAlarmStopped => 'الارم بند ہوگیا';

  @override
  String get alertTypeAlarmEnded => 'الارم ختم ہوگیا';

  @override
  String get alertTypeRemoteAlarm => 'ریموٹ الارم بجا';

  @override
  String get alertTypeAppointmentUpdate => 'اپوائنٹمنٹ اپ ڈیٹ';

  @override
  String get alertTypeAppointmentReminder => 'اپوائنٹمنٹ کی یاد دہانی';

  @override
  String get alertTypeBookingUpdate => 'بکنگ اپ ڈیٹ';

  @override
  String get alertTypeCameraView => 'کوئی کیمرہ دیکھ رہا ہے';

  @override
  String get alertTypeMissedCall => 'چھوٹی ہوئی کال';

  @override
  String get externalContactSentTitle => 'ایمرجنسی رابطے کو پیغام بھیج دیا گیا';

  @override
  String get externalContactNoContactTitle =>
      'کوئی ایمرجنسی رابطہ محفوظ نہیں ہے';

  @override
  String get externalContactFailedTitle =>
      'ایمرجنسی رابطے تک نہیں پہنچا جا سکا';

  @override
  String get alertTypeGeneric => 'الرٹ';

  @override
  String get tierLevel1PrimaryLabel => 'درجہ 1 · پرائمری';

  @override
  String get tierLevel2SecondaryLabel => 'درجہ 2 · سیکنڈری';

  @override
  String get tierLevel3SmsLabel => 'درجہ 3 · ایس ایم ایس بھیج دیا گیا';

  @override
  String get alertsScreenTitle => 'الرٹس';

  @override
  String get dependentNoticesScreenTitle => 'اطلاعات';

  @override
  String alertsOpenTabLabel(int count) {
    return 'کھلے ($count)';
  }

  @override
  String get alertsSeenTabLabel => 'دیکھے گئے';

  @override
  String alertsNoticesTabLabel(int count) {
    return 'اطلاعات ($count)';
  }

  @override
  String get alertsEmptyOpenMessage => 'کوئی کھلا الرٹ نہیں ہے۔';

  @override
  String get alertsEmptySeenMessage => 'ابھی تک کوئی دیکھا گیا الرٹ نہیں ہے۔';

  @override
  String get alertsEmptyNoticesMessage => 'ابھی تک کوئی اطلاع نہیں ہے۔';

  @override
  String get clearAllNoticesButton => 'سب صاف کریں';

  @override
  String get clearAllNoticesConfirmTitle =>
      'اس فون پر موجود تمام اطلاعات صاف کر دیں؟';

  @override
  String get clearAllNoticesConfirmBody => 'یہ سرور پر محفوظ رہیں گی۔';

  @override
  String get clearButtonLabel => 'صاف کریں';

  @override
  String get iveSeenItButton => 'میں نے دیکھ لیا';

  @override
  String get seenStopsChainTitle => 'دیکھ لینے سے سلسلہ رک جاتا ہے';

  @override
  String get seenStopsChainBody =>
      'پرائمری ← سیکنڈری (5 منٹ) ← ایس ایم ایس (5 منٹ)';

  @override
  String get acknowledgeFailedSnackbar =>
      'دیکھا گیا کے طور پر نشان زد نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get needsAttentionHeader => 'توجہ درکار ہے';

  @override
  String get seeAllLabel => 'سب دیکھیں';

  @override
  String get panicBannerTitle => 'مدد الرٹ';

  @override
  String panicBannerBody(String name, String time) {
    return '$name نے مدد مانگی · $time';
  }

  @override
  String get openButtonLabel => 'کھولیں';

  @override
  String get missedDoseScreenTitle => 'دوا چھوٹ گئی';

  @override
  String missedDoseBannerTitle(String name, String drug) {
    return '$name نے $drug نہیں لی';
  }

  @override
  String get whatHappensNextHeader => 'آگے کیا ہوگا';

  @override
  String get missedDoseStepYouToldLabel => 'آپ کو بتایا گیا (پرائمری)';

  @override
  String get missedDoseStepSecondaryLabel =>
      'نہ دیکھنے پر سیکنڈری کو بتایا جائے گا';

  @override
  String get missedDoseStepSmsLabel =>
      'نہ دیکھنے پر ایمرجنسی رابطے کو ایس ایم ایس';

  @override
  String get giveMoreTimeButton => 'مزید وقت دیں (+30 منٹ)';

  @override
  String get tellOtherGuardiansButton => 'دوسرے سرپرستوں کو ابھی بتائیں';

  @override
  String callButtonLabel(String name) {
    return '$name کو کال کریں';
  }

  @override
  String get tappingCountsAsSeenNote =>
      'کوئی بھی آپشن دبانا \"دیکھ لیا\" شمار ہوگا۔';

  @override
  String get extendSuccessSnackbar => '30 منٹ مزید دے دیے گئے۔';

  @override
  String extendSuccessWithDeadlineSnackbar(String name, String time) {
    return '$name کے پاس $time تک وقت ہے۔';
  }

  @override
  String escalateSuccessSnackbar(int count) {
    return '$count سیکنڈری سرپرست کو مطلع کر دیا گیا۔';
  }

  @override
  String get escalateNoSecondarySnackbar =>
      'ابھی کوئی سیکنڈری سرپرست الرٹس نہیں دیکھ سکتا۔';

  @override
  String get doseAlreadyResolvedMessage => 'یہ الرٹ پہلے ہی حل ہو چکا ہے۔';

  @override
  String get alreadyEscalatedMessage =>
      'دوسرے سرپرستوں کو پہلے ہی بتا دیا گیا ہے۔';

  @override
  String get callFailedSnackbar => 'کال شروع نہیں ہو سکی۔';

  @override
  String get emergencySettingsScreenTitle => 'ایمرجنسی ترتیبات';

  @override
  String get emergencySettingsButton => 'ایمرجنسی ترتیبات';

  @override
  String get remoteAlarmSectionTitle => 'ریموٹ الارم';

  @override
  String get primaryOnlyBadge => 'صرف پرائمری سرپرست';

  @override
  String remoteAlarmDescription(String name) {
    return '$name کے فون پر زور سے بجاتا ہے، خاموش موڈ میں بھی۔ انہیں قریب تلاش کرنے کے لیے استعمال کریں۔';
  }

  @override
  String get ringAlarmButton => 'الارم بجائیں';

  @override
  String alarmDurationLabel(int seconds) {
    return 'دورانیہ: $seconds سیکنڈ';
  }

  @override
  String get stopAlarmButton => 'الارم بند کریں';

  @override
  String get alarmAlreadyActiveMessage => 'الارم پہلے ہی بج رہا ہے۔';

  @override
  String get alarmStartFailedSnackbar =>
      'الارم شروع نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get alarmStopFailedSnackbar =>
      'الارم بند نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get notPrimaryGuardianNote =>
      'صرف پرائمری سرپرست ریموٹ الارم استعمال کر سکتا ہے اور ایمرجنسی رابطہ سیٹ کر سکتا ہے۔';

  @override
  String get emergencyContactSectionTitle => 'ایمرجنسی رابطہ';

  @override
  String get emergencyContactDescription =>
      'اگر 10 منٹ میں کوئی سرپرست الرٹ کا جواب نہ دے تو انہیں ایک ایس ایم ایس جائے گا۔';

  @override
  String get contactNameFieldLabel => 'نام';

  @override
  String get contactPhoneFieldLabel => 'فون نمبر';

  @override
  String get saveContactButton => 'رابطہ محفوظ کریں';

  @override
  String get contactSavedSnackbar => 'رابطہ محفوظ ہوگیا۔';

  @override
  String get contactSaveFailedSnackbar =>
      'رابطہ محفوظ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get noEmergencyContactMessage =>
      'ابھی تک کوئی ایمرجنسی رابطہ سیٹ نہیں کیا گیا۔';

  @override
  String get removeContactButton => 'رابطہ ہٹائیں';

  @override
  String get contactRemovedSnackbar => 'رابطہ ہٹا دیا گیا۔';

  @override
  String get contactRemoveFailedSnackbar =>
      'رابطہ نہیں ہٹایا جا سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get emergencyContactDeniedNote =>
      'آپ یہ دیکھ سکتے ہیں لیکن صرف پرائمری سرپرست اسے تبدیل کر سکتا ہے۔';

  @override
  String get alarmScreenTitle => 'الارم';

  @override
  String get alarmLookingForYouTitle => 'آپ کا سرپرست آپ کو ڈھونڈ رہا ہے';

  @override
  String alarmScreenSubtitle(String name, String remaining) {
    return 'آپ کے سرپرست کا الارم · $remaining باقی';
  }

  @override
  String get defaultGuardianLabel => 'آپ کے سرپرست';

  @override
  String get stopAlarmButtonLabel => 'الارم بند کریں';

  @override
  String callAlarmGuardianButton(String name) {
    return '$name کو کال کریں';
  }

  @override
  String get stopAlarmFailedSnackbar =>
      'الارم بند نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get noActiveAlarmMessage => 'ابھی کوئی الارم نہیں بج رہا۔';

  @override
  String get messagesScreenTitle => 'پیغامات';

  @override
  String get noConversationsYetMessage => 'ابھی تک کوئی گفتگو نہیں۔';

  @override
  String get noMessagesYetPreview => 'ابھی تک کوئی پیغام نہیں';

  @override
  String get urgentVoiceMessageLabel => 'فوری صوتی پیغام';

  @override
  String get loadEarlierMessagesButton => 'پرانے پیغامات دیکھیں';

  @override
  String get startConversationMessage => 'ابھی تک کوئی پیغام نہیں۔ سلام کہیں!';

  @override
  String get messageInputHint => 'پیغام لکھیں';

  @override
  String get messageSendTooltip => 'بھیجیں';

  @override
  String get sendingLabel => 'بھیجا جا رہا ہے…';

  @override
  String get notSentTapToRetryLabel =>
      'نہیں بھیجا گیا · دوبارہ کوشش کے لیے دبائیں';

  @override
  String get readLabel => 'پڑھ لیا';

  @override
  String get communicationAccessDeniedMessage =>
      'صرف وہ سرپرست جن کے پاس Communication تک رسائی ہے ابھی پیغام بھیج سکتے ہیں۔';

  @override
  String get messagesButtonLabel => 'پیغامات';

  @override
  String get messageButtonLabel => 'پیغام بھیجیں';

  @override
  String unreadMessagesSubtitle(int count) {
    return '$count نئے پیغام';
  }

  @override
  String get quickReplyIAmFine => 'میں ٹھیک ہوں';

  @override
  String get quickReplyCallMe => 'مجھے کال کریں';

  @override
  String get quickReplyYes => 'جی ہاں';

  @override
  String get quickReplyNo => 'نہیں';

  @override
  String get recordUrgentVoiceSheetTitle => 'فوری صوتی پیغام ریکارڈ کریں';

  @override
  String urgentVoiceWarningMessage(String peerName) {
    return 'یہ $peerName کے فون پر اہم الرٹ کی طرح بجے گا، خاموش موڈ میں بھی۔';
  }

  @override
  String get tapToStartRecordingLabel => 'ریکارڈنگ شروع کرنے کے لیے دبائیں';

  @override
  String recordingInProgressLabel(String time) {
    return 'ریکارڈ ہو رہا ہے… $time';
  }

  @override
  String get maxLengthReachedMessage => 'زیادہ سے زیادہ وقت ختم ہو گیا (2:00)۔';

  @override
  String get stopRecordingButtonLabel => 'روکیں';

  @override
  String get discardRecordingButtonLabel => 'حذف کریں';

  @override
  String get playPreviewButtonLabel => 'چلائیں';

  @override
  String get sendUrgentVoiceButtonLabel => 'بھیجیں';

  @override
  String get micPermissionDeniedMessage =>
      'صوتی پیغام ریکارڈ کرنے کے لیے مائیکروفون کی اجازت درکار ہے۔';

  @override
  String get voiceSendFailedGenericMessage =>
      'صوتی پیغام نہیں بھیجا جا سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get audioDownloadFailedMessage =>
      'صوتی پیغام لوڈ نہیں ہو سکا۔ دوبارہ کوشش کریں۔';

  @override
  String get playVoiceMessageTooltip => 'صوتی پیغام چلائیں';

  @override
  String get pauseVoiceMessageTooltip => 'صوتی پیغام روکیں';

  @override
  String get activityBookingCancelled => 'بکنگ منسوخ';

  @override
  String get activityBookingCompleted => 'بکنگ مکمل';

  @override
  String get activityBookingConfirmed => 'بکنگ کی تصدیق';

  @override
  String get activityBookingRequested => 'وزٹ کی درخواست';

  @override
  String get activityLogMenuItem => 'سرگرمی کا ریکارڈ';

  @override
  String get activityLogScreenTitle => 'سرگرمی کا ریکارڈ';

  @override
  String get activityOrgContact => 'ادارے کو کال کی';

  @override
  String get activityFilterCallsLabel => 'کالیں';

  @override
  String get activityFilterRequestsLabel => 'درخواستیں';

  @override
  String addedByLabel(String name) {
    return '$name نے شامل کیا';
  }

  @override
  String get addAppointmentTitle => 'اپائنٹمنٹ شامل کریں';

  @override
  String get addRecordTitle => 'ریکارڈ شامل کریں';

  @override
  String get addVitalReadingTitle => 'ریڈنگ شامل کریں';

  @override
  String get allCategoriesLabel => 'سب';

  @override
  String get appointmentCancelledError =>
      'یہ اپائنٹمنٹ پہلے ہی منسوخ ہو چکی ہے۔';

  @override
  String get appointmentCancelledLabel => 'منسوخ';

  @override
  String get appointmentExistsError =>
      'اس وقت آپ کی ایک اپائنٹمنٹ پہلے سے موجود ہے۔';

  @override
  String get appointmentInPastError =>
      'گزرے ہوئے وقت کے لیے اپائنٹمنٹ شیڈول نہیں کی جا سکتی۔';

  @override
  String get appointmentNotesFieldLabel => 'نوٹس';

  @override
  String get appointmentSavedSnackbar => 'اپائنٹمنٹ محفوظ ہو گئی';

  @override
  String get appointmentsButton => 'اپائنٹمنٹس';

  @override
  String get appointmentsHistoryTabLabel => 'پچھلی';

  @override
  String get appointmentsLimitError =>
      'آپ آنے والی اپائنٹمنٹس کی حد تک پہنچ گئے ہیں۔';

  @override
  String get appointmentsScreenTitle => 'اپائنٹمنٹس';

  @override
  String get appointmentsUpcomingTabLabel => 'آنے والی';

  @override
  String get askForPriceLabel => 'فیس پوچھیں';

  @override
  String get attachFileButtonLabel => 'فائل منسلک کریں';

  @override
  String get attachFileHelperText =>
      'پی ڈی ایف، جے پی جی یا پی این جی، 10 ایم بی تک۔';

  @override
  String get removeAttachedFileTooltip => 'منسلک فائل ہٹائیں';

  @override
  String get discardChangesDialogTitle => 'تبدیلیاں مسترد کریں؟';

  @override
  String get discardChangesDialogBody =>
      'اس ریکارڈ میں کچھ تبدیلیاں محفوظ نہیں ہوئیں۔ اگر آپ ابھی گئے تو یہ ضائع ہو جائیں گی۔';

  @override
  String get discardChangesButtonLabel => 'مسترد کریں';

  @override
  String get takePhotoButtonLabel => 'تصویر لیں';

  @override
  String get bandAddressFieldLabel => 'بلوٹوتھ ایڈریس';

  @override
  String get bandAlreadyPairedMessage =>
      'اس زیرِ نگہداشت فرد کے ساتھ ایک بینڈ پہلے سے جوڑا جا چکا ہے۔';

  @override
  String get bandNameFieldLabel => 'بینڈ کا نام (اختیاری)';

  @override
  String get bandNoDataBanner =>
      'حال ہی میں کوئی ریڈنگ موصول نہیں ہوئی۔ چیک کریں کہ بینڈ آن ہے اور قریب موجود ہے۔';

  @override
  String get bandStatusLabel => 'صورتحال';

  @override
  String get bandStatusNoData => 'حالیہ ڈیٹا موجود نہیں';

  @override
  String get bandStatusNotPaired => 'جوڑا نہیں گیا';

  @override
  String get bandStatusReceiving => 'ڈیٹا آ رہا ہے';

  @override
  String get bandStatusWaitingForFirstData => 'پہلے ڈیٹا کا انتظار';

  @override
  String get bloodSugarFieldLabel => 'بلڈ شوگر';

  @override
  String get bookingAlreadyOpenError =>
      'اس فراہم کنندہ کے ساتھ آپ کی ایک درخواست پہلے سے کھلی ہے۔';

  @override
  String get bookingStatusCancelled => 'منسوخ';

  @override
  String get bookingStatusCompleted => 'مکمل';

  @override
  String get bookingStatusConfirmed => 'تصدیق شدہ';

  @override
  String get bookingStatusConflictMessage =>
      'اس بکنگ کی صورتحال پہلے ہی تبدیل ہو چکی ہے۔';

  @override
  String get bookingStatusPending => 'زیرِ التوا';

  @override
  String get callToArrangeButtonLabel => 'انتظام کے لیے کال کریں';

  @override
  String get cancelAppointmentMenuItem => 'اپائنٹمنٹ منسوخ کریں';

  @override
  String get cancelBookingButtonLabel => 'منسوخ کریں';

  @override
  String get cancelLinkButtonLabel => 'لنک منسوخ کریں';

  @override
  String get categoryNotAllowedMessage => 'یہ قسم ریکارڈز کے لیے جائز نہیں ہے۔';

  @override
  String get completeBookingButtonLabel => 'مکمل شدہ نشان زد کریں';

  @override
  String get confirmBookingButtonLabel => 'تصدیق کریں';

  @override
  String get connectBandButtonLabel => 'بینڈ جوڑیں';

  @override
  String get connectBandInstructions =>
      'اپنے بینڈ کا بلوٹوتھ آن کریں اور اسے جوڑنے کے لیے نیچے اس کا ایڈریس درج کریں۔';

  @override
  String get connectBandScreenTitle => 'بینڈ جوڑیں';

  @override
  String get createDoctorLinkBody =>
      'ایک لنک بنائیں جسے کوئی بھی لاگ ان کے بغیر کھول سکے۔ یہ خود بخود ختم ہو جائے گا۔';

  @override
  String get createDoctorLinkTitle => 'ڈاکٹر لنک بنائیں';

  @override
  String get createLinkButtonLabel => 'لنک بنائیں';

  @override
  String get dateFieldLabel => 'تاریخ';

  @override
  String get deleteAppointmentConfirmTitle => 'کیا یہ اپائنٹمنٹ حذف کر دیں؟';

  @override
  String get deleteButtonLabel => 'حذف کریں';

  @override
  String get editButtonLabel => 'ترمیم کریں';

  @override
  String get deleteRecordConfirmBody =>
      'یہ ریکارڈ مستقل طور پر حذف ہو جائے گا۔';

  @override
  String get deleteRecordConfirmTitle => 'کیا یہ ریکارڈ حذف کر دیں؟';

  @override
  String get deleteMedicationScheduleConfirmTitle => 'کیا یہ دوا حذف کر دیں؟';

  @override
  String deleteMedicationScheduleConfirmBody(String drugName) {
    return '$drugName مستقل طور پر حذف ہو جائے گی، صرف بند نہیں ہوگی۔';
  }

  @override
  String get medicationScheduleDeletedSnackbar => 'دوا حذف کر دی گئی۔';

  @override
  String get medicationScheduleDeleteFailedSnackbar =>
      'دوا حذف نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get demoDataDisabledMessage =>
      'اس بینڈ کے لیے ڈیمو ڈیٹا دستیاب نہیں ہے۔';

  @override
  String get diastolicFieldLabel => 'ڈایاسٹولک';

  @override
  String get directoryButton => 'ڈائریکٹری اور خدمات';

  @override
  String get directoryOrganizationsTabLabel => 'ادارے';

  @override
  String get emergencyNumbersSectionHeader => 'ایمرجنسی نمبرز';

  @override
  String get directoryProvidersTabLabel => 'گھر پر دیکھ بھال';

  @override
  String get directoryScreenTitle => 'ڈائریکٹری';

  @override
  String get directoryTypeHospitalLabel => 'ہسپتال';

  @override
  String get directoryTypePharmacyLabel => 'فارمیسی';

  @override
  String get directoryTypeAmbulanceLabel => 'ایمبولینس';

  @override
  String get directoryCallDisclaimerNote =>
      'کالز آپ کے فون سے کی جاتی ہیں اور ان کا ریکارڈ رکھا جاتا ہے۔';

  @override
  String get doctorLinkShareIntro =>
      'طبی ریکارڈز دیکھنے کے لیے یہ ایک محفوظ لنک ہے:';

  @override
  String get doctorLinksMenuItem => 'ڈاکٹر کے لنکس';

  @override
  String get doctorLinksScreenTitle => 'ڈاکٹر کے لنکس';

  @override
  String get doneButtonLabel => 'ہو گیا';

  @override
  String get downloadFileTooltip => 'ڈاؤن لوڈ کریں';

  @override
  String get editAppointmentTitle => 'اپائنٹمنٹ میں ترمیم کریں';

  @override
  String get editRecordTitle => 'ریکارڈ میں ترمیم کریں';

  @override
  String get exportButtonLabel => 'ایکسپورٹ';

  @override
  String get exportFailedMessage =>
      'ایکسپورٹ تیار نہیں ہو سکا۔ براہ کرم دوبارہ کوشش کریں۔';

  @override
  String get exportRecordsMenuItem => 'ریکارڈ کی PDF بنائیں';

  @override
  String get exportScopeCompleteLabel => 'سب کچھ';

  @override
  String get exportScopeMonthLabel => 'اس مہینے';

  @override
  String get exportScopeYearLabel => 'اس سال';

  @override
  String get exportSheetTitle => 'ایکسپورٹ';

  @override
  String get fileCannotBeReplacedNote =>
      'فائل کو تبدیل نہیں کیا جا سکتا۔ اس کے بجائے یہ ریکارڈ حذف کر کے نیا شامل کریں۔';

  @override
  String get fileTooLargeMessage => 'یہ فائل بہت بڑی ہے۔ حد 10 MB ہے۔';

  @override
  String get fromBandNote => 'بینڈ سے';

  @override
  String get generateDemoDataButtonLabel => 'ڈیمو ڈیٹا بنائیں';

  @override
  String get healthRecordsAccessDeniedMessage =>
      'آپ کو اس زیرِ نگہداشت فرد کے طبی ریکارڈز تک رسائی حاصل نہیں ہے۔';

  @override
  String get healthRecordsNotGrantedNote =>
      'طبی ریکارڈز تک رسائی ابھی نہیں دی گئی۔';

  @override
  String get includeVitalsFieldLabel => 'وائٹلز شامل کریں';

  @override
  String get latestHeartRateLabel => 'تازہ ترین دل کی دھڑکن';

  @override
  String get linkExpiresInFieldLabel => 'لنک کی میعاد';

  @override
  String get loadMoreButtonLabel => 'مزید دکھائیں';

  @override
  String get medicalRecordsButton => 'طبی ریکارڈز';

  @override
  String get medicalVaultScreenTitle => 'میڈیکل ریکارڈ';

  @override
  String get metricBloodPressure => 'بلڈ پریشر';

  @override
  String get metricBloodSugar => 'بلڈ شوگر';

  @override
  String get metricHeartRate => 'دل کی دھڑکن';

  @override
  String get metricSpo2 => 'آکسیجن (SpO2)';

  @override
  String get metricTemperature => 'درجہ حرارت';

  @override
  String get moreSectionHeader => 'مزید';

  @override
  String get myBandScreenTitle => 'میرا بینڈ';

  @override
  String get nearMeButtonLabel => 'میرے قریب';

  @override
  String get nearYouLabel => 'آپ کے قریب';

  @override
  String get nearestFirstSectionHeader => 'قریب ترین پہلے';

  @override
  String get openTwentyFourHoursOnlyLabel => 'صرف 24 گھنٹے کھلا';

  @override
  String get noActivityMessage => 'ابھی تک کوئی سرگرمی نہیں۔';

  @override
  String get noDirectoryResultsMessage => 'کوئی نتیجہ نہیں ملا۔';

  @override
  String get noDoctorLinksMessage => 'ابھی تک کوئی ڈاکٹر لنک نہیں۔';

  @override
  String get noPastAppointmentsMessage => 'کوئی گزشتہ اپائنٹمنٹ نہیں۔';

  @override
  String get noPreferenceLabel => 'کوئی ترجیح نہیں';

  @override
  String get noRecordsMessage => 'ابھی تک کوئی ریکارڈ نہیں۔';

  @override
  String get noSecondariesMessage => 'ابھی تک کوئی سیکنڈری سرپرست نہیں۔';

  @override
  String get noUpcomingAppointmentsMessage => 'کوئی آنے والی اپائنٹمنٹ نہیں۔';

  @override
  String get noVitalsReadingsMessage => 'ابھی تک کوئی ریڈنگ نہیں۔';

  @override
  String get notPrimaryGuardianMessage => 'یہ صرف پرائمری سرپرست کر سکتا ہے۔';

  @override
  String get noteTooLongError => 'نوٹ بہت طویل ہے۔ اسے 300 حروف سے کم رکھیں۔';

  @override
  String get nothingSentToProviderNote =>
      'فراہم کنندہ کو کچھ نہیں بھیجا جاتا — یہ صرف آپ کے اپنے ریکارڈ کے لیے ایک نوٹ ہے۔';

  @override
  String openedCountLabel(int count) {
    return '$count بار کھولا گیا';
  }

  @override
  String get pairButtonLabel => 'جوڑیں';

  @override
  String get pickTimeButtonLabel => 'وقت منتخب کریں';

  @override
  String get preferredTimeFieldLabel => 'ترجیحی وقت';

  @override
  String get preparingExportMessage => 'آپ کا ایکسپورٹ تیار ہو رہا ہے…';

  @override
  String get providerNameFieldLabel => 'فراہم کنندہ کا نام';

  @override
  String get recordAccessMenuItem => 'ریکارڈ تک رسائی';

  @override
  String get recordAccessScreenTitle => 'ریکارڈ تک رسائی';

  @override
  String get recordCategoryAll => 'سب';

  @override
  String get recordCategoryFieldLabel => 'قسم';

  @override
  String get recordCategoryHelperText => 'یہ ریکارڈ کس قسم کا ہے منتخب کریں۔';

  @override
  String get recordCategoryLabReport => 'لیب رپورٹ';

  @override
  String get recordCategoryOther => 'دیگر';

  @override
  String get recordCategoryPrescription => 'نسخہ';

  @override
  String get recordCategoryXray => 'ایکسرے';

  @override
  String get recordDateFieldLabel => 'ریکارڈ کی تاریخ';

  @override
  String get recordModifyDeniedMessage =>
      'آپ کو اس ریکارڈ میں ترمیم کرنے کی اجازت نہیں ہے۔';

  @override
  String get recordNeedsContentError =>
      'محفوظ کرنے سے پہلے فائل یا کچھ نوٹس شامل کریں۔';

  @override
  String get recordNotFoundMessage => 'یہ ریکارڈ نہیں ملا۔';

  @override
  String get recordNotesFieldLabel => 'نوٹس';

  @override
  String get recordNotesHelperText =>
      'اگر فائل منسلک نہیں کر رہے تو یہ ضروری ہے۔';

  @override
  String get recordTitleFieldLabel => 'عنوان';

  @override
  String get recordTitleHelperText =>
      'ایک مختصر نام جو آپ بعد میں پہچان سکیں، مثلاً \"ڈاکٹر احمد - بلڈ ٹیسٹ\"۔';

  @override
  String get recordValidationErrorMessage =>
      'براہ کرم تفصیلات چیک کریں اور دوبارہ کوشش کریں۔';

  @override
  String get recordsLimitMessage => 'آپ طبی ریکارڈز کی حد تک پہنچ گئے ہیں۔';

  @override
  String get requestVisitButtonLabel => 'وزٹ کی درخواست دیں';

  @override
  String get requestVisitScreenTitle => 'وزٹ کی درخواست';

  @override
  String get requestedByLabel => 'درخواست دہندہ';

  @override
  String get sampleEntryLabel => 'نمونہ';

  @override
  String get saveRequestButtonLabel => 'درخواست محفوظ کریں';

  @override
  String get searchDirectoryHint => 'نام یا مہارت سے تلاش کریں';

  @override
  String get shareLimitError => 'آپ فعال ڈاکٹر لنکس کی حد تک پہنچ گئے ہیں۔';

  @override
  String get shareStatusActive => 'فعال';

  @override
  String get shareStatusExpired => 'ختم شدہ';

  @override
  String get shareStatusRevoked => 'منسوخ';

  @override
  String get spo2FieldLabel => 'ایس پی او 2 (%)';

  @override
  String get sugarContextAfterMeal => 'کھانے کے بعد';

  @override
  String get sugarContextFasting => 'نہار منہ';

  @override
  String get sugarContextFieldLabel => 'سیاق و سباق (اختیاری)';

  @override
  String get sugarContextNone => 'کوئی نہیں';

  @override
  String get sugarContextRandom => 'بے ترتیب';

  @override
  String get systolicFieldLabel => 'سسٹولک';

  @override
  String get temperatureFieldLabel => 'درجہ حرارت';

  @override
  String get tooManyOpenBookingsError =>
      'آپ کی پہلے سے بہت سی کھلی درخواستیں ہیں۔ پہلے ایک منسوخ کریں۔';

  @override
  String get unitFieldLabel => 'یونٹ';

  @override
  String get unpairBandConfirmBody =>
      'یہ بینڈ اس زیرِ نگہداشت فرد سے الگ ہو جائے گا۔';

  @override
  String get unpairBandConfirmTitle => 'کیا یہ بینڈ الگ کر دیں؟';

  @override
  String get unpairButtonLabel => 'الگ کریں';

  @override
  String get unsupportedFileMessage =>
      'یہ فائل کی قسم قابل قبول نہیں ہے۔ PDF, JPG یا PNG استعمال کریں۔';

  @override
  String get visitNoteFieldLabel => 'نوٹ (اختیاری)';

  @override
  String get visitRequestSavedMessage =>
      'آپ کی وزٹ کی درخواست محفوظ ہو گئی ہے۔';

  @override
  String get vitalNoteFieldLabel => 'نوٹ (اختیاری)';

  @override
  String get vitalOutOfRangeMessage =>
      'یہ قدر حد سے باہر لگتی ہے۔ براہ کرم چیک کریں۔';

  @override
  String get vitalsButton => 'وائٹلز';

  @override
  String get vitalsHistoryHeader => 'پچھلی ریڈنگز';

  @override
  String get vitalsLimitMessage => 'آپ وائٹلز ریڈنگز کی حد تک پہنچ گئے ہیں۔';

  @override
  String get vitalsScreenTitle => 'وائٹلز';

  @override
  String get vitalsRangeTodayLabel => 'آج';

  @override
  String get vitalsRangeSevenDaysLabel => '7 دن';

  @override
  String get vitalsRangeThirtyDaysLabel => '30 دن';

  @override
  String get vitalsNumbersDisclaimerNote =>
      'صرف نمبرز۔ ڈاکٹر سے پوچھیں کہ ان کا مطلب کیا ہے۔';

  @override
  String get addReadingButtonLabel => '+ ریڈنگ شامل کریں';

  @override
  String get exportVitalsPdfLinkLabel => 'وائٹلز پی ڈی ایف برآمد کریں';

  @override
  String get wearableBandButton => 'پہننے والا بینڈ';

  @override
  String get shareIdScreenTitle => 'میری آئی ڈی';

  @override
  String get shareIdScreenExplanation =>
      'یہ اپنے سرپرست کو دکھائیں، یا اسے کاپی یا شیئر کریں تاکہ وہ آپ کو لنک کر سکیں۔';

  @override
  String get copyIdButtonLabel => 'آئی ڈی کاپی کریں';

  @override
  String get idCopiedConfirmation => 'آئی ڈی کاپی ہو گئی';

  @override
  String get shareIdButtonLabel => 'شیئر کریں';

  @override
  String get shareIdShareIntro => 'یہ میری ہمسفر آئی ڈی ہے:';

  @override
  String get viewShareMyIdButton => 'میری آئی ڈی دیکھیں اور شیئر کریں';

  @override
  String get myIdMenuLabel => 'میری آئی ڈی';

  @override
  String get logoutButton => 'لاگ آؤٹ';

  @override
  String get cameraButtonLabel => 'کیمرہ';

  @override
  String get cameraScreenTitle => 'کیمرہ';

  @override
  String get cameraNotPairedMessage =>
      'اس ڈیپنڈنٹ کے لیے ابھی تک کوئی کیمرہ جوڑا نہیں گیا۔';

  @override
  String get cameraOfflineError =>
      'کیمرہ جڑا ہوا ہے لیکن ابھی قابلِ رسائی نہیں ہے۔';

  @override
  String get moduleAccessDeniedCameraError =>
      'آپ کو یہ کیمرہ دیکھنے کی اجازت نہیں ہے۔';

  @override
  String get cameraMaxViewersError =>
      'بہت سے سرپرست پہلے ہی دیکھ رہے ہیں۔ تھوڑی دیر بعد دوبارہ کوشش کریں۔';

  @override
  String get startWatchingButtonLabel => 'دیکھنا شروع کریں';

  @override
  String get stopWatchingButtonLabel => 'دیکھنا بند کریں';

  @override
  String get cameraWatchingPlaceholderMessage =>
      'لائیو ویڈیو ابھی تک فعال نہیں ہے - یہ اسکرین صرف دیکھنے کا سیشن ٹریک کرتی ہے؛ تصویر بعد میں شامل ہوگی۔';

  @override
  String cameraViewerCountLabel(int count) {
    return '$count لوگ ابھی دیکھ رہے ہیں';
  }

  @override
  String get savedClipsButtonLabel => 'محفوظ شدہ کلپس';

  @override
  String get cameraClipsScreenTitle => 'محفوظ شدہ کلپس';

  @override
  String get noSavedClipsMessage => 'ابھی تک کوئی کلپ محفوظ نہیں ہے۔';

  @override
  String get clipTriggerPanicLabel => 'مدد موڈ';

  @override
  String get clipTriggerAlarmLabel => 'ریموٹ الارم';

  @override
  String get clipStatusUploaded => 'محفوظ';

  @override
  String get clipStatusPending => 'ریکارڈ ہو رہا ہے...';

  @override
  String get clipStatusMissed => 'چھوٹ گیا';

  @override
  String get downloadClipButtonLabel => 'ڈاؤن لوڈ کریں';

  @override
  String get deleteClipButtonLabel => 'حذف کریں';

  @override
  String get deleteClipConfirmTitle => 'یہ کلپ حذف کریں؟';

  @override
  String get deleteClipConfirmBody => 'یہ محفوظ شدہ کلپ ہٹا دیا جائے گا۔';

  @override
  String get clipDeletedConfirmation => 'کلپ حذف ہو گئی';

  @override
  String get cameraBeingViewedBanner =>
      'ایک سرپرست ابھی آپ کا کیمرہ دیکھ رہا ہے';

  @override
  String get cameraModeMenuLabel => 'اس فون کو کیمرے کے طور پر استعمال کریں';

  @override
  String get cameraModeScreenTitle => 'کیمرہ موڈ';

  @override
  String get cameraModeIntroMessage =>
      'اس فون کو ایک کیمرے میں بدلیں جسے سرپرست دیکھ سکیں۔ اسے چارجر سے لگا رکھیں، وائی فائی سے جڑا رکھیں، اور اسی اسکرین پر کھلا چھوڑ دیں۔';

  @override
  String get cameraModeNameFieldLabel => 'کیمرے کا نام (اختیاری)';

  @override
  String get cameraModeNameFieldHint => 'مثلاً لاؤنج';

  @override
  String get cameraModePairButton => 'اس فون کو کیمرے کے طور پر جوڑیں';

  @override
  String get cameraModePairedIdleStatus =>
      'جوڑا جا چکا ہے۔ کسی سرپرست کے دیکھنے کا انتظار ہے۔';

  @override
  String get cameraModeVideoPendingNote =>
      'لائیو ویڈیو ابھی تک فعال نہیں ہے - یہ اسکرین صرف جوڑے اور دیکھے جانے کی حالت ٹریک کرتی ہے؛ تصویر بھیجنا بعد میں شامل ہوگا۔';

  @override
  String get cameraModeStopButton => 'اس ڈیپنڈنٹ کا کیمرہ بننا بند کریں';

  @override
  String get cameraModeStopConfirmTitle => 'کیمرہ موڈ بند کریں؟';

  @override
  String get cameraModeStopConfirmBody =>
      'یہ فون کیمرے کے طور پر جوڑا جانا بند ہو جائے گا۔ ابھی دیکھنے والا کوئی بھی سرپرست منقطع ہو جائے گا۔';

  @override
  String get cameraModeKeepOpenHint =>
      'جب تک یہ فون کیمرے کا کام کر رہا ہے، اس اسکرین کو کھلا رکھیں۔';

  @override
  String get cameraModeSetPinTitle => 'اس کیمرے کے لیے پن سیٹ کریں';

  @override
  String get cameraModePinFieldHint => '4 ہندسوں کا پن';

  @override
  String get cameraModeSetPinButton => 'پن سیٹ کریں';

  @override
  String get cameraModeEnterPinTitle => 'کیمرہ موڈ بند کرنے کے لیے پن درج کریں';

  @override
  String get cameraModeWrongPinError => 'غلط پن۔ دوبارہ کوشش کریں۔';

  @override
  String get analyticsButtonLabel => 'تجزیہ';

  @override
  String get analyticsScreenTitle => 'تجزیہ';

  @override
  String get analyticsDays7Label => '7 دن';

  @override
  String get analyticsDays30Label => '30 دن';

  @override
  String get analyticsDays90Label => '90 دن';

  @override
  String get adherenceSectionHeader => 'دوا کی پابندی';

  @override
  String get adherenceRateLabel => 'پابندی کی شرح';

  @override
  String get adherenceTakenLabel => 'لی گئی';

  @override
  String get adherenceMissedLabel => 'چھوٹ گئی';

  @override
  String get adherenceWaitingLabel => 'باقی';

  @override
  String adherenceStreakLabel(int days) {
    return 'تسلسل: $days دن';
  }

  @override
  String get adherenceChangeVsPreviousLabel =>
      'پچھلے عرصے کے مقابلے میں تبدیلی';

  @override
  String get adherencePerMedicineHeader => 'دوا کے لحاظ سے';

  @override
  String get adherenceAccessDeniedMessage =>
      'آپ کو اس ڈیپنڈنٹ کی دوا کی پابندی دیکھنے کی اجازت نہیں ہے۔';

  @override
  String get noAdherenceDataMessage =>
      'اس عرصے کے لیے ابھی تک دوا کا کوئی ڈیٹا نہیں ہے۔';

  @override
  String get vitalsSectionHeader => 'وائٹلز کا رجحان';

  @override
  String get vitalsAccessDeniedMessage =>
      'آپ کو اس ڈیپنڈنٹ کے وائٹلز کا رجحان دیکھنے کی اجازت نہیں ہے۔';

  @override
  String get vitalsMetricCountLabel => 'ریڈنگز';

  @override
  String get vitalsMinLabel => 'کم ترین';

  @override
  String get vitalsMaxLabel => 'زیادہ ترین';

  @override
  String get vitalsAverageLabel => 'اوسط';

  @override
  String get vitalsLatestLabel => 'تازہ ترین';

  @override
  String get vitalsTrendLabel => 'رجحان';

  @override
  String get vitalsTrendRising => 'بڑھ رہا ہے';

  @override
  String get vitalsTrendFalling => 'گر رہا ہے';

  @override
  String get vitalsTrendSteady => 'مستحکم';

  @override
  String get noVitalsTrendDataMessage =>
      'اس عرصے کے لیے ابھی تک وائٹلز کا کوئی ڈیٹا نہیں ہے۔';

  @override
  String get bloodPressureChartSystolicOnlyNote =>
      'چارٹ صرف سسٹولک (اوپر والا) نمبر دکھاتا ہے۔';

  @override
  String get callDependentButtonLabel => 'کال کریں';

  @override
  String get callButtonTooltip => 'کال کریں';

  @override
  String get voiceCallOption => 'وائس کال';

  @override
  String get videoCallOption => 'ویڈیو کال';

  @override
  String get callStartingLabel => 'کال شروع ہو رہی ہے…';

  @override
  String get callRingingLabel => 'کال کی جا رہی ہے…';

  @override
  String get callFailedMessage => 'کال شروع نہیں ہو سکی۔ دوبارہ کوشش کریں۔';

  @override
  String get callDeclinedMessage => 'کال مسترد کر دی گئی۔';

  @override
  String get callNoAnswerMessage => 'کوئی جواب نہیں۔';

  @override
  String get callEndedMessage => 'کال ختم ہو گئی۔';

  @override
  String get callScreenOkButton => 'ٹھیک ہے';

  @override
  String get declineCallButton => 'رد کریں';

  @override
  String get acceptCallButton => 'قبول کریں';

  @override
  String get incomingVideoCallLabel => 'آنے والی ویڈیو کال';

  @override
  String get incomingVoiceCallLabel => 'آنے والی وائس کال';

  @override
  String get callConnectingLabel => 'رابطہ ہو رہا ہے…';

  @override
  String get callAlreadyEndedMessage => 'یہ کال پہلے ہی ختم ہو چکی ہے۔';

  @override
  String get cancelCallTooltip => 'کال منسوخ کریں';

  @override
  String get muteMicTooltip => 'مائیکروفون خاموش کریں';

  @override
  String get unmuteMicTooltip => 'مائیکروفون چالو کریں';

  @override
  String get speakerOnTooltip => 'اسپیکر بند کریں';

  @override
  String get speakerOffTooltip => 'اسپیکر چالو کریں';

  @override
  String get alertsOpenTabLabelNoCount => 'کھلے';

  @override
  String get alertsNoticesTabLabelNoCount => 'اطلاعات';

  @override
  String get createAccountConsentText =>
      'اکاؤنٹ بنا کر آپ پرائیویسی پالیسی اور شرائط سے اتفاق کرتے ہیں۔';

  @override
  String get createAccountPrivacyLinkLabel => 'پرائیویسی پالیسی';

  @override
  String get createAccountTermsLinkLabel => 'شرائط';

  @override
  String get legalPrivacyTitle => 'پرائیویسی پالیسی';

  @override
  String get legalTermsTitle => 'شرائط';

  @override
  String get legalDraftVersionLabel => 'v0.2 (draft) · 23 Nov 2026';

  @override
  String get privacyWhatThisIsTitle => 'یہ کیا ہے';

  @override
  String get privacyWhatThisIsBody =>
      'ہمسفر خاندان کو اپنے پیاروں کا خیال رکھنے میں مدد دیتا ہے۔ یہ یونیورسٹی کا فائنل ایئر پروجیکٹ ہے، اس لیے یہ ایک تجرباتی ایپ ہے۔ رجسٹر کرنے سے پہلے یہ صفحہ پڑھ لیں۔';

  @override
  String get privacyWhatWeCollectTitle => 'ہم کیا معلومات لیتے ہیں';

  @override
  String get privacyWhatWeCollectBody =>
      '• آپ کا نام، ای میل، فون نمبر اور پاس ورڈ۔ پاس ورڈ سادہ شکل میں نہیں، بدلی ہوئی شکل میں محفوظ ہوتا ہے۔\n• زیرِ نگہداشت فرد کے لیے: شناخت کی جانچ کے لیے شناختی کارڈ نمبر اور لائیو تصویر۔ آپ کی تصویر صرف یہ تصدیق کرنے کے لیے استعمال ہوتی ہے کہ آپ ایک حقیقی شخص ہیں۔ ہمسفر اسے محفوظ نہیں کرتا۔\n• زیرِ نگہداشت فرد کے فون کی لوکیشن۔\n• صحت کی معلومات جو وہ یا کوئی سرپرست درج کرے: دوائیں، ریڈنگز (بلڈ پریشر، شوگر، SpO2، درجہ حرارت)، ریکارڈ، اپائنٹمنٹس اور خیریت کی جانچ کے جوابات۔\n• پیغامات اور آواز کے پیغامات۔\n• جب کوئی سرپرست دیکھ رہا ہو تو کیمرے کی ویڈیو، اور مدد یا الارم کے بعد مختصر کلپس۔\n• آپ کے فون کا نوٹیفیکیشن کوڈ، اور یہ ریکارڈ کہ کس نے کیا کیا (آڈٹ لاگ)۔';

  @override
  String get privacyWhyWeCollectTitle => 'ہم یہ کیوں لیتے ہیں';

  @override
  String get privacyWhyWeCollectBody =>
      'زیرِ نگہداشت فرد کی حفاظت کے لیے: ایمرجنسی میں سرپرستوں کو بتانے، دوا اور خیریت کی یاد دہانی بھیجنے، فرد کی جگہ دکھانے اور ان کے ریکارڈ ایک جگہ رکھنے کے لیے۔ ہم آپ کا ڈیٹا بیچتے نہیں اور اشتہار نہیں دکھاتے۔';

  @override
  String get privacyWhoCanSeeTitle => 'اسے کون دیکھ سکتا ہے';

  @override
  String get privacyWhoCanSeeBody =>
      '• پرائمری سرپرست اپنے زیرِ نگہداشت فرد کی ہر معلومات دیکھ سکتا ہے۔\n• سیکنڈری سرپرست صرف وہی دیکھتا ہے جس کی اجازت پرائمری سرپرست دے۔\n• زیرِ نگہداشت فرد اپنی معلومات دیکھتا ہے، اور یہ بھی کہ کیمرہ کون دیکھ رہا ہے۔\n• ایمرجنسی رابطے کو صرف ایمرجنسی الرٹ پہنچنے پر ٹیکسٹ میسج ملتا ہے۔\n• ڈاکٹر کا لنک صرف وہ ریکارڈ کھولتا ہے جو سرپرست نے چنے ہوں، اور محدود وقت کے لیے۔';

  @override
  String get privacyServicesWeUseTitle => 'ہم کون سی سروسز استعمال کرتے ہیں';

  @override
  String get privacyServicesWeUseBody =>
      'ہوسٹنگ (Render)، نوٹیفیکیشن (Firebase)، اور کالز اور لائیو ویڈیو (ZegoCloud)۔ اس تجرباتی ورژن میں ٹیکسٹ میسج (SMS) اصلی نہیں، نقلی ہیں۔';

  @override
  String get privacyHowWeProtectTitle => 'ہم اسے کیسے محفوظ رکھتے ہیں';

  @override
  String get privacyHowWeProtectBody =>
      'ڈیٹا HTTPS کے ذریعے جاتا ہے۔ ریکارڈ کی فائلیں، ویڈیو کلپس اور رپورٹیں انکرپٹ کر کے رکھی جاتی ہیں۔ غلط پاس ورڈ یا کوڈ بہت بار ڈالنے پر کچھ دیر کے لیے روک دیا جاتا ہے۔ لائیو ویڈیو ویڈیو فراہم کنندہ سے گزرتے وقت محفوظ ہوتی ہے، لیکن اینڈ ٹو اینڈ انکرپٹڈ نہیں ہوتی۔';

  @override
  String get privacyHowLongWeKeepTitle => 'ہم اسے کتنی دیر رکھتے ہیں';

  @override
  String get privacyHowLongWeKeepBody =>
      'جب تک آپ کا اکاؤنٹ کھلا ہے۔ اکاؤنٹ بند ہونے کے بعد 60 دن تک دوبارہ کھولا جا سکتا ہے۔ اس کے بعد ڈیٹا مٹا دیا جاتا ہے یا شناخت ہٹا دی جاتی ہے۔ سرگرمی کا ریکارڈ ایک سال مزید رکھا جاتا ہے۔';

  @override
  String get privacyYourChoicesTitle => 'آپ کے اختیارات';

  @override
  String get privacyYourChoicesBody =>
      'آپ سیٹنگز میں اپنا اکاؤنٹ بند کر سکتے ہیں۔ پرائمری سرپرست ریکارڈ کی اقسام سیکنڈری سرپرست سے چھپا سکتا ہے، اور ہر سیکنڈری کی اجازتیں بدل سکتا ہے۔';

  @override
  String get privacyNotMedicalAdviceTitle => 'طبی مشورہ نہیں';

  @override
  String get privacyNotMedicalAdviceBody =>
      'ہمسفر نمبر اور یاد دہانیاں دکھاتا ہے۔ یہ تشخیص نہیں کرتا اور نہ بتاتا ہے کہ ریڈنگ اچھی ہے یا بری۔ ریڈنگ کا مطلب ڈاکٹر سے پوچھیں۔';

  @override
  String get privacyContactTitle => 'رابطہ';

  @override
  String get privacyContactBody =>
      'ہمسفر پروجیکٹ ٹیم: humsafar.app.pk@gmail.com۔';

  @override
  String get termsAPrototypeTitle => 'ایک تجرباتی ایپ';

  @override
  String get termsAPrototypeBody =>
      'ہمسفر طلبہ کا پروجیکٹ ہے۔ یہ بدل سکتا ہے، کام کرنا بند کر سکتا ہے یا ٹیسٹ ڈیٹا کھو سکتا ہے۔ یہ جیسا ہے ویسا دیا جاتا ہے، اس کے ہمیشہ چلنے کی کوئی ضمانت نہیں۔';

  @override
  String get termsWhoCanUseTitle => 'کون استعمال کر سکتا ہے';

  @override
  String get termsWhoCanUseBody =>
      'سرپرست بالغ (18 سال یا زیادہ) ہونا چاہیے۔ سرپرست کسی زیرِ نگہداشت فرد کو صرف اس کے علم اور رضامندی سے جوڑ سکتا ہے۔';

  @override
  String get termsYourResponsibilitiesTitle => 'آپ کی ذمہ داریاں';

  @override
  String get termsYourResponsibilitiesBody =>
      'درست معلومات دیں۔ اپنا پاس ورڈ خفیہ رکھیں۔ ہمسفر کو کسی ایسے شخص کا پیچھا کرنے یا اسے دیکھنے کے لیے استعمال نہ کریں جسے اس کا علم نہ ہو۔ اسے کسی غیر قانونی کام کے لیے استعمال نہ کریں۔';

  @override
  String get termsNotEmergencyServiceTitle => 'یہ ایمرجنسی سروس نہیں';

  @override
  String get termsNotEmergencyServiceBody =>
      'مدد کے بٹن اور الرٹس میں انٹرنیٹ، فون یا بیٹری کی وجہ سے دیر ہو سکتی ہے۔ حقیقی ایمرجنسی میں ایمرجنسی نمبروں پر بھی کال کریں (ایدھی 115، ریسکیو 1122، پولیس 15)۔';

  @override
  String get termsHealthInformationTitle => 'صحت کی معلومات';

  @override
  String get termsHealthInformationBody =>
      'آپ جو درج کرتے ہیں وہ آپ کے اپنے ریکارڈ کے لیے ہے۔ یہ طبی مشورہ نہیں۔';

  @override
  String get termsAccountsTitle => 'اکاؤنٹس';

  @override
  String get termsAccountsBody =>
      'آپ جب چاہیں اپنا اکاؤنٹ بند کر سکتے ہیں۔ غلط استعمال ہونے والا اکاؤنٹ ہم بند کر سکتے ہیں۔';

  @override
  String get termsChangesTitle => 'تبدیلیاں';

  @override
  String get termsChangesBody =>
      'ہم اس صفحے کو اپ ڈیٹ کر سکتے ہیں۔ ورژن اوپر دکھایا جاتا ہے۔';

  @override
  String get bandBluetoothPermissionDeniedMessage =>
      'آپ کے بینڈ کو تلاش کرنے کے لیے بلوٹوتھ اور لوکیشن کی اجازت درکار ہے۔ براہ کرم اپنے فون کی ترتیبات میں اجازت دیں۔';

  @override
  String get bandScanButtonLabel => 'بینڈ تلاش کریں';

  @override
  String get bandScanningMessage => 'آپ کا ہمسفر بینڈ تلاش کیا جا رہا ہے…';

  @override
  String get bandScanTimeoutMessage =>
      'قریب میں ہمسفر بینڈ نہیں ملا۔ یقینی بنائیں کہ یہ آن ہے اور آپ کے فون کے قریب ہے، یا نیچے اس کا ایڈریس خود درج کریں۔';

  @override
  String get bandBluetoothOffMessage =>
      'بلوٹوتھ بند ہے۔ اسے آن کریں، پھر دوبارہ اسکین پر ٹیپ کریں۔';

  @override
  String get liveBandBlockedByCameraModeMessage =>
      'یہ فون ابھی کیمرے کے طور پر کام کر رہا ہے، اس لیے یہ لائیو بینڈ سیشن نہیں چلا سکتا۔';

  @override
  String get cameraModeRecordingClipStatus =>
      'آپ کے سرپرست کے لیے کلپ ریکارڈ کیا جا رہا ہے…';

  @override
  String get cameraOnlyLoginHint =>
      'کسی اضافی فون کو ڈپینڈنٹ کے کیمرے کے طور پر سیٹ اپ کر رہے ہیں؟';

  @override
  String get cameraOnlyLoginButton => 'اس فون کو کیمرے کے طور پر سیٹ اپ کریں';

  @override
  String get cameraOnlyLoginGuardianError =>
      'یہ آپشن صرف ڈپینڈنٹ اکاؤنٹ کے لیے ہے۔';

  @override
  String get bandTapToConnectHint => 'جڑنے کے لیے ٹیپ کریں';

  @override
  String get bandScanAgainLinkLabel => 'یہ آپ کا بینڈ نہیں؟ دوبارہ اسکین کریں';

  @override
  String get bandEnterManuallyLinkLabel => 'ایڈریس خود درج کریں';

  @override
  String get bandBackToScanLinkLabel => 'اس کے بجائے میرا بینڈ اسکین کریں';

  @override
  String get liveReadingsButtonLabel => 'لائیو ریڈنگز';

  @override
  String get liveBandScreenTitle => 'لائیو بینڈ ریڈنگز';

  @override
  String get liveBandRequestingPermissionsMessage =>
      'بلوٹوتھ کی اجازت مانگی جا رہی ہے…';

  @override
  String get liveBandScanningMessage => 'آپ کا ہمسفر بینڈ تلاش کیا جا رہا ہے…';

  @override
  String get liveBandConnectingMessage => 'آپ کے بینڈ سے رابطہ کیا جا رہا ہے…';

  @override
  String get liveBandConnectedMessage => 'رابطہ قائم ہے';

  @override
  String get liveBandDisconnectedMessage => 'رابطہ منقطع';

  @override
  String get liveBandReconnectPromptMessage =>
      'آپ کے بینڈ کا رابطہ منقطع ہو گیا ہے۔ دوبارہ جڑنے کے لیے نیچے ٹیپ کریں۔';

  @override
  String get liveBandReconnectButtonLabel => 'دوبارہ جوڑیں';

  @override
  String get liveBandConnectFailedMessage =>
      'بینڈ سے رابطہ نہیں ہو سکا۔ یقینی بنائیں کہ یہ آن ہے اور قریب ہے، پھر دوبارہ کوشش کریں۔';

  @override
  String get liveBandNotFoundMessage =>
      'قریب میں ہمسفر بینڈ نہیں ملا۔ یقینی بنائیں کہ یہ آن ہے اور آپ کے فون کے قریب ہے۔';

  @override
  String get liveBandPermissionDeniedMessage =>
      'آپ کے بینڈ سے رابطے کے لیے بلوٹوتھ اور لوکیشن کی اجازت درکار ہے۔ براہ کرم اپنے فون کی ترتیبات میں اجازت دیں۔';

  @override
  String get liveHeartRateLabel => 'دل کی دھڑکن';

  @override
  String get liveSpo2Label => 'آکسیجن (SpO2)';

  @override
  String get liveTemperatureLabel => 'درجہ حرارت';

  @override
  String get liveStepsLabel => 'قدم';

  @override
  String get liveNoReadingYetLabel => 'ریڈنگ کا انتظار ہے…';

  @override
  String get liveBandSyncingMessage =>
      'ریڈنگز آپ کے سرپرست کو بھیجی جا رہی ہیں…';

  @override
  String get liveBandLastSyncedLabel => 'آخری بار بھیجا گیا';

  @override
  String get changePasswordScreenTitle => 'پاس ورڈ تبدیل کریں';

  @override
  String get otherPhonesSignedOutNote => 'آپ کے دوسرے فون سائن آؤٹ ہو گئے ہیں';

  @override
  String get thisPhoneStaysSignedInNote => 'یہ فون سائن اِن رہے گا۔';

  @override
  String get currentPasswordLabel => 'موجودہ پاس ورڈ';

  @override
  String get newPasswordLabel => 'نیا پاس ورڈ';

  @override
  String get confirmNewPasswordLabel => 'نئے پاس ورڈ کی تصدیق کریں';

  @override
  String get newPasswordRule1 => 'کم از کم 8 حروف۔';

  @override
  String get newPasswordRule2 => 'عام پاس ورڈ نہ ہو، جیسے 12345678۔';

  @override
  String get newPasswordRule3 => 'آپ کے موجودہ پاس ورڈ سے مختلف ہو۔';

  @override
  String get changePasswordButtonLabel => 'پاس ورڈ تبدیل کریں';

  @override
  String get changePasswordSuccessSnackbar =>
      'پاس ورڈ تبدیل ہو گیا۔ آپ کے دوسرے فون سائن آؤٹ کر دیے گئے۔';

  @override
  String get wrongCurrentPasswordError => 'یہ آپ کا موجودہ پاس ورڈ نہیں ہے۔';

  @override
  String get passwordUnchangedError =>
      'یہ پہلے سے آپ کا پاس ورڈ ہے۔ کوئی مختلف پاس ورڈ منتخب کریں۔';

  @override
  String tooManyPasswordAttemptsMessage(int seconds) {
    return 'بہت زیادہ کوششیں۔ $seconds سیکنڈ میں دوبارہ کوشش کریں۔';
  }

  @override
  String get accountMenuTooltip => 'اکاؤنٹ';

  @override
  String get logoutConfirmTitleGuardian => 'ہمسفر سے لاگ آؤٹ کریں؟';

  @override
  String get logoutConfirmBodyGuardian =>
      'آپ ہر اس فون پر سائن آؤٹ ہو جائیں گے جہاں آپ ہمسفر استعمال کرتے ہیں۔';

  @override
  String get logoutConfirmWarningGuardian =>
      'جب تک آپ دوبارہ لاگ اِن نہیں کرتے، آپ کو الرٹس، کالز یا پیغامات نہیں ملیں گے۔';

  @override
  String get logoutConfirmTitleDependent => 'لاگ آؤٹ کریں؟';

  @override
  String get logoutConfirmBodyDependent =>
      'اس فون پر آپ کے خاندان کی طرف سے الارم اور کالز آنا بند ہو جائیں گی۔';

  @override
  String get logoutConfirmWarningDependent =>
      'آپ اپنے تمام فونز پر سائن آؤٹ ہو چکے ہیں۔';

  @override
  String get stayLoggedInButtonLabel => 'سائن اِن رہیں';

  @override
  String get logoutNoInternetNote =>
      'انٹرنیٹ نہیں ہے؟ آپ اس فون پر پھر بھی سائن آؤٹ ہیں۔';

  @override
  String get signedOutNoticeTitle => 'آپ سائن آؤٹ ہو گئے تھے';

  @override
  String get signedOutNoticeBody =>
      'آپ نے کسی دوسرے فون پر لاگ آؤٹ کیا، یا اپنا پاس ورڈ تبدیل کیا۔ براہ کرم دوبارہ لاگ اِن کریں۔';

  @override
  String get changePasswordServerOnlyNote =>
      'دونوں نئے پاس ورڈز کا مماثل ہونا فون پر چیک ہوتا ہے۔ سرور کو صرف موجودہ اور نیا پاس ورڈ بھیجا جاتا ہے۔';

  @override
  String get auditLogButtonLabel => 'آڈٹ لاگ';

  @override
  String get auditLogScreenTitle => 'آڈٹ لاگ';

  @override
  String get auditLogFilterAllTime => 'تمام وقت';

  @override
  String get auditLogFilterLast7Days => 'پچھلے 7 دن';

  @override
  String get auditLogFilterLast30Days => 'پچھلے 30 دن';

  @override
  String get auditLogEmptyMessage => 'ابھی تک کوئی سرگرمی ریکارڈ نہیں ہوئی۔';

  @override
  String get closeDependentButtonLabel => 'یہ اکاؤنٹ بند کریں';

  @override
  String get closeMyAccountButtonLabel => 'میرا اکاؤنٹ بند کریں';

  @override
  String get closeMyAccountScreenTitle => 'میرا اکاؤنٹ بند کریں';

  @override
  String get closeMyAccountWarningBody =>
      'آپ کا اکاؤنٹ بند ہو جائے گا اور آپ ہر فون پر سائن آؤٹ ہو جائیں گے۔ آپ 60 دن کے اندر دوبارہ لاگ اِن کر کے اسے بحال کر سکتے ہیں۔ اس کے بعد آپ کی تفصیلات مستقل طور پر حذف کر دی جائیں گی۔';

  @override
  String get closeMyAccountConfirmButton => 'میرا اکاؤنٹ بند کریں';

  @override
  String get closeDependentsFirstError =>
      'آپ کسی منسلک زیرِ نگہداشت فرد کے پرائمری سرپرست ہیں۔ پہلے اس فرد کا اکاؤنٹ بند کریں، یا کسی اور سرپرست کو پرائمری بنائیں۔';

  @override
  String get wrongConfirmationPasswordError => 'یہ پاس ورڈ درست نہیں ہے۔';

  @override
  String closeDependentScreenTitle(String name) {
    return '$name کا اکاؤنٹ بند کریں';
  }

  @override
  String closeDependentWarningBody(String name) {
    return '$name سائن آؤٹ ہو جائیں گے اور لاگ اِن نہیں کر سکیں گے۔ ہر سرپرست کی رسائی ختم ہو جائے گی، اور ڈاکٹر لنکس، کھلے الرٹس اور شیڈولز رک جائیں گے۔ اگر آپ کا ارادہ بدل جائے تو اسے بعد میں بحال کیا جا سکتا ہے — اکاؤنٹ 60 دن بعد ہی مستقل طور پر حذف ہوتا ہے۔';
  }

  @override
  String get yourPasswordLabel => 'آپ کا پاس ورڈ';

  @override
  String get closeDependentConfirmButton => 'اکاؤنٹ بند کریں';

  @override
  String get aboutScreenTitle => 'ایپ کے بارے میں';

  @override
  String get aboutVersionLabel => 'ورژن';

  @override
  String get aboutAppTagline =>
      'آپ جن کی دیکھ بھال کرتے ہیں ان کے لیے ریموٹ نگہداشت اور نگرانی۔';

  @override
  String get aboutAppDescription =>
      'ہمسفر ایک فائنل ایئر پروجیکٹ پروٹوٹائپ ہے جسے یونیورسٹی کی ایک ٹیم نے بنایا ہے۔ یہ سرپرست کو اس شخص سے جوڑتا ہے جس کی وہ دیکھ بھال کرتے ہیں — ہیلتھ وائٹلز، یاد دہانیاں، مقام اور ایمرجنسی الرٹس کے ذریعے۔';
}
