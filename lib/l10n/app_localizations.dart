import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur')
  ];

  /// App name shown on the splash screen and window title.
  ///
  /// In en, this message translates to:
  /// **'Humsafar'**
  String get appTitle;

  /// No description provided for @guardianAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get guardianAppTitle;

  /// No description provided for @dependentAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Dependent App'**
  String get dependentAppTitle;

  /// No description provided for @devRoleSwitcherTitle.
  ///
  /// In en, this message translates to:
  /// **'Humsafar — Dev Role Switcher'**
  String get devRoleSwitcherTitle;

  /// No description provided for @devRoleSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'Temporary screen — will be replaced by real login (Task 1.11 / 2.5).'**
  String get devRoleSwitcherBody;

  /// No description provided for @continueAsGuardian.
  ///
  /// In en, this message translates to:
  /// **'Continue as Guardian'**
  String get continueAsGuardian;

  /// No description provided for @continueAsDependent.
  ///
  /// In en, this message translates to:
  /// **'Continue as Dependent'**
  String get continueAsDependent;

  /// No description provided for @welcomeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeScreenTitle;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Care for your loved ones, together'**
  String get welcomeTagline;

  /// No description provided for @welcomeWhoIsUsingPrompt.
  ///
  /// In en, this message translates to:
  /// **'Who is using this phone?'**
  String get welcomeWhoIsUsingPrompt;

  /// No description provided for @welcomeGuardianCardTitle.
  ///
  /// In en, this message translates to:
  /// **'I am a Guardian'**
  String get welcomeGuardianCardTitle;

  /// No description provided for @welcomeGuardianCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'I look after someone'**
  String get welcomeGuardianCardSubtitle;

  /// No description provided for @welcomeDependentCardTitle.
  ///
  /// In en, this message translates to:
  /// **'I am a Dependent'**
  String get welcomeDependentCardTitle;

  /// No description provided for @welcomeDependentCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Someone looks after me'**
  String get welcomeDependentCardSubtitle;

  /// No description provided for @welcomeAlreadyHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get welcomeAlreadyHaveAccountPrompt;

  /// No description provided for @guardianHomePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Guardian home screen placeholder.\nReal dashboard content lands from Phase 2 onward.'**
  String get guardianHomePlaceholder;

  /// No description provided for @switchModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch mode (dev only)'**
  String get switchModeTooltip;

  /// No description provided for @switchToStandardView.
  ///
  /// In en, this message translates to:
  /// **'Switch to standard view'**
  String get switchToStandardView;

  /// No description provided for @switchToAccessibleView.
  ///
  /// In en, this message translates to:
  /// **'Switch to large-text, high-contrast view'**
  String get switchToAccessibleView;

  /// No description provided for @previewLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Preview: Login screen (Task 1.11)'**
  String get previewLoginLink;

  /// No description provided for @previewRegisterLink.
  ///
  /// In en, this message translates to:
  /// **'Preview: Register screen (Task 1.11)'**
  String get previewRegisterLink;

  /// No description provided for @registerScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get registerScreenTitle;

  /// No description provided for @loginScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginScreenTitle;

  /// No description provided for @guardianVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Guardian Verification'**
  String get guardianVerificationTitle;

  /// No description provided for @dependentKycTitle.
  ///
  /// In en, this message translates to:
  /// **'Dependent Verification'**
  String get dependentKycTitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPasswordLabel;

  /// No description provided for @showPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// No description provided for @hidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// No description provided for @registeringAsLabel.
  ///
  /// In en, this message translates to:
  /// **'Registering as'**
  String get registeringAsLabel;

  /// No description provided for @roleGuardianOption.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get roleGuardianOption;

  /// No description provided for @roleDependentOption.
  ///
  /// In en, this message translates to:
  /// **'Dependent'**
  String get roleDependentOption;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get registerButton;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginButton;

  /// No description provided for @alreadyHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login'**
  String get alreadyHaveAccountPrompt;

  /// No description provided for @dontHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register'**
  String get dontHaveAccountPrompt;

  /// No description provided for @fieldRequiredError.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequiredError;

  /// No description provided for @invalidEmailError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmailError;

  /// No description provided for @passwordTooShortError.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordTooShortError;

  /// No description provided for @passwordTooWeakError.
  ///
  /// In en, this message translates to:
  /// **'Password must include at least one letter and one number'**
  String get passwordTooWeakError;

  /// No description provided for @passwordsDoNotMatchError.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatchError;

  /// No description provided for @invalidPhoneError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Pakistani phone number (e.g. 03XXXXXXXXX)'**
  String get invalidPhoneError;

  /// No description provided for @invalidCnicError.
  ///
  /// In en, this message translates to:
  /// **'Enter CNIC in the format XXXXX-XXXXXXX-X'**
  String get invalidCnicError;

  /// No description provided for @cnicLabel.
  ///
  /// In en, this message translates to:
  /// **'CNIC Number'**
  String get cnicLabel;

  /// No description provided for @cnicHint.
  ///
  /// In en, this message translates to:
  /// **'XXXXX-XXXXXXX-X'**
  String get cnicHint;

  /// No description provided for @sendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtpButton;

  /// No description provided for @otpSentDummyMessage.
  ///
  /// In en, this message translates to:
  /// **'OTP sent (dummy — Task 1.11 UI only)'**
  String get otpSentDummyMessage;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get otpLabel;

  /// No description provided for @verifyAndContinueButton.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinueButton;

  /// No description provided for @noLivenessRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'Guardian verification does not require a liveness photo.'**
  String get noLivenessRequiredNote;

  /// No description provided for @captureLivenessButton.
  ///
  /// In en, this message translates to:
  /// **'Capture Liveness Photo'**
  String get captureLivenessButton;

  /// No description provided for @livenessCapturedConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Liveness photo captured (mock)'**
  String get livenessCapturedConfirmation;

  /// No description provided for @submitForVerificationButton.
  ///
  /// In en, this message translates to:
  /// **'Submit for Verification'**
  String get submitForVerificationButton;

  /// No description provided for @genericValidationError.
  ///
  /// In en, this message translates to:
  /// **'Please check the fields and try again.'**
  String get genericValidationError;

  /// No description provided for @cantReachServerError.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your internet and try again.'**
  String get cantReachServerError;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @tryAgainButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgainButton;

  /// No description provided for @goToLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Go to login'**
  String get goToLoginButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @saveButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButtonLabel;

  /// No description provided for @exitAppConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit the app?'**
  String get exitAppConfirmTitle;

  /// No description provided for @exitAppConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit Humsafar?'**
  String get exitAppConfirmBody;

  /// No description provided for @exitAppButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exitAppButtonLabel;

  /// No description provided for @yesLabel.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yesLabel;

  /// No description provided for @notYetLabel.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get notYetLabel;

  /// No description provided for @primaryRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primaryRoleLabel;

  /// No description provided for @secondaryRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get secondaryRoleLabel;

  /// No description provided for @primaryGuardianFullLabel.
  ///
  /// In en, this message translates to:
  /// **'Primary Guardian'**
  String get primaryGuardianFullLabel;

  /// No description provided for @secondaryGuardianFullLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondary Guardian'**
  String get secondaryGuardianFullLabel;

  /// No description provided for @verifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedLabel;

  /// No description provided for @notVerifiedLabel.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get notVerifiedLabel;

  /// No description provided for @guardianVerifyEitherOptionNote.
  ///
  /// In en, this message translates to:
  /// **'Either option below is enough to verify your account — you don\'t need to do both.'**
  String get guardianVerifyEitherOptionNote;

  /// No description provided for @guardianVerifyOptionAHeader.
  ///
  /// In en, this message translates to:
  /// **'Option A: verify by phone OTP'**
  String get guardianVerifyOptionAHeader;

  /// No description provided for @guardianVerifyOptionBHeader.
  ///
  /// In en, this message translates to:
  /// **'Option B: verify by CNIC'**
  String get guardianVerifyOptionBHeader;

  /// No description provided for @resendOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtpButton;

  /// No description provided for @otpSentSnackbar.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to your registered phone number.'**
  String get otpSentSnackbar;

  /// No description provided for @otpNotVerifiedYetSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet — try the CNIC check below instead.'**
  String get otpNotVerifiedYetSnackbar;

  /// No description provided for @otpInvalidError.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or expired. Try again or resend.'**
  String get otpInvalidError;

  /// No description provided for @cnicCheckFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'CNIC check failed — try the phone OTP above instead.'**
  String get cnicCheckFailedSnackbar;

  /// No description provided for @openingCameraLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening camera...'**
  String get openingCameraLabel;

  /// No description provided for @lostRegistrationDetailsError.
  ///
  /// In en, this message translates to:
  /// **'We lost track of your registration details (this happens if the app was closed). Please register again to continue.'**
  String get lostRegistrationDetailsError;

  /// No description provided for @kycInvalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Something\'s wrong with your account details - please register again.'**
  String get kycInvalidCredentialsError;

  /// No description provided for @kycAlreadyVerifiedError.
  ///
  /// In en, this message translates to:
  /// **'You\'re already verified. Try logging in once your guardian links you.'**
  String get kycAlreadyVerifiedError;

  /// No description provided for @cnicAlreadyRegisteredError.
  ///
  /// In en, this message translates to:
  /// **'This CNIC is already registered to another account.'**
  String get cnicAlreadyRegisteredError;

  /// No description provided for @kycValidationError.
  ///
  /// In en, this message translates to:
  /// **'Please check the CNIC and photo and try again.'**
  String get kycValidationError;

  /// No description provided for @kycVerifiedWaitingDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'Verified. Waiting for your Primary Guardian to link you.'**
  String get kycVerifiedWaitingDefaultMessage;

  /// No description provided for @shareIdWithGuardianLabel.
  ///
  /// In en, this message translates to:
  /// **'Share this ID with your Guardian so they can link you:'**
  String get shareIdWithGuardianLabel;

  /// No description provided for @kycVerifiedActiveDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re verified and active.'**
  String get kycVerifiedActiveDefaultMessage;

  /// No description provided for @kycPendingDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'Still pending - please submit again.'**
  String get kycPendingDefaultMessage;

  /// No description provided for @kycFailedDefaultMessage.
  ///
  /// In en, this message translates to:
  /// **'Verification failed - please try again.'**
  String get kycFailedDefaultMessage;

  /// No description provided for @cancelRegistrationButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel registration'**
  String get cancelRegistrationButton;

  /// No description provided for @abandonKycConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this registration?'**
  String get abandonKycConfirmTitle;

  /// No description provided for @abandonKycConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need to register again from the start. Nothing has been saved to an account yet.'**
  String get abandonKycConfirmBody;

  /// No description provided for @abandonKycButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel registration'**
  String get abandonKycButtonLabel;

  /// No description provided for @inviteCodeOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code (optional)'**
  String get inviteCodeOptionalLabel;

  /// No description provided for @inviteCodeHelperText.
  ///
  /// In en, this message translates to:
  /// **'Only if a Primary Guardian invited you as a Secondary Guardian.'**
  String get inviteCodeHelperText;

  /// No description provided for @roleLockedToGuardianNote.
  ///
  /// In en, this message translates to:
  /// **'Role locked to Guardian while an invite code is entered.'**
  String get roleLockedToGuardianNote;

  /// No description provided for @inviteInvalidError.
  ///
  /// In en, this message translates to:
  /// **'That invite code isn\'t valid.'**
  String get inviteInvalidError;

  /// No description provided for @inviteExpiredError.
  ///
  /// In en, this message translates to:
  /// **'That invite code has expired - ask for a new one.'**
  String get inviteExpiredError;

  /// No description provided for @inviteNotForYouRegisterError.
  ///
  /// In en, this message translates to:
  /// **'This invite was sent to a different phone number - use the exact number it was sent to.'**
  String get inviteNotForYouRegisterError;

  /// No description provided for @guardianCapReachedError.
  ///
  /// In en, this message translates to:
  /// **'This Dependent already has the maximum of 3 Guardians.'**
  String get guardianCapReachedError;

  /// No description provided for @emailAlreadyRegisteredError.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Try logging in instead.'**
  String get emailAlreadyRegisteredError;

  /// No description provided for @phoneAlreadyRegisteredError.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered.'**
  String get phoneAlreadyRegisteredError;

  /// No description provided for @accountAlreadyRegisteredError.
  ///
  /// In en, this message translates to:
  /// **'This account already exists. Try logging in instead.'**
  String get accountAlreadyRegisteredError;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get invalidCredentialsError;

  /// No description provided for @accountNotActivatedError.
  ///
  /// In en, this message translates to:
  /// **'Your account isn\'t active yet — complete KYC and wait for your guardian to link you.'**
  String get accountNotActivatedError;

  /// No description provided for @haveInviteCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Have an invite code?'**
  String get haveInviteCodeButton;

  /// No description provided for @linkADependentLabel.
  ///
  /// In en, this message translates to:
  /// **'Link a Dependent'**
  String get linkADependentLabel;

  /// No description provided for @noDependentsLinkedMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'re not linked to any Dependents yet. Use \"Link a Dependent\" below with their ID to get started.'**
  String get noDependentsLinkedMessage;

  /// No description provided for @kycStatusPrefixLabel.
  ///
  /// In en, this message translates to:
  /// **'KYC'**
  String get kycStatusPrefixLabel;

  /// No description provided for @accountActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get accountActiveLabel;

  /// No description provided for @accountNotActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Not active yet'**
  String get accountNotActiveLabel;

  /// No description provided for @kycStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get kycStatusPending;

  /// No description provided for @kycStatusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get kycStatusVerified;

  /// No description provided for @kycStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get kycStatusFailed;

  /// No description provided for @linkDependentInstructions.
  ///
  /// In en, this message translates to:
  /// **'Ask the Dependent for the ID shown on their My ID screen, then enter it below, or scan their QR code.'**
  String get linkDependentInstructions;

  /// No description provided for @dependentIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Dependent\'s ID'**
  String get dependentIdLabel;

  /// No description provided for @linkButton.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkButton;

  /// No description provided for @scanQrCodeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan QR Code'**
  String get scanQrCodeButtonLabel;

  /// No description provided for @scanDependentQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan Dependent\'s QR Code'**
  String get scanDependentQrTitle;

  /// No description provided for @scanDependentQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at the QR code on the Dependent\'s My ID screen.'**
  String get scanDependentQrInstructions;

  /// No description provided for @cameraPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Camera permission is needed to scan a QR code.'**
  String get cameraPermissionDeniedMessage;

  /// No description provided for @linkedSuccessSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Linked! You can now see this Dependent on your home screen.'**
  String get linkedSuccessSnackbar;

  /// No description provided for @guardianNotVerifiedLinkError.
  ///
  /// In en, this message translates to:
  /// **'You need to verify your own account before you can link a Dependent.'**
  String get guardianNotVerifiedLinkError;

  /// No description provided for @secondaryCannotLinkError.
  ///
  /// In en, this message translates to:
  /// **'Only a Primary Guardian can link a Dependent - your account is Secondary.'**
  String get secondaryCannotLinkError;

  /// No description provided for @dependentNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'No account found with that ID - double check it and try again.'**
  String get dependentNotFoundError;

  /// No description provided for @alreadyLinkedError.
  ///
  /// In en, this message translates to:
  /// **'You\'re already linked to this Dependent.'**
  String get alreadyLinkedError;

  /// No description provided for @primaryAlreadyExistsError.
  ///
  /// In en, this message translates to:
  /// **'This Dependent already has a Primary Guardian.'**
  String get primaryAlreadyExistsError;

  /// No description provided for @yourRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Your role:'**
  String get yourRoleLabel;

  /// No description provided for @kycStatusColonLabel.
  ///
  /// In en, this message translates to:
  /// **'KYC status:'**
  String get kycStatusColonLabel;

  /// No description provided for @accountActiveColonLabel.
  ///
  /// In en, this message translates to:
  /// **'Account active:'**
  String get accountActiveColonLabel;

  /// No description provided for @linkedGuardiansHeader.
  ///
  /// In en, this message translates to:
  /// **'Linked Guardians'**
  String get linkedGuardiansHeader;

  /// No description provided for @inviteASecondaryButton.
  ///
  /// In en, this message translates to:
  /// **'Invite a Secondary Guardian'**
  String get inviteASecondaryButton;

  /// No description provided for @managePermissionsButton.
  ///
  /// In en, this message translates to:
  /// **'Manage Permissions'**
  String get managePermissionsButton;

  /// No description provided for @myAccessButton.
  ///
  /// In en, this message translates to:
  /// **'My Access'**
  String get myAccessButton;

  /// No description provided for @invitePhoneInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enter the Secondary Guardian\'s phone number. They\'ll need the code this generates.'**
  String get invitePhoneInstructions;

  /// No description provided for @sendInviteButton.
  ///
  /// In en, this message translates to:
  /// **'Send invite'**
  String get sendInviteButton;

  /// No description provided for @guardianNotVerifiedGenericError.
  ///
  /// In en, this message translates to:
  /// **'You need to verify your own account first.'**
  String get guardianNotVerifiedGenericError;

  /// No description provided for @notPrimaryGuardianError.
  ///
  /// In en, this message translates to:
  /// **'You\'re not this Dependent\'s Primary Guardian.'**
  String get notPrimaryGuardianError;

  /// No description provided for @inviteeNotEligibleError.
  ///
  /// In en, this message translates to:
  /// **'That number can\'t be invited (it may already belong to an account, or be the Dependent\'s own number).'**
  String get inviteeNotEligibleError;

  /// No description provided for @invitePhoneValidationError.
  ///
  /// In en, this message translates to:
  /// **'Please check the phone number and try again.'**
  String get invitePhoneValidationError;

  /// No description provided for @inviteCreatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Invite created - valid for {days} days. Share this code with them:'**
  String inviteCreatedMessage(int days);

  /// No description provided for @copyCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCodeButton;

  /// No description provided for @copiedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get copiedSnackbar;

  /// No description provided for @inviteShareFooterNote.
  ///
  /// In en, this message translates to:
  /// **'They enter this during registration (if they\'re new) or on the \"Have an invite code?\" screen (if they already have a Secondary account).'**
  String get inviteShareFooterNote;

  /// No description provided for @noSecondariesYetMessage.
  ///
  /// In en, this message translates to:
  /// **'No Secondary Guardians yet - invite one first.'**
  String get noSecondariesYetMessage;

  /// No description provided for @secondaryNotFoundError.
  ///
  /// In en, this message translates to:
  /// **'That Guardian is no longer linked to this Dependent.'**
  String get secondaryNotFoundError;

  /// No description provided for @moduleLiveLocation.
  ///
  /// In en, this message translates to:
  /// **'Live Location'**
  String get moduleLiveLocation;

  /// No description provided for @moduleHealthRecords.
  ///
  /// In en, this message translates to:
  /// **'Health Records'**
  String get moduleHealthRecords;

  /// No description provided for @moduleCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get moduleCommunication;

  /// No description provided for @moduleEmergencyAlerts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Alerts'**
  String get moduleEmergencyAlerts;

  /// No description provided for @moduleCameraViewing.
  ///
  /// In en, this message translates to:
  /// **'Camera Viewing'**
  String get moduleCameraViewing;

  /// No description provided for @moduleMedicationManagement.
  ///
  /// In en, this message translates to:
  /// **'Medication Management'**
  String get moduleMedicationManagement;

  /// No description provided for @roleColonLabel.
  ///
  /// In en, this message translates to:
  /// **'Role:'**
  String get roleColonLabel;

  /// No description provided for @notLinkedToDependentError.
  ///
  /// In en, this message translates to:
  /// **'You\'re not linked to this Dependent.'**
  String get notLinkedToDependentError;

  /// No description provided for @acceptAnInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept an invite'**
  String get acceptAnInviteTitle;

  /// No description provided for @pasteInviteCodeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite code a Primary Guardian shared with you.'**
  String get pasteInviteCodeInstructions;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeLabel;

  /// No description provided for @acceptButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptButton;

  /// No description provided for @inviteAcceptedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Accepted! This Dependent now shows on your home screen.'**
  String get inviteAcceptedSnackbar;

  /// No description provided for @primaryCannotAcceptInviteError.
  ///
  /// In en, this message translates to:
  /// **'A Primary Guardian account can\'t accept a Secondary invite.'**
  String get primaryCannotAcceptInviteError;

  /// No description provided for @inviteNotForYouAcceptError.
  ///
  /// In en, this message translates to:
  /// **'This code was sent to a different phone number than the one on your account.'**
  String get inviteNotForYouAcceptError;

  /// No description provided for @liveMapButton.
  ///
  /// In en, this message translates to:
  /// **'Live Map'**
  String get liveMapButton;

  /// No description provided for @noLocationYetMessage.
  ///
  /// In en, this message translates to:
  /// **'No location received yet.'**
  String get noLocationYetMessage;

  /// No description provided for @justNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNowLabel;

  /// No description provided for @lastSeenMinutesMessage.
  ///
  /// In en, this message translates to:
  /// **'Last seen {minutes} min ago'**
  String lastSeenMinutesMessage(int minutes);

  /// No description provided for @locationStaleWarning.
  ///
  /// In en, this message translates to:
  /// **'This location may be out of date.'**
  String get locationStaleWarning;

  /// No description provided for @zoneStatusInside.
  ///
  /// In en, this message translates to:
  /// **'Inside a safe zone'**
  String get zoneStatusInside;

  /// No description provided for @zoneStatusOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside all safe zones'**
  String get zoneStatusOutside;

  /// No description provided for @zoneStatusNoZones.
  ///
  /// In en, this message translates to:
  /// **'No safe zones set up yet'**
  String get zoneStatusNoZones;

  /// No description provided for @zoneStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Location status unknown'**
  String get zoneStatusUnknown;

  /// No description provided for @moduleAccessDeniedLiveMapError.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view this Dependent\'s location.'**
  String get moduleAccessDeniedLiveMapError;

  /// No description provided for @locationSharingActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Location sharing: Active'**
  String get locationSharingActiveLabel;

  /// No description provided for @locationPermissionNeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission is needed so your Guardian can see where you are.'**
  String get locationPermissionNeededMessage;

  /// No description provided for @grantLocationPermissionButton.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantLocationPermissionButton;

  /// No description provided for @locationPermissionDeniedForeverMessage.
  ///
  /// In en, this message translates to:
  /// **'Location permission was permanently denied. Enable it from your phone\'s Settings.'**
  String get locationPermissionDeniedForeverMessage;

  /// No description provided for @locationServiceDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on Location Services in your phone\'s Settings to share your location.'**
  String get locationServiceDisabledMessage;

  /// No description provided for @openSettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettingsButton;

  /// No description provided for @notNowButton.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNowButton;

  /// No description provided for @fullScreenAlarmPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow full-screen alerts'**
  String get fullScreenAlarmPermissionTitle;

  /// No description provided for @fullScreenAlarmPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Remote alarms and calls need full-screen alerts to ring and wake your phone\'s screen even when it\'s locked. Please allow this in your phone\'s Settings.'**
  String get fullScreenAlarmPermissionBody;

  /// No description provided for @dependentHomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get dependentHomeTitle;

  /// No description provided for @dependentHomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum, {name}'**
  String dependentHomeGreeting(String name);

  /// No description provided for @panicButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'PANIC'**
  String get panicButtonLabel;

  /// No description provided for @panicButtonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Press for help'**
  String get panicButtonSubtitle;

  /// No description provided for @iAmOkButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'I am OK'**
  String get iAmOkButtonLabel;

  /// No description provided for @myMedicineButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'My medicine'**
  String get myMedicineButtonLabel;

  /// No description provided for @nextWellnessCheckMessage.
  ///
  /// In en, this message translates to:
  /// **'Next check: {time}'**
  String nextWellnessCheckMessage(String time);

  /// No description provided for @noWellnessCheckScheduledMessage.
  ///
  /// In en, this message translates to:
  /// **'No wellness check scheduled'**
  String get noWellnessCheckScheduledMessage;

  /// No description provided for @wellnessCheckDueNowLabel.
  ///
  /// In en, this message translates to:
  /// **'Check due now — tap to answer'**
  String get wellnessCheckDueNowLabel;

  /// No description provided for @nextMedicationMessage.
  ///
  /// In en, this message translates to:
  /// **'Next: {drug} at {time}'**
  String nextMedicationMessage(String drug, String time);

  /// No description provided for @medicineDueNowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{drug} {dosage} · due {time}'**
  String medicineDueNowSubtitle(String drug, String dosage, String time);

  /// No description provided for @noMedicationScheduledMessage.
  ///
  /// In en, this message translates to:
  /// **'No medicine scheduled'**
  String get noMedicationScheduledMessage;

  /// No description provided for @panicScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Panic'**
  String get panicScreenTitle;

  /// No description provided for @panicNeedHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Need help?'**
  String get panicNeedHelpTitle;

  /// No description provided for @panicHoldInstructions.
  ///
  /// In en, this message translates to:
  /// **'Press and hold the button for 2 seconds'**
  String get panicHoldInstructions;

  /// No description provided for @panicHoldButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'HOLD'**
  String get panicHoldButtonLabel;

  /// No description provided for @panicHoldButtonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'to send help'**
  String get panicHoldButtonSubtitle;

  /// No description provided for @panicHoldButtonSemanticsLabel.
  ///
  /// In en, this message translates to:
  /// **'Press and hold for 2 seconds to send help to your Guardians'**
  String get panicHoldButtonSemanticsLabel;

  /// No description provided for @panicSendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending alert...'**
  String get panicSendingLabel;

  /// No description provided for @panicAllGuardiansToldNote.
  ///
  /// In en, this message translates to:
  /// **'All your Guardians will be told at once.'**
  String get panicAllGuardiansToldNote;

  /// No description provided for @panicHoldStopsAccidentNote.
  ///
  /// In en, this message translates to:
  /// **'Holding stops accidental alerts.'**
  String get panicHoldStopsAccidentNote;

  /// No description provided for @panicHelpIsComingTitle.
  ///
  /// In en, this message translates to:
  /// **'Help is coming'**
  String get panicHelpIsComingTitle;

  /// Bug fix (N-14, QA 3.16 Accessibility Results v1.0, D-04): was the literal placeholder text 'Guardian(s)' for every count. ICU plural form here for forward-compat with a real flutter gen-l10n run — app_localizations_en.dart's hand-written override (this project has no gen-l10n tool available) is the one actually read at runtime right now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{We told {count} Guardian} other{We told {count} Guardians}}'**
  String panicToldCountMessage(int count);

  /// No description provided for @panicTriggeredAtMessage.
  ///
  /// In en, this message translates to:
  /// **'at {time}'**
  String panicTriggeredAtMessage(String time);

  /// No description provided for @panicAcknowledgedAtMessage.
  ///
  /// In en, this message translates to:
  /// **'Seen by a Guardian at {time}'**
  String panicAcknowledgedAtMessage(String time);

  /// No description provided for @panicWaitingForAckMessage.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a Guardian to see this'**
  String get panicWaitingForAckMessage;

  /// No description provided for @panicEscalatedMessage.
  ///
  /// In en, this message translates to:
  /// **'This has reached your emergency contact.'**
  String get panicEscalatedMessage;

  /// No description provided for @panicAutoEscalateNote.
  ///
  /// In en, this message translates to:
  /// **'If nobody answers within 5 minutes, your emergency contact is reached.'**
  String get panicAutoEscalateNote;

  /// No description provided for @iAmSafeNowButton.
  ///
  /// In en, this message translates to:
  /// **'I am safe now'**
  String get iAmSafeNowButton;

  /// No description provided for @panicResolvedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Marked safe. Glad you\'re OK.'**
  String get panicResolvedSnackbar;

  /// No description provided for @panicTriggerFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the alert. Check your connection and try again.'**
  String get panicTriggerFailedSnackbar;

  /// No description provided for @panicResolveFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark you safe. Try again.'**
  String get panicResolveFailedSnackbar;

  /// No description provided for @wellnessCheckScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellness check'**
  String get wellnessCheckScreenTitle;

  /// No description provided for @areYouOkTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you OK?'**
  String get areYouOkTitle;

  /// No description provided for @familyCheckingOnYouMessage.
  ///
  /// In en, this message translates to:
  /// **'Your family is checking on you'**
  String get familyCheckingOnYouMessage;

  /// No description provided for @answerWithinMessage.
  ///
  /// In en, this message translates to:
  /// **'Answer within {time}'**
  String answerWithinMessage(String time);

  /// No description provided for @yesIAmOkButton.
  ///
  /// In en, this message translates to:
  /// **'Yes, I am OK'**
  String get yesIAmOkButton;

  /// No description provided for @iNeedHelpButton.
  ///
  /// In en, this message translates to:
  /// **'I need help'**
  String get iNeedHelpButton;

  /// No description provided for @iNeedHelpOpensPanicNote.
  ///
  /// In en, this message translates to:
  /// **'\'I need help\' opens Panic.'**
  String get iNeedHelpOpensPanicNote;

  /// No description provided for @noAnswerGuardianToldNote.
  ///
  /// In en, this message translates to:
  /// **'No answer → your Guardian is told.'**
  String get noAnswerGuardianToldNote;

  /// No description provided for @noWellnessCheckPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'There\'s no wellness check waiting for a response right now.'**
  String get noWellnessCheckPendingMessage;

  /// No description provided for @wellnessCheckTimeUpNote.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up — your Guardian may be notified. You can still answer below.'**
  String get wellnessCheckTimeUpNote;

  /// No description provided for @wellnessCheckRespondedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Thanks — marked as OK.'**
  String get wellnessCheckRespondedSnackbar;

  /// No description provided for @wellnessCheckRespondFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send your answer. Try again.'**
  String get wellnessCheckRespondFailedSnackbar;

  /// No description provided for @medicationScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My medicine'**
  String get medicationScreenTitle;

  /// No description provided for @medicineStep1OfTwoLabel.
  ///
  /// In en, this message translates to:
  /// **'I took my medicine · Step 1 of 2'**
  String get medicineStep1OfTwoLabel;

  /// No description provided for @noMedicineDueMessage.
  ///
  /// In en, this message translates to:
  /// **'There\'s no medicine due right now.'**
  String get noMedicineDueMessage;

  /// No description provided for @medicineTimePromptTitle.
  ///
  /// In en, this message translates to:
  /// **'It\'s time for your medicine'**
  String get medicineTimePromptTitle;

  /// No description provided for @medicineTimePromptMessage.
  ///
  /// In en, this message translates to:
  /// **'{drug} ({dosage}) — did you take it?'**
  String medicineTimePromptMessage(String drug, String dosage);

  /// No description provided for @medicineTookItButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'I took it'**
  String get medicineTookItButtonLabel;

  /// No description provided for @medicineConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm you took it'**
  String get medicineConfirmTitle;

  /// No description provided for @medicineConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Please confirm: {drug} ({dosage})'**
  String medicineConfirmMessage(String drug, String dosage);

  /// No description provided for @medicineConfirmExpiresNote.
  ///
  /// In en, this message translates to:
  /// **'This confirmation expires in {time}'**
  String medicineConfirmExpiresNote(String time);

  /// No description provided for @medicineConfirmButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Yes, I took it'**
  String get medicineConfirmButtonLabel;

  /// No description provided for @medicineConfirmExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This confirmation window expired.'**
  String get medicineConfirmExpiredMessage;

  /// No description provided for @medicineTryAgainButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get medicineTryAgainButtonLabel;

  /// No description provided for @medicineTakenTitle.
  ///
  /// In en, this message translates to:
  /// **'Marked as taken'**
  String get medicineTakenTitle;

  /// No description provided for @medicineTakenMessage.
  ///
  /// In en, this message translates to:
  /// **'{drug} is marked as taken.'**
  String medicineTakenMessage(String drug);

  /// No description provided for @medicineDoneButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get medicineDoneButtonLabel;

  /// No description provided for @medicineConfirmRequestFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the confirmation. Try again.'**
  String get medicineConfirmRequestFailedSnackbar;

  /// No description provided for @medicineConfirmFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t confirm. Try again.'**
  String get medicineConfirmFailedSnackbar;

  /// No description provided for @medicationScheduleButton.
  ///
  /// In en, this message translates to:
  /// **'Medication schedule'**
  String get medicationScheduleButton;

  /// No description provided for @wellnessScheduleButton.
  ///
  /// In en, this message translates to:
  /// **'Wellness check schedule'**
  String get wellnessScheduleButton;

  /// No description provided for @medicationScheduleScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Medication schedule'**
  String get medicationScheduleScreenTitle;

  /// No description provided for @wellnessScheduleScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Wellness check schedule'**
  String get wellnessScheduleScreenTitle;

  /// No description provided for @careSchedulesButton.
  ///
  /// In en, this message translates to:
  /// **'Care schedules'**
  String get careSchedulesButton;

  /// No description provided for @careSchedulesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Care schedules'**
  String get careSchedulesScreenTitle;

  /// No description provided for @medicinesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get medicinesTabLabel;

  /// No description provided for @wellnessChecksTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Wellness checks'**
  String get wellnessChecksTabLabel;

  /// No description provided for @noMedicationSchedulesMessage.
  ///
  /// In en, this message translates to:
  /// **'No medicines scheduled yet.'**
  String get noMedicationSchedulesMessage;

  /// No description provided for @noWellnessSchedulesMessage.
  ///
  /// In en, this message translates to:
  /// **'No wellness check times scheduled yet.'**
  String get noWellnessSchedulesMessage;

  /// No description provided for @useDefaultScheduleButton.
  ///
  /// In en, this message translates to:
  /// **'Use default schedule (8am, 2pm, 8pm)'**
  String get useDefaultScheduleButton;

  /// No description provided for @medicationManagementDeniedNote.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to manage medicines. Ask the Primary Guardian.'**
  String get medicationManagementDeniedNote;

  /// No description provided for @wellnessManagementDeniedNote.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to manage wellness checks. Ask the Primary Guardian.'**
  String get wellnessManagementDeniedNote;

  /// No description provided for @drugNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get drugNameFieldLabel;

  /// No description provided for @dosageFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get dosageFieldLabel;

  /// No description provided for @timeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeFieldLabel;

  /// No description provided for @frequencyFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequencyFieldLabel;

  /// No description provided for @dailyLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get dailyLabel;

  /// No description provided for @weeklyLabel.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weeklyLabel;

  /// No description provided for @gracePeriodFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Grace period (minutes)'**
  String get gracePeriodFieldLabel;

  /// No description provided for @gracePeriodMinutesMessage.
  ///
  /// In en, this message translates to:
  /// **'Grace period: {minutes} min'**
  String gracePeriodMinutesMessage(int minutes);

  /// No description provided for @addMedicationScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get addMedicationScheduleTitle;

  /// No description provided for @editMedicationScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine'**
  String get editMedicationScheduleTitle;

  /// No description provided for @addWellnessCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Add check time'**
  String get addWellnessCheckTitle;

  /// No description provided for @editWellnessCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit check time'**
  String get editWellnessCheckTitle;

  /// No description provided for @scheduleSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get scheduleSavedSnackbar;

  /// No description provided for @scheduleSaveFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save. Try again.'**
  String get scheduleSaveFailedSnackbar;

  /// No description provided for @scheduleUpdateFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update. Try again.'**
  String get scheduleUpdateFailedSnackbar;

  /// No description provided for @weeklyDaysRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Pick at least one day for a weekly schedule.'**
  String get weeklyDaysRequiredError;

  /// No description provided for @wellnessLimitReachedError.
  ///
  /// In en, this message translates to:
  /// **'You can have at most 3 wellness check times.'**
  String get wellnessLimitReachedError;

  /// No description provided for @wellnessTimeExistsError.
  ///
  /// In en, this message translates to:
  /// **'There\'s already a check at that time.'**
  String get wellnessTimeExistsError;

  /// No description provided for @dayMonLabel.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMonLabel;

  /// No description provided for @dayTueLabel.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTueLabel;

  /// No description provided for @dayWedLabel.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWedLabel;

  /// No description provided for @dayThuLabel.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThuLabel;

  /// No description provided for @dayFriLabel.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFriLabel;

  /// No description provided for @daySatLabel.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySatLabel;

  /// No description provided for @daySunLabel.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySunLabel;

  /// No description provided for @goBackButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBackButtonLabel;

  /// No description provided for @alertTypePanic.
  ///
  /// In en, this message translates to:
  /// **'Panic alert'**
  String get alertTypePanic;

  /// No description provided for @alertTypeMissedDose.
  ///
  /// In en, this message translates to:
  /// **'Missed dose'**
  String get alertTypeMissedDose;

  /// No description provided for @alertTypeWellnessCheck.
  ///
  /// In en, this message translates to:
  /// **'Wellness check missed'**
  String get alertTypeWellnessCheck;

  /// No description provided for @alertTypeGeofenceBreach.
  ///
  /// In en, this message translates to:
  /// **'Left the safe zone'**
  String get alertTypeGeofenceBreach;

  /// No description provided for @alertTypeLowBattery.
  ///
  /// In en, this message translates to:
  /// **'Low battery'**
  String get alertTypeLowBattery;

  /// No description provided for @alertTypeDeviceOffline.
  ///
  /// In en, this message translates to:
  /// **'Phone offline'**
  String get alertTypeDeviceOffline;

  /// No description provided for @alertTypeExternalContact.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact alert'**
  String get alertTypeExternalContact;

  /// No description provided for @alertTypeAlarmStopped.
  ///
  /// In en, this message translates to:
  /// **'Alarm stopped'**
  String get alertTypeAlarmStopped;

  /// No description provided for @alertTypeAlarmEnded.
  ///
  /// In en, this message translates to:
  /// **'Alarm ended'**
  String get alertTypeAlarmEnded;

  /// No description provided for @alertTypeRemoteAlarm.
  ///
  /// In en, this message translates to:
  /// **'Remote alarm rang'**
  String get alertTypeRemoteAlarm;

  /// No description provided for @alertTypeAppointmentUpdate.
  ///
  /// In en, this message translates to:
  /// **'Appointment update'**
  String get alertTypeAppointmentUpdate;

  /// No description provided for @alertTypeAppointmentReminder.
  ///
  /// In en, this message translates to:
  /// **'Appointment reminder'**
  String get alertTypeAppointmentReminder;

  /// No description provided for @alertTypeBookingUpdate.
  ///
  /// In en, this message translates to:
  /// **'Booking update'**
  String get alertTypeBookingUpdate;

  /// No description provided for @alertTypeCameraView.
  ///
  /// In en, this message translates to:
  /// **'Someone is watching the camera'**
  String get alertTypeCameraView;

  /// No description provided for @alertTypeMissedCall.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get alertTypeMissedCall;

  /// No description provided for @externalContactSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact messaged'**
  String get externalContactSentTitle;

  /// No description provided for @externalContactNoContactTitle.
  ///
  /// In en, this message translates to:
  /// **'No emergency contact set'**
  String get externalContactNoContactTitle;

  /// No description provided for @externalContactFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact could not be reached'**
  String get externalContactFailedTitle;

  /// No description provided for @alertTypeGeneric.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alertTypeGeneric;

  /// No description provided for @tierLevel1PrimaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Level 1 · Primary'**
  String get tierLevel1PrimaryLabel;

  /// No description provided for @tierLevel2SecondaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Level 2 · Secondary'**
  String get tierLevel2SecondaryLabel;

  /// No description provided for @tierLevel3SmsLabel.
  ///
  /// In en, this message translates to:
  /// **'Level 3 · SMS sent'**
  String get tierLevel3SmsLabel;

  /// No description provided for @alertsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsScreenTitle;

  /// No description provided for @dependentNoticesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get dependentNoticesScreenTitle;

  /// No description provided for @alertsOpenTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Open ({count})'**
  String alertsOpenTabLabel(int count);

  /// No description provided for @alertsSeenTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get alertsSeenTabLabel;

  /// No description provided for @alertsNoticesTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Notices ({count})'**
  String alertsNoticesTabLabel(int count);

  /// No description provided for @alertsEmptyOpenMessage.
  ///
  /// In en, this message translates to:
  /// **'No open alerts.'**
  String get alertsEmptyOpenMessage;

  /// No description provided for @alertsEmptySeenMessage.
  ///
  /// In en, this message translates to:
  /// **'No seen alerts yet.'**
  String get alertsEmptySeenMessage;

  /// No description provided for @alertsEmptyNoticesMessage.
  ///
  /// In en, this message translates to:
  /// **'No notices yet.'**
  String get alertsEmptyNoticesMessage;

  /// No description provided for @clearAllNoticesButton.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAllNoticesButton;

  /// No description provided for @clearAllNoticesConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all notices on this phone?'**
  String get clearAllNoticesConfirmTitle;

  /// No description provided for @clearAllNoticesConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'They stay on the server.'**
  String get clearAllNoticesConfirmBody;

  /// No description provided for @clearButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearButtonLabel;

  /// No description provided for @iveSeenItButton.
  ///
  /// In en, this message translates to:
  /// **'I\'ve seen it'**
  String get iveSeenItButton;

  /// No description provided for @seenStopsChainTitle.
  ///
  /// In en, this message translates to:
  /// **'Seen stops the chain'**
  String get seenStopsChainTitle;

  /// No description provided for @seenStopsChainBody.
  ///
  /// In en, this message translates to:
  /// **'Primary → Secondary (5 min) → SMS (5 min)'**
  String get seenStopsChainBody;

  /// No description provided for @acknowledgeFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t mark as seen. Try again.'**
  String get acknowledgeFailedSnackbar;

  /// No description provided for @needsAttentionHeader.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttentionHeader;

  /// No description provided for @seeAllLabel.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAllLabel;

  /// No description provided for @panicBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'PANIC ALERT'**
  String get panicBannerTitle;

  /// No description provided for @panicBannerBody.
  ///
  /// In en, this message translates to:
  /// **'{name} pressed panic · {time}'**
  String panicBannerBody(String name, String time);

  /// No description provided for @openButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openButtonLabel;

  /// No description provided for @missedDoseScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Missed dose'**
  String get missedDoseScreenTitle;

  /// No description provided for @missedDoseBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} has not taken {drug}'**
  String missedDoseBannerTitle(String name, String drug);

  /// No description provided for @whatHappensNextHeader.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get whatHappensNextHeader;

  /// No description provided for @missedDoseStepYouToldLabel.
  ///
  /// In en, this message translates to:
  /// **'You are told (Primary)'**
  String get missedDoseStepYouToldLabel;

  /// No description provided for @missedDoseStepSecondaryLabel.
  ///
  /// In en, this message translates to:
  /// **'Secondaries told if unseen'**
  String get missedDoseStepSecondaryLabel;

  /// No description provided for @missedDoseStepSmsLabel.
  ///
  /// In en, this message translates to:
  /// **'SMS to emergency contact if unseen'**
  String get missedDoseStepSmsLabel;

  /// No description provided for @giveMoreTimeButton.
  ///
  /// In en, this message translates to:
  /// **'Give more time (+30 min)'**
  String get giveMoreTimeButton;

  /// No description provided for @tellOtherGuardiansButton.
  ///
  /// In en, this message translates to:
  /// **'Tell other Guardians now'**
  String get tellOtherGuardiansButton;

  /// No description provided for @callButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callButtonLabel(String name);

  /// No description provided for @tappingCountsAsSeenNote.
  ///
  /// In en, this message translates to:
  /// **'Tapping any option counts as seen.'**
  String get tappingCountsAsSeenNote;

  /// No description provided for @extendSuccessSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Given 30 more minutes.'**
  String get extendSuccessSnackbar;

  /// No description provided for @extendSuccessWithDeadlineSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{name} has until {time}.'**
  String extendSuccessWithDeadlineSnackbar(String name, String time);

  /// No description provided for @escalateSuccessSnackbar.
  ///
  /// In en, this message translates to:
  /// **'{count} Secondary Guardian(s) notified.'**
  String escalateSuccessSnackbar(int count);

  /// No description provided for @escalateNoSecondarySnackbar.
  ///
  /// In en, this message translates to:
  /// **'No Secondary Guardian can see alerts yet.'**
  String get escalateNoSecondarySnackbar;

  /// No description provided for @doseAlreadyResolvedMessage.
  ///
  /// In en, this message translates to:
  /// **'This alert has already been resolved.'**
  String get doseAlreadyResolvedMessage;

  /// No description provided for @alreadyEscalatedMessage.
  ///
  /// In en, this message translates to:
  /// **'Already told the other Guardians.'**
  String get alreadyEscalatedMessage;

  /// No description provided for @callFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the call.'**
  String get callFailedSnackbar;

  /// No description provided for @emergencySettingsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency settings'**
  String get emergencySettingsScreenTitle;

  /// No description provided for @emergencySettingsButton.
  ///
  /// In en, this message translates to:
  /// **'Emergency settings'**
  String get emergencySettingsButton;

  /// No description provided for @remoteAlarmSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote alarm'**
  String get remoteAlarmSectionTitle;

  /// No description provided for @primaryOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Primary only'**
  String get primaryOnlyBadge;

  /// No description provided for @remoteAlarmDescription.
  ///
  /// In en, this message translates to:
  /// **'Rings {name}\'s phone loudly, even on silent. Use it to find them nearby.'**
  String remoteAlarmDescription(String name);

  /// No description provided for @ringAlarmButton.
  ///
  /// In en, this message translates to:
  /// **'Ring alarm'**
  String get ringAlarmButton;

  /// No description provided for @alarmDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration: {seconds} s'**
  String alarmDurationLabel(int seconds);

  /// No description provided for @stopAlarmButton.
  ///
  /// In en, this message translates to:
  /// **'Stop alarm'**
  String get stopAlarmButton;

  /// No description provided for @alarmAlreadyActiveMessage.
  ///
  /// In en, this message translates to:
  /// **'Alarm is already sounding.'**
  String get alarmAlreadyActiveMessage;

  /// No description provided for @alarmStartFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the alarm. Try again.'**
  String get alarmStartFailedSnackbar;

  /// No description provided for @alarmStopFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t stop the alarm. Try again.'**
  String get alarmStopFailedSnackbar;

  /// No description provided for @notPrimaryGuardianNote.
  ///
  /// In en, this message translates to:
  /// **'Only the Primary Guardian can use the remote alarm and set the emergency contact.'**
  String get notPrimaryGuardianNote;

  /// No description provided for @emergencyContactSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency contact'**
  String get emergencyContactSectionTitle;

  /// No description provided for @emergencyContactDescription.
  ///
  /// In en, this message translates to:
  /// **'Gets one SMS if no Guardian answers an alert in 10 minutes.'**
  String get emergencyContactDescription;

  /// No description provided for @contactNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactNameFieldLabel;

  /// No description provided for @contactPhoneFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get contactPhoneFieldLabel;

  /// No description provided for @saveContactButton.
  ///
  /// In en, this message translates to:
  /// **'Save contact'**
  String get saveContactButton;

  /// No description provided for @contactSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Contact saved.'**
  String get contactSavedSnackbar;

  /// No description provided for @contactSaveFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the contact. Try again.'**
  String get contactSaveFailedSnackbar;

  /// No description provided for @noEmergencyContactMessage.
  ///
  /// In en, this message translates to:
  /// **'No emergency contact set yet.'**
  String get noEmergencyContactMessage;

  /// No description provided for @removeContactButton.
  ///
  /// In en, this message translates to:
  /// **'Remove contact'**
  String get removeContactButton;

  /// No description provided for @contactRemovedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Contact removed.'**
  String get contactRemovedSnackbar;

  /// No description provided for @contactRemoveFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t remove the contact. Try again.'**
  String get contactRemoveFailedSnackbar;

  /// No description provided for @emergencyContactDeniedNote.
  ///
  /// In en, this message translates to:
  /// **'You can view this but only the Primary Guardian can change it.'**
  String get emergencyContactDeniedNote;

  /// No description provided for @alarmScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Alarm'**
  String get alarmScreenTitle;

  /// No description provided for @alarmLookingForYouTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Guardian is looking for you'**
  String get alarmLookingForYouTitle;

  /// No description provided for @alarmScreenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Alarm from {name} · {remaining} left'**
  String alarmScreenSubtitle(String name, String remaining);

  /// No description provided for @defaultGuardianLabel.
  ///
  /// In en, this message translates to:
  /// **'your Guardian'**
  String get defaultGuardianLabel;

  /// No description provided for @stopAlarmButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop alarm'**
  String get stopAlarmButtonLabel;

  /// No description provided for @callAlarmGuardianButton.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callAlarmGuardianButton(String name);

  /// No description provided for @stopAlarmFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t stop the alarm. Try again.'**
  String get stopAlarmFailedSnackbar;

  /// No description provided for @noActiveAlarmMessage.
  ///
  /// In en, this message translates to:
  /// **'No alarm is sounding right now.'**
  String get noActiveAlarmMessage;

  /// No description provided for @messagesScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesScreenTitle;

  /// No description provided for @noConversationsYetMessage.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get noConversationsYetMessage;

  /// No description provided for @noMessagesYetPreview.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYetPreview;

  /// No description provided for @urgentVoiceMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Urgent voice message'**
  String get urgentVoiceMessageLabel;

  /// No description provided for @loadEarlierMessagesButton.
  ///
  /// In en, this message translates to:
  /// **'Load earlier messages'**
  String get loadEarlierMessagesButton;

  /// No description provided for @startConversationMessage.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get startConversationMessage;

  /// No description provided for @messageInputHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message'**
  String get messageInputHint;

  /// No description provided for @messageSendTooltip.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get messageSendTooltip;

  /// No description provided for @sendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get sendingLabel;

  /// No description provided for @notSentTapToRetryLabel.
  ///
  /// In en, this message translates to:
  /// **'Not sent · Tap to retry'**
  String get notSentTapToRetryLabel;

  /// No description provided for @readLabel.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readLabel;

  /// No description provided for @communicationAccessDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Only Guardians with Communication access can message right now.'**
  String get communicationAccessDeniedMessage;

  /// No description provided for @messagesButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesButtonLabel;

  /// No description provided for @messageButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageButtonLabel;

  /// Bug fix (N-16, Sarim's 24 Nov retest): was the literal placeholder text '{count} new message(s)' for every count, same class of bug as N-14 (panicToldCountMessage). ICU plural form here for forward-compat with a real flutter gen-l10n run — app_localizations_en.dart's hand-written override (this project has no gen-l10n tool available) is the one actually read at runtime right now.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} new message} other{{count} new messages}}'**
  String unreadMessagesSubtitle(int count);

  /// No description provided for @quickReplyIAmFine.
  ///
  /// In en, this message translates to:
  /// **'I am fine'**
  String get quickReplyIAmFine;

  /// No description provided for @quickReplyCallMe.
  ///
  /// In en, this message translates to:
  /// **'Call me'**
  String get quickReplyCallMe;

  /// No description provided for @quickReplyYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get quickReplyYes;

  /// No description provided for @quickReplyNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get quickReplyNo;

  /// No description provided for @recordUrgentVoiceSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Record an urgent voice message'**
  String get recordUrgentVoiceSheetTitle;

  /// No description provided for @urgentVoiceWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'This will ring as a critical alert on {peerName}\'s phone, even on silent.'**
  String urgentVoiceWarningMessage(String peerName);

  /// No description provided for @tapToStartRecordingLabel.
  ///
  /// In en, this message translates to:
  /// **'Tap to start recording'**
  String get tapToStartRecordingLabel;

  /// No description provided for @recordingInProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Recording… {time}'**
  String recordingInProgressLabel(String time);

  /// No description provided for @maxLengthReachedMessage.
  ///
  /// In en, this message translates to:
  /// **'Maximum length reached (2:00).'**
  String get maxLengthReachedMessage;

  /// No description provided for @stopRecordingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopRecordingButtonLabel;

  /// No description provided for @discardRecordingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardRecordingButtonLabel;

  /// No description provided for @playPreviewButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playPreviewButtonLabel;

  /// No description provided for @sendUrgentVoiceButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendUrgentVoiceButtonLabel;

  /// No description provided for @micPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is needed to record a voice message.'**
  String get micPermissionDeniedMessage;

  /// No description provided for @voiceSendFailedGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the voice message. Try again.'**
  String get voiceSendFailedGenericMessage;

  /// No description provided for @audioDownloadFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the voice message. Try again.'**
  String get audioDownloadFailedMessage;

  /// No description provided for @playVoiceMessageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Play voice message'**
  String get playVoiceMessageTooltip;

  /// No description provided for @pauseVoiceMessageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Pause voice message'**
  String get pauseVoiceMessageTooltip;

  /// No description provided for @activityBookingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled'**
  String get activityBookingCancelled;

  /// No description provided for @activityBookingCompleted.
  ///
  /// In en, this message translates to:
  /// **'Booking completed'**
  String get activityBookingCompleted;

  /// No description provided for @activityBookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get activityBookingConfirmed;

  /// No description provided for @activityBookingRequested.
  ///
  /// In en, this message translates to:
  /// **'Visit requested'**
  String get activityBookingRequested;

  /// No description provided for @activityLogMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Activity log'**
  String get activityLogMenuItem;

  /// No description provided for @activityLogScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity Log'**
  String get activityLogScreenTitle;

  /// No description provided for @activityOrgContact.
  ///
  /// In en, this message translates to:
  /// **'Called organization'**
  String get activityOrgContact;

  /// No description provided for @activityFilterCallsLabel.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get activityFilterCallsLabel;

  /// No description provided for @activityFilterRequestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get activityFilterRequestsLabel;

  /// No description provided for @addedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String addedByLabel(String name);

  /// No description provided for @addAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Appointment'**
  String get addAppointmentTitle;

  /// No description provided for @addRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Record'**
  String get addRecordTitle;

  /// No description provided for @addVitalReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Reading'**
  String get addVitalReadingTitle;

  /// No description provided for @allCategoriesLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategoriesLabel;

  /// No description provided for @appointmentCancelledError.
  ///
  /// In en, this message translates to:
  /// **'This appointment has already been cancelled.'**
  String get appointmentCancelledError;

  /// No description provided for @appointmentCancelledLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get appointmentCancelledLabel;

  /// No description provided for @appointmentExistsError.
  ///
  /// In en, this message translates to:
  /// **'You already have an appointment at this time.'**
  String get appointmentExistsError;

  /// No description provided for @appointmentInPastError.
  ///
  /// In en, this message translates to:
  /// **'Appointments can\'t be scheduled in the past.'**
  String get appointmentInPastError;

  /// No description provided for @appointmentNotesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get appointmentNotesFieldLabel;

  /// No description provided for @appointmentSavedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Appointment saved'**
  String get appointmentSavedSnackbar;

  /// No description provided for @appointmentsButton.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsButton;

  /// No description provided for @appointmentsHistoryTabLabel.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get appointmentsHistoryTabLabel;

  /// No description provided for @appointmentsLimitError.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of upcoming appointments.'**
  String get appointmentsLimitError;

  /// No description provided for @appointmentsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointmentsScreenTitle;

  /// No description provided for @appointmentsUpcomingTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get appointmentsUpcomingTabLabel;

  /// No description provided for @askForPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Ask for price'**
  String get askForPriceLabel;

  /// No description provided for @attachFileButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Attach File'**
  String get attachFileButtonLabel;

  /// No description provided for @attachFileHelperText.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG, up to 10 MB.'**
  String get attachFileHelperText;

  /// No description provided for @removeAttachedFileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove attached file'**
  String get removeAttachedFileTooltip;

  /// No description provided for @discardChangesDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesDialogTitle;

  /// No description provided for @discardChangesDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes on this record. If you leave now, they\'ll be lost.'**
  String get discardChangesDialogBody;

  /// No description provided for @discardChangesButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardChangesButtonLabel;

  /// No description provided for @takePhotoButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhotoButtonLabel;

  /// No description provided for @bandAddressFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth Address'**
  String get bandAddressFieldLabel;

  /// No description provided for @bandAlreadyPairedMessage.
  ///
  /// In en, this message translates to:
  /// **'This Dependent already has a band paired.'**
  String get bandAlreadyPairedMessage;

  /// No description provided for @bandNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Band Name (optional)'**
  String get bandNameFieldLabel;

  /// No description provided for @bandNoDataBanner.
  ///
  /// In en, this message translates to:
  /// **'No readings have come in recently. Check that the band is powered on and nearby.'**
  String get bandNoDataBanner;

  /// No description provided for @bandStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get bandStatusLabel;

  /// No description provided for @bandStatusNoData.
  ///
  /// In en, this message translates to:
  /// **'No recent data'**
  String get bandStatusNoData;

  /// No description provided for @bandStatusNotPaired.
  ///
  /// In en, this message translates to:
  /// **'Not paired'**
  String get bandStatusNotPaired;

  /// No description provided for @bandStatusReceiving.
  ///
  /// In en, this message translates to:
  /// **'Receiving data'**
  String get bandStatusReceiving;

  /// No description provided for @bandStatusWaitingForFirstData.
  ///
  /// In en, this message translates to:
  /// **'Waiting for first data'**
  String get bandStatusWaitingForFirstData;

  /// No description provided for @bloodSugarFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Blood Sugar'**
  String get bloodSugarFieldLabel;

  /// No description provided for @bookingAlreadyOpenError.
  ///
  /// In en, this message translates to:
  /// **'You already have an open request with this provider.'**
  String get bookingAlreadyOpenError;

  /// No description provided for @bookingStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get bookingStatusCancelled;

  /// No description provided for @bookingStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get bookingStatusCompleted;

  /// No description provided for @bookingStatusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get bookingStatusConfirmed;

  /// No description provided for @bookingStatusConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'This booking\'s status has already changed.'**
  String get bookingStatusConflictMessage;

  /// No description provided for @bookingStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get bookingStatusPending;

  /// No description provided for @callToArrangeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Call to Arrange'**
  String get callToArrangeButtonLabel;

  /// No description provided for @cancelAppointmentMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Cancel appointment'**
  String get cancelAppointmentMenuItem;

  /// No description provided for @cancelBookingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelBookingButtonLabel;

  /// No description provided for @cancelLinkButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel Link'**
  String get cancelLinkButtonLabel;

  /// No description provided for @categoryNotAllowedMessage.
  ///
  /// In en, this message translates to:
  /// **'This category isn\'t allowed for records.'**
  String get categoryNotAllowedMessage;

  /// No description provided for @completeBookingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark Completed'**
  String get completeBookingButtonLabel;

  /// No description provided for @confirmBookingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmBookingButtonLabel;

  /// No description provided for @connectBandButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Connect Band'**
  String get connectBandButtonLabel;

  /// No description provided for @connectBandInstructions.
  ///
  /// In en, this message translates to:
  /// **'Turn on your band\'s Bluetooth and enter its address below to pair it.'**
  String get connectBandInstructions;

  /// No description provided for @connectBandScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Band'**
  String get connectBandScreenTitle;

  /// No description provided for @createDoctorLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Create a link anyone can open without logging in. It expires automatically.'**
  String get createDoctorLinkBody;

  /// No description provided for @createDoctorLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Doctor Link'**
  String get createDoctorLinkTitle;

  /// No description provided for @createLinkButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Create Link'**
  String get createLinkButtonLabel;

  /// No description provided for @dateFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateFieldLabel;

  /// No description provided for @deleteAppointmentConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this appointment?'**
  String get deleteAppointmentConfirmTitle;

  /// No description provided for @deleteButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButtonLabel;

  /// No description provided for @editButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButtonLabel;

  /// No description provided for @deleteRecordConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This record will be permanently removed.'**
  String get deleteRecordConfirmBody;

  /// No description provided for @deleteRecordConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this record?'**
  String get deleteRecordConfirmTitle;

  /// No description provided for @deleteMedicationScheduleConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this medicine?'**
  String get deleteMedicationScheduleConfirmTitle;

  /// No description provided for @deleteMedicationScheduleConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{drugName} will be permanently removed, not just switched off.'**
  String deleteMedicationScheduleConfirmBody(String drugName);

  /// No description provided for @medicationScheduleDeletedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Medicine deleted.'**
  String get medicationScheduleDeletedSnackbar;

  /// No description provided for @medicationScheduleDeleteFailedSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the medicine. Try again.'**
  String get medicationScheduleDeleteFailedSnackbar;

  /// No description provided for @demoDataDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'Demo data isn\'t available for this band.'**
  String get demoDataDisabledMessage;

  /// No description provided for @diastolicFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Diastolic'**
  String get diastolicFieldLabel;

  /// No description provided for @directoryButton.
  ///
  /// In en, this message translates to:
  /// **'Directory & Services'**
  String get directoryButton;

  /// No description provided for @directoryOrganizationsTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Organizations'**
  String get directoryOrganizationsTabLabel;

  /// No description provided for @emergencyNumbersSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Emergency numbers'**
  String get emergencyNumbersSectionHeader;

  /// No description provided for @directoryProvidersTabLabel.
  ///
  /// In en, this message translates to:
  /// **'Home Care'**
  String get directoryProvidersTabLabel;

  /// No description provided for @directoryScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Directory'**
  String get directoryScreenTitle;

  /// No description provided for @directoryTypeHospitalLabel.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get directoryTypeHospitalLabel;

  /// No description provided for @directoryTypePharmacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Pharmacy'**
  String get directoryTypePharmacyLabel;

  /// No description provided for @directoryTypeAmbulanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get directoryTypeAmbulanceLabel;

  /// No description provided for @directoryCallDisclaimerNote.
  ///
  /// In en, this message translates to:
  /// **'Calls go from your phone and are logged.'**
  String get directoryCallDisclaimerNote;

  /// No description provided for @doctorLinkShareIntro.
  ///
  /// In en, this message translates to:
  /// **'Here is a secure link to view the medical records:'**
  String get doctorLinkShareIntro;

  /// No description provided for @doctorLinksMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Doctor links'**
  String get doctorLinksMenuItem;

  /// No description provided for @doctorLinksScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor Links'**
  String get doctorLinksScreenTitle;

  /// No description provided for @doneButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneButtonLabel;

  /// No description provided for @downloadFileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadFileTooltip;

  /// No description provided for @editAppointmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Appointment'**
  String get editAppointmentTitle;

  /// No description provided for @editRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Record'**
  String get editRecordTitle;

  /// No description provided for @exportButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportButtonLabel;

  /// No description provided for @exportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t prepare the export. Please try again.'**
  String get exportFailedMessage;

  /// No description provided for @exportRecordsMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Export records'**
  String get exportRecordsMenuItem;

  /// No description provided for @exportScopeCompleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get exportScopeCompleteLabel;

  /// No description provided for @exportScopeMonthLabel.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get exportScopeMonthLabel;

  /// No description provided for @exportScopeYearLabel.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get exportScopeYearLabel;

  /// No description provided for @exportSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportSheetTitle;

  /// No description provided for @fileCannotBeReplacedNote.
  ///
  /// In en, this message translates to:
  /// **'The file can\'t be replaced. Delete this record and add a new one instead.'**
  String get fileCannotBeReplacedNote;

  /// No description provided for @fileTooLargeMessage.
  ///
  /// In en, this message translates to:
  /// **'This file is too large. The limit is 10 MB.'**
  String get fileTooLargeMessage;

  /// No description provided for @fromBandNote.
  ///
  /// In en, this message translates to:
  /// **'From band'**
  String get fromBandNote;

  /// No description provided for @generateDemoDataButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Generate Demo Data'**
  String get generateDemoDataButtonLabel;

  /// No description provided for @healthRecordsAccessDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to health records for this Dependent.'**
  String get healthRecordsAccessDeniedMessage;

  /// No description provided for @healthRecordsNotGrantedNote.
  ///
  /// In en, this message translates to:
  /// **'Health records access isn\'t granted yet.'**
  String get healthRecordsNotGrantedNote;

  /// No description provided for @includeVitalsFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Include Vitals'**
  String get includeVitalsFieldLabel;

  /// No description provided for @latestHeartRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest Heart Rate'**
  String get latestHeartRateLabel;

  /// No description provided for @linkExpiresInFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Link Expires In'**
  String get linkExpiresInFieldLabel;

  /// No description provided for @loadMoreButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMoreButtonLabel;

  /// No description provided for @medicalRecordsButton.
  ///
  /// In en, this message translates to:
  /// **'Medical Records'**
  String get medicalRecordsButton;

  /// No description provided for @medicalVaultScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical Vault'**
  String get medicalVaultScreenTitle;

  /// No description provided for @metricBloodPressure.
  ///
  /// In en, this message translates to:
  /// **'Blood Pressure'**
  String get metricBloodPressure;

  /// No description provided for @metricBloodSugar.
  ///
  /// In en, this message translates to:
  /// **'Blood Sugar'**
  String get metricBloodSugar;

  /// No description provided for @metricHeartRate.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get metricHeartRate;

  /// No description provided for @metricSpo2.
  ///
  /// In en, this message translates to:
  /// **'SpO2'**
  String get metricSpo2;

  /// No description provided for @metricTemperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get metricTemperature;

  /// No description provided for @moreSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreSectionHeader;

  /// No description provided for @myBandScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My Band'**
  String get myBandScreenTitle;

  /// No description provided for @nearMeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Near Me'**
  String get nearMeButtonLabel;

  /// No description provided for @nearYouLabel.
  ///
  /// In en, this message translates to:
  /// **'Near you'**
  String get nearYouLabel;

  /// No description provided for @nearestFirstSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Nearest first'**
  String get nearestFirstSectionHeader;

  /// No description provided for @openTwentyFourHoursOnlyLabel.
  ///
  /// In en, this message translates to:
  /// **'Open 24 h only'**
  String get openTwentyFourHoursOnlyLabel;

  /// No description provided for @noActivityMessage.
  ///
  /// In en, this message translates to:
  /// **'No activity yet.'**
  String get noActivityMessage;

  /// No description provided for @noDirectoryResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'No results found.'**
  String get noDirectoryResultsMessage;

  /// No description provided for @noDoctorLinksMessage.
  ///
  /// In en, this message translates to:
  /// **'No doctor links yet.'**
  String get noDoctorLinksMessage;

  /// No description provided for @noPastAppointmentsMessage.
  ///
  /// In en, this message translates to:
  /// **'No past appointments.'**
  String get noPastAppointmentsMessage;

  /// No description provided for @noPreferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'No preference'**
  String get noPreferenceLabel;

  /// No description provided for @noRecordsMessage.
  ///
  /// In en, this message translates to:
  /// **'No records yet.'**
  String get noRecordsMessage;

  /// No description provided for @noSecondariesMessage.
  ///
  /// In en, this message translates to:
  /// **'No Secondary Guardians yet.'**
  String get noSecondariesMessage;

  /// No description provided for @noUpcomingAppointmentsMessage.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments.'**
  String get noUpcomingAppointmentsMessage;

  /// No description provided for @noVitalsReadingsMessage.
  ///
  /// In en, this message translates to:
  /// **'No readings yet.'**
  String get noVitalsReadingsMessage;

  /// No description provided for @notPrimaryGuardianMessage.
  ///
  /// In en, this message translates to:
  /// **'Only the Primary Guardian can do this.'**
  String get notPrimaryGuardianMessage;

  /// No description provided for @noteTooLongError.
  ///
  /// In en, this message translates to:
  /// **'The note is too long. Keep it under 300 characters.'**
  String get noteTooLongError;

  /// No description provided for @nothingSentToProviderNote.
  ///
  /// In en, this message translates to:
  /// **'Nothing is sent to the provider — this is just a note for your own records.'**
  String get nothingSentToProviderNote;

  /// No description provided for @openedCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Opened {count} time(s)'**
  String openedCountLabel(int count);

  /// No description provided for @pairButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get pairButtonLabel;

  /// No description provided for @pickTimeButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Pick Time'**
  String get pickTimeButtonLabel;

  /// No description provided for @preferredTimeFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Preferred Time'**
  String get preferredTimeFieldLabel;

  /// No description provided for @preparingExportMessage.
  ///
  /// In en, this message translates to:
  /// **'Preparing your export…'**
  String get preparingExportMessage;

  /// No description provided for @providerNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Provider Name'**
  String get providerNameFieldLabel;

  /// No description provided for @recordAccessMenuItem.
  ///
  /// In en, this message translates to:
  /// **'Record access'**
  String get recordAccessMenuItem;

  /// No description provided for @recordAccessScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Record Access'**
  String get recordAccessScreenTitle;

  /// No description provided for @recordCategoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recordCategoryAll;

  /// No description provided for @recordCategoryFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recordCategoryFieldLabel;

  /// No description provided for @recordCategoryHelperText.
  ///
  /// In en, this message translates to:
  /// **'Choose what kind of record this is.'**
  String get recordCategoryHelperText;

  /// No description provided for @recordCategoryLabReport.
  ///
  /// In en, this message translates to:
  /// **'Lab Report'**
  String get recordCategoryLabReport;

  /// No description provided for @recordCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get recordCategoryOther;

  /// No description provided for @recordCategoryPrescription.
  ///
  /// In en, this message translates to:
  /// **'Prescription'**
  String get recordCategoryPrescription;

  /// No description provided for @recordCategoryXray.
  ///
  /// In en, this message translates to:
  /// **'X-ray'**
  String get recordCategoryXray;

  /// No description provided for @recordDateFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Record Date'**
  String get recordDateFieldLabel;

  /// No description provided for @recordModifyDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to modify this record.'**
  String get recordModifyDeniedMessage;

  /// No description provided for @recordNeedsContentError.
  ///
  /// In en, this message translates to:
  /// **'Add a file or some notes before saving.'**
  String get recordNeedsContentError;

  /// No description provided for @recordNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This record could not be found.'**
  String get recordNotFoundMessage;

  /// No description provided for @recordNotesFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get recordNotesFieldLabel;

  /// No description provided for @recordNotesHelperText.
  ///
  /// In en, this message translates to:
  /// **'Required if you\'re not attaching a file.'**
  String get recordNotesHelperText;

  /// No description provided for @recordTitleFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recordTitleFieldLabel;

  /// No description provided for @recordTitleHelperText.
  ///
  /// In en, this message translates to:
  /// **'A short name you\'ll recognize later, e.g. \"Dr. Ahmed - blood test\".'**
  String get recordTitleHelperText;

  /// No description provided for @recordValidationErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check the details and try again.'**
  String get recordValidationErrorMessage;

  /// No description provided for @recordsLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of medical records.'**
  String get recordsLimitMessage;

  /// No description provided for @requestVisitButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Request Visit'**
  String get requestVisitButtonLabel;

  /// No description provided for @requestVisitScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Request a Visit'**
  String get requestVisitScreenTitle;

  /// No description provided for @requestedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Requested by'**
  String get requestedByLabel;

  /// No description provided for @sampleEntryLabel.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get sampleEntryLabel;

  /// No description provided for @saveRequestButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Save Request'**
  String get saveRequestButtonLabel;

  /// No description provided for @searchDirectoryHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or specialization'**
  String get searchDirectoryHint;

  /// No description provided for @shareLimitError.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of active doctor links.'**
  String get shareLimitError;

  /// No description provided for @shareStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get shareStatusActive;

  /// No description provided for @shareStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get shareStatusExpired;

  /// No description provided for @shareStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get shareStatusRevoked;

  /// No description provided for @spo2FieldLabel.
  ///
  /// In en, this message translates to:
  /// **'SpO2 (%)'**
  String get spo2FieldLabel;

  /// No description provided for @sugarContextAfterMeal.
  ///
  /// In en, this message translates to:
  /// **'After meal'**
  String get sugarContextAfterMeal;

  /// No description provided for @sugarContextFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get sugarContextFasting;

  /// No description provided for @sugarContextFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Context (optional)'**
  String get sugarContextFieldLabel;

  /// No description provided for @sugarContextNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get sugarContextNone;

  /// No description provided for @sugarContextRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get sugarContextRandom;

  /// No description provided for @systolicFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Systolic'**
  String get systolicFieldLabel;

  /// No description provided for @temperatureFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperatureFieldLabel;

  /// No description provided for @tooManyOpenBookingsError.
  ///
  /// In en, this message translates to:
  /// **'You have too many open requests already. Cancel one first.'**
  String get tooManyOpenBookingsError;

  /// No description provided for @unitFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unitFieldLabel;

  /// No description provided for @unpairBandConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This band will be unpaired from this Dependent.'**
  String get unpairBandConfirmBody;

  /// No description provided for @unpairBandConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpair this band?'**
  String get unpairBandConfirmTitle;

  /// No description provided for @unpairButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get unpairButtonLabel;

  /// No description provided for @unsupportedFileMessage.
  ///
  /// In en, this message translates to:
  /// **'This file type isn\'t supported. Use PDF, JPG, or PNG.'**
  String get unsupportedFileMessage;

  /// No description provided for @visitNoteFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get visitNoteFieldLabel;

  /// No description provided for @visitRequestSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your visit request has been saved.'**
  String get visitRequestSavedMessage;

  /// No description provided for @vitalNoteFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get vitalNoteFieldLabel;

  /// No description provided for @vitalOutOfRangeMessage.
  ///
  /// In en, this message translates to:
  /// **'This value looks out of range. Please check it.'**
  String get vitalOutOfRangeMessage;

  /// No description provided for @vitalsButton.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get vitalsButton;

  /// No description provided for @vitalsHistoryHeader.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get vitalsHistoryHeader;

  /// No description provided for @vitalsLimitMessage.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the limit of vitals readings.'**
  String get vitalsLimitMessage;

  /// No description provided for @vitalsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Vitals'**
  String get vitalsScreenTitle;

  /// No description provided for @vitalsRangeTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get vitalsRangeTodayLabel;

  /// No description provided for @vitalsRangeSevenDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get vitalsRangeSevenDaysLabel;

  /// No description provided for @vitalsRangeThirtyDaysLabel.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get vitalsRangeThirtyDaysLabel;

  /// No description provided for @vitalsNumbersDisclaimerNote.
  ///
  /// In en, this message translates to:
  /// **'Numbers only. Ask the doctor what they mean.'**
  String get vitalsNumbersDisclaimerNote;

  /// No description provided for @addReadingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'+ Add reading'**
  String get addReadingButtonLabel;

  /// No description provided for @exportVitalsPdfLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Export vitals PDF'**
  String get exportVitalsPdfLinkLabel;

  /// No description provided for @wearableBandButton.
  ///
  /// In en, this message translates to:
  /// **'Wearable Band'**
  String get wearableBandButton;

  /// No description provided for @shareIdScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'My ID'**
  String get shareIdScreenTitle;

  /// No description provided for @shareIdScreenExplanation.
  ///
  /// In en, this message translates to:
  /// **'Show this to your Guardian, or copy or share it so they can link you.'**
  String get shareIdScreenExplanation;

  /// No description provided for @copyIdButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy ID'**
  String get copyIdButtonLabel;

  /// No description provided for @idCopiedConfirmation.
  ///
  /// In en, this message translates to:
  /// **'ID copied'**
  String get idCopiedConfirmation;

  /// No description provided for @shareIdButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareIdButtonLabel;

  /// No description provided for @shareIdShareIntro.
  ///
  /// In en, this message translates to:
  /// **'Here is my Humsafar ID:'**
  String get shareIdShareIntro;

  /// No description provided for @viewShareMyIdButton.
  ///
  /// In en, this message translates to:
  /// **'View & Share My ID'**
  String get viewShareMyIdButton;

  /// No description provided for @myIdMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'My ID'**
  String get myIdMenuLabel;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutButton;

  /// No description provided for @cameraButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraButtonLabel;

  /// No description provided for @cameraScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get cameraScreenTitle;

  /// No description provided for @cameraNotPairedMessage.
  ///
  /// In en, this message translates to:
  /// **'No camera has been paired for this Dependent yet.'**
  String get cameraNotPairedMessage;

  /// No description provided for @cameraOfflineError.
  ///
  /// In en, this message translates to:
  /// **'The camera is paired but isn\'t reachable right now.'**
  String get cameraOfflineError;

  /// No description provided for @moduleAccessDeniedCameraError.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view this camera.'**
  String get moduleAccessDeniedCameraError;

  /// No description provided for @cameraMaxViewersError.
  ///
  /// In en, this message translates to:
  /// **'Too many Guardians are already watching. Try again shortly.'**
  String get cameraMaxViewersError;

  /// No description provided for @startWatchingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Start Watching'**
  String get startWatchingButtonLabel;

  /// No description provided for @stopWatchingButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop Watching'**
  String get stopWatchingButtonLabel;

  /// No description provided for @cameraWatchingPlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Live video isn\'t wired up yet - this screen tracks the watch session; the picture itself is a later step.'**
  String get cameraWatchingPlaceholderMessage;

  /// No description provided for @cameraViewerCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} watching now'**
  String cameraViewerCountLabel(int count);

  /// No description provided for @savedClipsButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Saved Clips'**
  String get savedClipsButtonLabel;

  /// No description provided for @cameraClipsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved Clips'**
  String get cameraClipsScreenTitle;

  /// No description provided for @noSavedClipsMessage.
  ///
  /// In en, this message translates to:
  /// **'No saved clips yet.'**
  String get noSavedClipsMessage;

  /// No description provided for @clipTriggerPanicLabel.
  ///
  /// In en, this message translates to:
  /// **'Panic Mode'**
  String get clipTriggerPanicLabel;

  /// No description provided for @clipTriggerAlarmLabel.
  ///
  /// In en, this message translates to:
  /// **'Remote Alarm'**
  String get clipTriggerAlarmLabel;

  /// No description provided for @clipStatusUploaded.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get clipStatusUploaded;

  /// No description provided for @clipStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Recording...'**
  String get clipStatusPending;

  /// No description provided for @clipStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get clipStatusMissed;

  /// No description provided for @downloadClipButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadClipButtonLabel;

  /// No description provided for @deleteClipButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteClipButtonLabel;

  /// No description provided for @deleteClipConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this clip?'**
  String get deleteClipConfirmTitle;

  /// No description provided for @deleteClipConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This saved clip will be removed.'**
  String get deleteClipConfirmBody;

  /// No description provided for @clipDeletedConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Clip deleted'**
  String get clipDeletedConfirmation;

  /// No description provided for @cameraBeingViewedBanner.
  ///
  /// In en, this message translates to:
  /// **'A Guardian is watching your camera right now'**
  String get cameraBeingViewedBanner;

  /// No description provided for @cameraModeMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Use this phone as camera'**
  String get cameraModeMenuLabel;

  /// No description provided for @cameraModeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera mode'**
  String get cameraModeScreenTitle;

  /// No description provided for @cameraModeIntroMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn this phone into a camera that Guardians can watch. Keep it plugged in, connected to Wi-Fi, and left open on this screen.'**
  String get cameraModeIntroMessage;

  /// No description provided for @cameraModeNameFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Camera name (optional)'**
  String get cameraModeNameFieldLabel;

  /// No description provided for @cameraModeNameFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Living room'**
  String get cameraModeNameFieldHint;

  /// No description provided for @cameraModePairButton.
  ///
  /// In en, this message translates to:
  /// **'Pair this phone as camera'**
  String get cameraModePairButton;

  /// No description provided for @cameraModePairedIdleStatus.
  ///
  /// In en, this message translates to:
  /// **'Paired. Waiting for a Guardian to watch.'**
  String get cameraModePairedIdleStatus;

  /// No description provided for @cameraModeVideoPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Live video isn\'t wired up yet - this screen tracks the pairing and watch status; sending the picture itself is a later step.'**
  String get cameraModeVideoPendingNote;

  /// No description provided for @cameraModeStopButton.
  ///
  /// In en, this message translates to:
  /// **'Stop being this Dependent\'s camera'**
  String get cameraModeStopButton;

  /// No description provided for @cameraModeStopConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop camera mode?'**
  String get cameraModeStopConfirmTitle;

  /// No description provided for @cameraModeStopConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This phone will stop being paired as a camera. Any Guardian currently watching will be disconnected.'**
  String get cameraModeStopConfirmBody;

  /// No description provided for @cameraModeKeepOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Keep this screen open while this phone is acting as the camera.'**
  String get cameraModeKeepOpenHint;

  /// No description provided for @cameraModeSetPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a PIN for this camera'**
  String get cameraModeSetPinTitle;

  /// No description provided for @cameraModePinFieldHint.
  ///
  /// In en, this message translates to:
  /// **'4-digit PIN'**
  String get cameraModePinFieldHint;

  /// No description provided for @cameraModeSetPinButton.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get cameraModeSetPinButton;

  /// No description provided for @cameraModeEnterPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN to stop camera mode'**
  String get cameraModeEnterPinTitle;

  /// No description provided for @cameraModeWrongPinError.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN. Try again.'**
  String get cameraModeWrongPinError;

  /// No description provided for @analyticsButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsButtonLabel;

  /// No description provided for @analyticsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analyticsScreenTitle;

  /// No description provided for @analyticsDays7Label.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get analyticsDays7Label;

  /// No description provided for @analyticsDays30Label.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get analyticsDays30Label;

  /// No description provided for @analyticsDays90Label.
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get analyticsDays90Label;

  /// No description provided for @adherenceSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Medication adherence'**
  String get adherenceSectionHeader;

  /// No description provided for @adherenceRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Adherence rate'**
  String get adherenceRateLabel;

  /// No description provided for @adherenceTakenLabel.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get adherenceTakenLabel;

  /// No description provided for @adherenceMissedLabel.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get adherenceMissedLabel;

  /// No description provided for @adherenceWaitingLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get adherenceWaitingLabel;

  /// No description provided for @adherenceStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'Streak: {days} days'**
  String adherenceStreakLabel(int days);

  /// No description provided for @adherenceChangeVsPreviousLabel.
  ///
  /// In en, this message translates to:
  /// **'Change vs previous period'**
  String get adherenceChangeVsPreviousLabel;

  /// No description provided for @adherencePerMedicineHeader.
  ///
  /// In en, this message translates to:
  /// **'By medicine'**
  String get adherencePerMedicineHeader;

  /// No description provided for @adherenceAccessDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view medication adherence for this Dependent.'**
  String get adherenceAccessDeniedMessage;

  /// No description provided for @noAdherenceDataMessage.
  ///
  /// In en, this message translates to:
  /// **'No medication data yet for this period.'**
  String get noAdherenceDataMessage;

  /// No description provided for @vitalsSectionHeader.
  ///
  /// In en, this message translates to:
  /// **'Vitals trends'**
  String get vitalsSectionHeader;

  /// No description provided for @vitalsAccessDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to view vitals trends for this Dependent.'**
  String get vitalsAccessDeniedMessage;

  /// No description provided for @vitalsMetricCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Readings'**
  String get vitalsMetricCountLabel;

  /// No description provided for @vitalsMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Min'**
  String get vitalsMinLabel;

  /// No description provided for @vitalsMaxLabel.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get vitalsMaxLabel;

  /// No description provided for @vitalsAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get vitalsAverageLabel;

  /// No description provided for @vitalsLatestLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get vitalsLatestLabel;

  /// No description provided for @vitalsTrendLabel.
  ///
  /// In en, this message translates to:
  /// **'Trend'**
  String get vitalsTrendLabel;

  /// No description provided for @vitalsTrendRising.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get vitalsTrendRising;

  /// No description provided for @vitalsTrendFalling.
  ///
  /// In en, this message translates to:
  /// **'Falling'**
  String get vitalsTrendFalling;

  /// No description provided for @vitalsTrendSteady.
  ///
  /// In en, this message translates to:
  /// **'Steady'**
  String get vitalsTrendSteady;

  /// No description provided for @noVitalsTrendDataMessage.
  ///
  /// In en, this message translates to:
  /// **'No vitals data yet for this period.'**
  String get noVitalsTrendDataMessage;

  /// No description provided for @bloodPressureChartSystolicOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Chart shows the systolic (top) number only.'**
  String get bloodPressureChartSystolicOnlyNote;

  /// No description provided for @callDependentButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callDependentButtonLabel;

  /// No description provided for @callButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callButtonTooltip;

  /// No description provided for @voiceCallOption.
  ///
  /// In en, this message translates to:
  /// **'Voice call'**
  String get voiceCallOption;

  /// No description provided for @videoCallOption.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get videoCallOption;

  /// No description provided for @callStartingLabel.
  ///
  /// In en, this message translates to:
  /// **'Starting call…'**
  String get callStartingLabel;

  /// No description provided for @callRingingLabel.
  ///
  /// In en, this message translates to:
  /// **'Calling…'**
  String get callRingingLabel;

  /// No description provided for @callFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the call. Please try again.'**
  String get callFailedMessage;

  /// No description provided for @callDeclinedMessage.
  ///
  /// In en, this message translates to:
  /// **'Call declined.'**
  String get callDeclinedMessage;

  /// No description provided for @callNoAnswerMessage.
  ///
  /// In en, this message translates to:
  /// **'No answer.'**
  String get callNoAnswerMessage;

  /// No description provided for @callEndedMessage.
  ///
  /// In en, this message translates to:
  /// **'Call ended.'**
  String get callEndedMessage;

  /// No description provided for @callScreenOkButton.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get callScreenOkButton;

  /// No description provided for @declineCallButton.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get declineCallButton;

  /// No description provided for @acceptCallButton.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptCallButton;

  /// No description provided for @incomingVideoCallLabel.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get incomingVideoCallLabel;

  /// No description provided for @incomingVoiceCallLabel.
  ///
  /// In en, this message translates to:
  /// **'Incoming voice call'**
  String get incomingVoiceCallLabel;

  /// No description provided for @callConnectingLabel.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get callConnectingLabel;

  /// No description provided for @callAlreadyEndedMessage.
  ///
  /// In en, this message translates to:
  /// **'This call has already ended.'**
  String get callAlreadyEndedMessage;

  /// No description provided for @cancelCallTooltip.
  ///
  /// In en, this message translates to:
  /// **'Cancel call'**
  String get cancelCallTooltip;

  /// No description provided for @muteMicTooltip.
  ///
  /// In en, this message translates to:
  /// **'Mute microphone'**
  String get muteMicTooltip;

  /// No description provided for @unmuteMicTooltip.
  ///
  /// In en, this message translates to:
  /// **'Unmute microphone'**
  String get unmuteMicTooltip;

  /// No description provided for @speakerOnTooltip.
  ///
  /// In en, this message translates to:
  /// **'Turn off speaker'**
  String get speakerOnTooltip;

  /// No description provided for @speakerOffTooltip.
  ///
  /// In en, this message translates to:
  /// **'Turn on speaker'**
  String get speakerOffTooltip;

  /// No description provided for @alertsOpenTabLabelNoCount.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get alertsOpenTabLabelNoCount;

  /// No description provided for @alertsNoticesTabLabelNoCount.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get alertsNoticesTabLabelNoCount;

  /// No description provided for @createAccountConsentText.
  ///
  /// In en, this message translates to:
  /// **'By creating an account you agree to the Privacy Policy and Terms.'**
  String get createAccountConsentText;

  /// No description provided for @createAccountPrivacyLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get createAccountPrivacyLinkLabel;

  /// No description provided for @createAccountTermsLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get createAccountTermsLinkLabel;

  /// No description provided for @legalPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get legalPrivacyTitle;

  /// No description provided for @legalTermsTitle.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get legalTermsTitle;

  /// No description provided for @legalDraftVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'v0.2 (draft) · 23 Nov 2026'**
  String get legalDraftVersionLabel;

  /// No description provided for @privacyWhatThisIsTitle.
  ///
  /// In en, this message translates to:
  /// **'What this is'**
  String get privacyWhatThisIsTitle;

  /// No description provided for @privacyWhatThisIsBody.
  ///
  /// In en, this message translates to:
  /// **'Humsafar helps a family look after someone they love. It is a final-year university project, so this is a prototype. Please read this page before you register.'**
  String get privacyWhatThisIsBody;

  /// No description provided for @privacyWhatWeCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'What we collect'**
  String get privacyWhatWeCollectTitle;

  /// No description provided for @privacyWhatWeCollectBody.
  ///
  /// In en, this message translates to:
  /// **'• Your name, email address, phone number and password. The password is stored scrambled, never as plain text.\n• For a Dependent: a CNIC number and a live photo to check who they are. Your photo is used only to check that you are a real person. Humsafar does not store it.\n• The location of the Dependent\'s phone.\n• Health information that the Dependent or a Guardian enters: medicines, readings (blood pressure, sugar, SpO2, temperature), records, appointments and wellness check answers.\n• Messages and voice messages.\n• Camera video while a Guardian is watching, and short clips after a Panic or alarm.\n• A notification code for your phone, and a log of who did what (the audit log).'**
  String get privacyWhatWeCollectBody;

  /// No description provided for @privacyWhyWeCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Why we collect it'**
  String get privacyWhyWeCollectTitle;

  /// No description provided for @privacyWhyWeCollectBody.
  ///
  /// In en, this message translates to:
  /// **'To keep the Dependent safe: to alert Guardians in an emergency, to send medicine and wellness reminders, to show where the Dependent is, and to keep their records in one place. We do not sell your data and we do not show ads.'**
  String get privacyWhyWeCollectBody;

  /// No description provided for @privacyWhoCanSeeTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can see it'**
  String get privacyWhoCanSeeTitle;

  /// No description provided for @privacyWhoCanSeeBody.
  ///
  /// In en, this message translates to:
  /// **'• The Primary Guardian can see everything about their Dependent.\n• A Secondary Guardian sees only what the Primary Guardian allows.\n• The Dependent sees their own information, and can see who is watching the camera.\n• An emergency contact gets a text message only when an emergency alert reaches them.\n• A doctor link opens only the records the Guardian chose, for a limited time.'**
  String get privacyWhoCanSeeBody;

  /// No description provided for @privacyServicesWeUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Services we use'**
  String get privacyServicesWeUseTitle;

  /// No description provided for @privacyServicesWeUseBody.
  ///
  /// In en, this message translates to:
  /// **'Hosting (Render), notifications (Firebase), and calls and live video (ZegoCloud). Text messages (SMS) are simulated in this prototype.'**
  String get privacyServicesWeUseBody;

  /// No description provided for @privacyHowWeProtectTitle.
  ///
  /// In en, this message translates to:
  /// **'How we protect it'**
  String get privacyHowWeProtectTitle;

  /// No description provided for @privacyHowWeProtectBody.
  ///
  /// In en, this message translates to:
  /// **'Data travels over HTTPS. Record files, video clips and reports are stored encrypted. Too many wrong passwords or codes are blocked for a while. Live video is protected on its way through the video provider, but it is not end-to-end encrypted.'**
  String get privacyHowWeProtectBody;

  /// No description provided for @privacyHowLongWeKeepTitle.
  ///
  /// In en, this message translates to:
  /// **'How long we keep it'**
  String get privacyHowLongWeKeepTitle;

  /// No description provided for @privacyHowLongWeKeepBody.
  ///
  /// In en, this message translates to:
  /// **'While your account is open. After an account is closed, it can be reopened for 60 days. After that the data is deleted, or the identity is removed. The activity log is kept one year longer.'**
  String get privacyHowLongWeKeepBody;

  /// No description provided for @privacyYourChoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your choices'**
  String get privacyYourChoicesTitle;

  /// No description provided for @privacyYourChoicesBody.
  ///
  /// In en, this message translates to:
  /// **'You can close your account in Settings. The Primary Guardian can hide record categories from a Secondary Guardian, and can change what each Secondary may do.'**
  String get privacyYourChoicesBody;

  /// No description provided for @privacyNotMedicalAdviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Not medical advice'**
  String get privacyNotMedicalAdviceTitle;

  /// No description provided for @privacyNotMedicalAdviceBody.
  ///
  /// In en, this message translates to:
  /// **'Humsafar shows numbers and reminders. It does not diagnose or say whether a reading is good or bad. Ask a doctor what a reading means.'**
  String get privacyNotMedicalAdviceBody;

  /// No description provided for @privacyContactTitle.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get privacyContactTitle;

  /// No description provided for @privacyContactBody.
  ///
  /// In en, this message translates to:
  /// **'Humsafar project team: humsafar.app.pk@gmail.com.'**
  String get privacyContactBody;

  /// No description provided for @termsAPrototypeTitle.
  ///
  /// In en, this message translates to:
  /// **'A prototype'**
  String get termsAPrototypeTitle;

  /// No description provided for @termsAPrototypeBody.
  ///
  /// In en, this message translates to:
  /// **'Humsafar is a student project. It can change, stop working or lose test data. It is provided as it is, with no promise that it will always work.'**
  String get termsAPrototypeBody;

  /// No description provided for @termsWhoCanUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can use it'**
  String get termsWhoCanUseTitle;

  /// No description provided for @termsWhoCanUseBody.
  ///
  /// In en, this message translates to:
  /// **'Guardians must be adults (18 or older). A Guardian may link a Dependent only with that person\'s knowledge and agreement.'**
  String get termsWhoCanUseBody;

  /// No description provided for @termsYourResponsibilitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your responsibilities'**
  String get termsYourResponsibilitiesTitle;

  /// No description provided for @termsYourResponsibilitiesBody.
  ///
  /// In en, this message translates to:
  /// **'Give correct information. Keep your password private. Do not use Humsafar to track or watch someone who does not know. Do not use it for anything illegal.'**
  String get termsYourResponsibilitiesBody;

  /// No description provided for @termsNotEmergencyServiceTitle.
  ///
  /// In en, this message translates to:
  /// **'It is not an emergency service'**
  String get termsNotEmergencyServiceTitle;

  /// No description provided for @termsNotEmergencyServiceBody.
  ///
  /// In en, this message translates to:
  /// **'The Panic button and alerts can be delayed by the internet, the phone or its battery. In a real emergency, also call the emergency numbers (Edhi 115, Rescue 1122, Police 15).'**
  String get termsNotEmergencyServiceBody;

  /// No description provided for @termsHealthInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Health information'**
  String get termsHealthInformationTitle;

  /// No description provided for @termsHealthInformationBody.
  ///
  /// In en, this message translates to:
  /// **'What you enter is for your own records. It is not medical advice.'**
  String get termsHealthInformationBody;

  /// No description provided for @termsAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get termsAccountsTitle;

  /// No description provided for @termsAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'You can close your account at any time. We may close an account that is misused.'**
  String get termsAccountsBody;

  /// No description provided for @termsChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get termsChangesTitle;

  /// No description provided for @termsChangesBody.
  ///
  /// In en, this message translates to:
  /// **'We may update this page. The version is shown at the top.'**
  String get termsChangesBody;

  /// No description provided for @bandBluetoothPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth and location permissions are needed to scan for your band. Please allow them in your phone\'s Settings.'**
  String get bandBluetoothPermissionDeniedMessage;

  /// No description provided for @bandScanButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan for Band'**
  String get bandScanButtonLabel;

  /// No description provided for @bandScanningMessage.
  ///
  /// In en, this message translates to:
  /// **'Scanning for your Humsafar Band…'**
  String get bandScanningMessage;

  /// No description provided for @bandScanTimeoutMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find a nearby Humsafar Band. Make sure it\'s turned on and close to your phone, or enter its address below.'**
  String get bandScanTimeoutMessage;

  /// No description provided for @bandBluetoothOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is turned off. Turn it on, then tap Scan again.'**
  String get bandBluetoothOffMessage;

  /// No description provided for @liveBandBlockedByCameraModeMessage.
  ///
  /// In en, this message translates to:
  /// **'This phone is acting as a camera right now, so it can\'t also run a live band session.'**
  String get liveBandBlockedByCameraModeMessage;

  /// No description provided for @cameraModeRecordingClipStatus.
  ///
  /// In en, this message translates to:
  /// **'Recording a clip for your Guardian…'**
  String get cameraModeRecordingClipStatus;

  /// No description provided for @cameraOnlyLoginHint.
  ///
  /// In en, this message translates to:
  /// **'Setting up a spare phone as a Dependent\'s camera?'**
  String get cameraOnlyLoginHint;

  /// No description provided for @cameraOnlyLoginButton.
  ///
  /// In en, this message translates to:
  /// **'Set up this phone as a camera'**
  String get cameraOnlyLoginButton;

  /// No description provided for @cameraOnlyLoginGuardianError.
  ///
  /// In en, this message translates to:
  /// **'This option is only for a Dependent account.'**
  String get cameraOnlyLoginGuardianError;

  /// No description provided for @bandTapToConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to connect'**
  String get bandTapToConnectHint;

  /// No description provided for @bandScanAgainLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Not your band? Scan again'**
  String get bandScanAgainLinkLabel;

  /// No description provided for @bandEnterManuallyLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter the address manually instead'**
  String get bandEnterManuallyLinkLabel;

  /// No description provided for @bandBackToScanLinkLabel.
  ///
  /// In en, this message translates to:
  /// **'Scan for my band instead'**
  String get bandBackToScanLinkLabel;

  /// No description provided for @liveReadingsButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Live Readings'**
  String get liveReadingsButtonLabel;

  /// No description provided for @liveBandScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Live Band Readings'**
  String get liveBandScreenTitle;

  /// No description provided for @liveBandRequestingPermissionsMessage.
  ///
  /// In en, this message translates to:
  /// **'Asking for Bluetooth permission…'**
  String get liveBandRequestingPermissionsMessage;

  /// No description provided for @liveBandScanningMessage.
  ///
  /// In en, this message translates to:
  /// **'Looking for your Humsafar Band…'**
  String get liveBandScanningMessage;

  /// No description provided for @liveBandConnectingMessage.
  ///
  /// In en, this message translates to:
  /// **'Connecting to your band…'**
  String get liveBandConnectingMessage;

  /// No description provided for @liveBandConnectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get liveBandConnectedMessage;

  /// No description provided for @liveBandDisconnectedMessage.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get liveBandDisconnectedMessage;

  /// No description provided for @liveBandReconnectPromptMessage.
  ///
  /// In en, this message translates to:
  /// **'Your band disconnected. Tap below to reconnect.'**
  String get liveBandReconnectPromptMessage;

  /// No description provided for @liveBandReconnectButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reconnect'**
  String get liveBandReconnectButtonLabel;

  /// No description provided for @liveBandConnectFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect to the band. Make sure it\'s turned on and nearby, then try again.'**
  String get liveBandConnectFailedMessage;

  /// No description provided for @liveBandNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find a nearby Humsafar Band. Make sure it\'s turned on and close to your phone.'**
  String get liveBandNotFoundMessage;

  /// No description provided for @liveBandPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth and location permissions are needed to connect to your band. Please allow them in your phone\'s Settings.'**
  String get liveBandPermissionDeniedMessage;

  /// No description provided for @liveHeartRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Heart Rate'**
  String get liveHeartRateLabel;

  /// No description provided for @liveSpo2Label.
  ///
  /// In en, this message translates to:
  /// **'Oxygen (SpO2)'**
  String get liveSpo2Label;

  /// No description provided for @liveTemperatureLabel.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get liveTemperatureLabel;

  /// No description provided for @liveStepsLabel.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get liveStepsLabel;

  /// No description provided for @liveNoReadingYetLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a reading…'**
  String get liveNoReadingYetLabel;

  /// No description provided for @liveBandSyncingMessage.
  ///
  /// In en, this message translates to:
  /// **'Sending readings to your Guardian…'**
  String get liveBandSyncingMessage;

  /// No description provided for @liveBandLastSyncedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last sent'**
  String get liveBandLastSyncedLabel;

  /// No description provided for @changePasswordScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordScreenTitle;

  /// No description provided for @otherPhonesSignedOutNote.
  ///
  /// In en, this message translates to:
  /// **'Your other phones are signed out'**
  String get otherPhonesSignedOutNote;

  /// No description provided for @thisPhoneStaysSignedInNote.
  ///
  /// In en, this message translates to:
  /// **'This phone stays signed in.'**
  String get thisPhoneStaysSignedInNote;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmNewPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPasswordLabel;

  /// No description provided for @newPasswordRule1.
  ///
  /// In en, this message translates to:
  /// **'At least 8 characters.'**
  String get newPasswordRule1;

  /// No description provided for @newPasswordRule2.
  ///
  /// In en, this message translates to:
  /// **'Not a common password, such as 12345678.'**
  String get newPasswordRule2;

  /// No description provided for @newPasswordRule3.
  ///
  /// In en, this message translates to:
  /// **'Different from your current password.'**
  String get newPasswordRule3;

  /// No description provided for @changePasswordButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePasswordButtonLabel;

  /// No description provided for @changePasswordSuccessSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Your other phones were signed out.'**
  String get changePasswordSuccessSnackbar;

  /// No description provided for @wrongCurrentPasswordError.
  ///
  /// In en, this message translates to:
  /// **'That\'s not your current password.'**
  String get wrongCurrentPasswordError;

  /// No description provided for @passwordUnchangedError.
  ///
  /// In en, this message translates to:
  /// **'That\'s already your password. Choose a different one.'**
  String get passwordUnchangedError;

  /// No description provided for @tooManyPasswordAttemptsMessage.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s.'**
  String tooManyPasswordAttemptsMessage(int seconds);

  /// No description provided for @accountMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountMenuTooltip;

  /// No description provided for @logoutConfirmTitleGuardian.
  ///
  /// In en, this message translates to:
  /// **'Log out of Humsafar?'**
  String get logoutConfirmTitleGuardian;

  /// No description provided for @logoutConfirmBodyGuardian.
  ///
  /// In en, this message translates to:
  /// **'You will be signed out on every phone where you use Humsafar.'**
  String get logoutConfirmBodyGuardian;

  /// No description provided for @logoutConfirmWarningGuardian.
  ///
  /// In en, this message translates to:
  /// **'You will not get alerts, calls or messages until you log in again.'**
  String get logoutConfirmWarningGuardian;

  /// No description provided for @logoutConfirmTitleDependent.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logoutConfirmTitleDependent;

  /// No description provided for @logoutConfirmBodyDependent.
  ///
  /// In en, this message translates to:
  /// **'You will stop getting alarms and calls from your family on this phone.'**
  String get logoutConfirmBodyDependent;

  /// No description provided for @logoutConfirmWarningDependent.
  ///
  /// In en, this message translates to:
  /// **'You are signed out on all your phones.'**
  String get logoutConfirmWarningDependent;

  /// No description provided for @stayLoggedInButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Stay logged in'**
  String get stayLoggedInButtonLabel;

  /// No description provided for @logoutNoInternetNote.
  ///
  /// In en, this message translates to:
  /// **'No internet? You are still signed out on this phone.'**
  String get logoutNoInternetNote;

  /// No description provided for @signedOutNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'You were signed out'**
  String get signedOutNoticeTitle;

  /// No description provided for @signedOutNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'You logged out, or changed your password, on another phone. Please log in again.'**
  String get signedOutNoticeBody;

  /// No description provided for @changePasswordServerOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'Matching of the two new passwords is checked on the phone. The server gets only the current and the new password.'**
  String get changePasswordServerOnlyNote;

  /// No description provided for @auditLogButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get auditLogButtonLabel;

  /// No description provided for @auditLogScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Audit log'**
  String get auditLogScreenTitle;

  /// No description provided for @auditLogFilterAllTime.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get auditLogFilterAllTime;

  /// No description provided for @auditLogFilterLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get auditLogFilterLast7Days;

  /// No description provided for @auditLogFilterLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get auditLogFilterLast30Days;

  /// No description provided for @auditLogEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'No activity recorded yet.'**
  String get auditLogEmptyMessage;

  /// No description provided for @closeDependentButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Close this account'**
  String get closeDependentButtonLabel;

  /// No description provided for @closeMyAccountButtonLabel.
  ///
  /// In en, this message translates to:
  /// **'Close my account'**
  String get closeMyAccountButtonLabel;

  /// No description provided for @closeMyAccountScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Close my account'**
  String get closeMyAccountScreenTitle;

  /// No description provided for @closeMyAccountWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Your account will be closed and you\'ll be signed out on every phone. You can reopen it within 60 days by logging in again. After that, your details are permanently deleted.'**
  String get closeMyAccountWarningBody;

  /// No description provided for @closeMyAccountConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Close my account'**
  String get closeMyAccountConfirmButton;

  /// No description provided for @closeDependentsFirstError.
  ///
  /// In en, this message translates to:
  /// **'You\'re the Primary Guardian for a linked Dependent. Close that Dependent\'s account first, or ask another Guardian to take over as Primary.'**
  String get closeDependentsFirstError;

  /// No description provided for @wrongConfirmationPasswordError.
  ///
  /// In en, this message translates to:
  /// **'That password is wrong.'**
  String get wrongConfirmationPasswordError;

  /// No description provided for @closeDependentScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Close {name}\'s account'**
  String closeDependentScreenTitle(String name);

  /// No description provided for @closeDependentWarningBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will be signed out and won\'t be able to log in. Every Guardian will lose access, and doctor links, open alerts and schedules will stop. This can still be reopened later if you change your mind — the account is only deleted for good after 60 days.'**
  String closeDependentWarningBody(String name);

  /// No description provided for @yourPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get yourPasswordLabel;

  /// No description provided for @closeDependentConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Close account'**
  String get closeDependentConfirmButton;

  /// No description provided for @aboutScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutScreenTitle;

  /// No description provided for @aboutVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersionLabel;

  /// No description provided for @aboutAppTagline.
  ///
  /// In en, this message translates to:
  /// **'Remote care and monitoring for the people you look after.'**
  String get aboutAppTagline;

  /// No description provided for @aboutAppDescription.
  ///
  /// In en, this message translates to:
  /// **'Humsafar is a Final Year Project prototype built by a university team. It connects a Guardian with the person they look after for health vitals, reminders, location and emergency alerts.'**
  String get aboutAppDescription;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
