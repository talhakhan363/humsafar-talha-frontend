// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Humsafar';

  @override
  String get guardianAppTitle => 'Home';

  @override
  String get dependentAppTitle => 'Dependent App';

  @override
  String get devRoleSwitcherTitle => 'Humsafar — Dev Role Switcher';

  @override
  String get devRoleSwitcherBody =>
      'Temporary screen — will be replaced by real login (Task 1.11 / 2.5).';

  @override
  String get continueAsGuardian => 'Continue as Guardian';

  @override
  String get continueAsDependent => 'Continue as Dependent';

  @override
  String get welcomeScreenTitle => 'Welcome';

  @override
  String get welcomeTagline => 'Care for your loved ones, together';

  @override
  String get welcomeWhoIsUsingPrompt => 'Who is using this phone?';

  @override
  String get welcomeGuardianCardTitle => 'I am a Guardian';

  @override
  String get welcomeGuardianCardSubtitle => 'I look after someone';

  @override
  String get welcomeDependentCardTitle => 'I am a Dependent';

  @override
  String get welcomeDependentCardSubtitle => 'Someone looks after me';

  @override
  String get welcomeAlreadyHaveAccountPrompt => 'Already have an account?';

  @override
  String get guardianHomePlaceholder =>
      'Guardian home screen placeholder.\nReal dashboard content lands from Phase 2 onward.';

  @override
  String get switchModeTooltip => 'Switch mode (dev only)';

  @override
  String get switchToStandardView => 'Switch to standard view';

  @override
  String get switchToAccessibleView =>
      'Switch to large-text, high-contrast view';

  @override
  String get previewLoginLink => 'Preview: Login screen (Task 1.11)';

  @override
  String get previewRegisterLink => 'Preview: Register screen (Task 1.11)';

  @override
  String get registerScreenTitle => 'Create Account';

  @override
  String get loginScreenTitle => 'Login';

  @override
  String get guardianVerificationTitle => 'Guardian Verification';

  @override
  String get dependentKycTitle => 'Dependent Verification';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get emailLabel => 'Email';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get registeringAsLabel => 'Registering as';

  @override
  String get roleGuardianOption => 'Guardian';

  @override
  String get roleDependentOption => 'Dependent';

  @override
  String get registerButton => 'Register';

  @override
  String get loginButton => 'Login';

  @override
  String get alreadyHaveAccountPrompt => 'Already have an account? Login';

  @override
  String get dontHaveAccountPrompt => 'Don\'t have an account? Register';

  @override
  String get fieldRequiredError => 'This field is required';

  @override
  String get invalidEmailError => 'Enter a valid email address';

  @override
  String get passwordTooShortError => 'Password must be at least 8 characters';

  @override
  String get passwordTooWeakError =>
      'Password must include at least one letter and one number';

  @override
  String get passwordsDoNotMatchError => 'Passwords do not match';

  @override
  String get invalidPhoneError =>
      'Enter a valid Pakistani phone number (e.g. 03XXXXXXXXX)';

  @override
  String get invalidCnicError => 'Enter CNIC in the format XXXXX-XXXXXXX-X';

  @override
  String get cnicLabel => 'CNIC Number';

  @override
  String get cnicHint => 'XXXXX-XXXXXXX-X';

  @override
  String get sendOtpButton => 'Send OTP';

  @override
  String get otpSentDummyMessage => 'OTP sent (dummy — Task 1.11 UI only)';

  @override
  String get otpLabel => 'Enter OTP';

  @override
  String get verifyAndContinueButton => 'Verify & Continue';

  @override
  String get noLivenessRequiredNote =>
      'Guardian verification does not require a liveness photo.';

  @override
  String get captureLivenessButton => 'Capture Liveness Photo';

  @override
  String get livenessCapturedConfirmation => 'Liveness photo captured (mock)';

  @override
  String get submitForVerificationButton => 'Submit for Verification';

  @override
  String get genericValidationError => 'Please check the fields and try again.';

  @override
  String get cantReachServerError =>
      'Can\'t reach the server. Check your internet and try again.';

  @override
  String get retryButton => 'Retry';

  @override
  String get tryAgainButton => 'Try again';

  @override
  String get goToLoginButton => 'Go to login';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get saveButtonLabel => 'Save';

  @override
  String get exitAppConfirmTitle => 'Exit the app?';

  @override
  String get exitAppConfirmBody => 'Are you sure you want to exit Humsafar?';

  @override
  String get exitAppButtonLabel => 'Exit';

  @override
  String get yesLabel => 'Yes';

  @override
  String get notYetLabel => 'Not yet';

  @override
  String get primaryRoleLabel => 'Primary';

  @override
  String get secondaryRoleLabel => 'Secondary';

  @override
  String get primaryGuardianFullLabel => 'Primary Guardian';

  @override
  String get secondaryGuardianFullLabel => 'Secondary Guardian';

  @override
  String get verifiedLabel => 'Verified';

  @override
  String get notVerifiedLabel => 'Not verified';

  @override
  String get guardianVerifyEitherOptionNote =>
      'Either option below is enough to verify your account — you don\'t need to do both.';

  @override
  String get guardianVerifyOptionAHeader => 'Option A: verify by phone OTP';

  @override
  String get guardianVerifyOptionBHeader => 'Option B: verify by CNIC';

  @override
  String get resendOtpButton => 'Resend OTP';

  @override
  String get otpSentSnackbar => 'OTP sent to your registered phone number.';

  @override
  String get otpNotVerifiedYetSnackbar =>
      'Not verified yet — try the CNIC check below instead.';

  @override
  String get otpInvalidError =>
      'That code is wrong or expired. Try again or resend.';

  @override
  String get cnicCheckFailedSnackbar =>
      'CNIC check failed — try the phone OTP above instead.';

  @override
  String get openingCameraLabel => 'Opening camera...';

  @override
  String get lostRegistrationDetailsError =>
      'We lost track of your registration details (this happens if the app was closed). Please register again to continue.';

  @override
  String get kycInvalidCredentialsError =>
      'Something\'s wrong with your account details - please register again.';

  @override
  String get kycAlreadyVerifiedError =>
      'You\'re already verified. Try logging in once your guardian links you.';

  @override
  String get cnicAlreadyRegisteredError =>
      'This CNIC is already registered to another account.';

  @override
  String get kycValidationError =>
      'Please check the CNIC and photo and try again.';

  @override
  String get kycVerifiedWaitingDefaultMessage =>
      'Verified. Waiting for your Primary Guardian to link you.';

  @override
  String get shareIdWithGuardianLabel =>
      'Share this ID with your Guardian so they can link you:';

  @override
  String get kycVerifiedActiveDefaultMessage => 'You\'re verified and active.';

  @override
  String get kycPendingDefaultMessage => 'Still pending - please submit again.';

  @override
  String get kycFailedDefaultMessage =>
      'Verification failed - please try again.';

  @override
  String get cancelRegistrationButton => 'Cancel registration';

  @override
  String get abandonKycConfirmTitle => 'Cancel this registration?';

  @override
  String get abandonKycConfirmBody =>
      'You\'ll need to register again from the start. Nothing has been saved to an account yet.';

  @override
  String get abandonKycButtonLabel => 'Cancel registration';

  @override
  String get inviteCodeOptionalLabel => 'Invite code (optional)';

  @override
  String get inviteCodeHelperText =>
      'Only if a Primary Guardian invited you as a Secondary Guardian.';

  @override
  String get roleLockedToGuardianNote =>
      'Role locked to Guardian while an invite code is entered.';

  @override
  String get inviteInvalidError => 'That invite code isn\'t valid.';

  @override
  String get inviteExpiredError =>
      'That invite code has expired - ask for a new one.';

  @override
  String get inviteNotForYouRegisterError =>
      'This invite was sent to a different phone number - use the exact number it was sent to.';

  @override
  String get guardianCapReachedError =>
      'This Dependent already has the maximum of 3 Guardians.';

  @override
  String get emailAlreadyRegisteredError =>
      'This email is already registered. Try logging in instead.';

  @override
  String get phoneAlreadyRegisteredError =>
      'This phone number is already registered.';

  @override
  String get accountAlreadyRegisteredError =>
      'This account already exists. Try logging in instead.';

  @override
  String get invalidCredentialsError => 'Incorrect email or password.';

  @override
  String get accountNotActivatedError =>
      'Your account isn\'t active yet — complete KYC and wait for your guardian to link you.';

  @override
  String get haveInviteCodeButton => 'Have an invite code?';

  @override
  String get linkADependentLabel => 'Link a Dependent';

  @override
  String get noDependentsLinkedMessage =>
      'You\'re not linked to any Dependents yet. Use \"Link a Dependent\" below with their ID to get started.';

  @override
  String get kycStatusPrefixLabel => 'KYC';

  @override
  String get accountActiveLabel => 'Active';

  @override
  String get accountNotActiveLabel => 'Not active yet';

  @override
  String get kycStatusPending => 'Pending';

  @override
  String get kycStatusVerified => 'Verified';

  @override
  String get kycStatusFailed => 'Failed';

  @override
  String get linkDependentInstructions =>
      'Ask the Dependent for the ID shown on their My ID screen, then enter it below, or scan their QR code.';

  @override
  String get dependentIdLabel => 'Dependent\'s ID';

  @override
  String get linkButton => 'Link';

  @override
  String get scanQrCodeButtonLabel => 'Scan QR Code';

  @override
  String get scanDependentQrTitle => 'Scan Dependent\'s QR Code';

  @override
  String get scanDependentQrInstructions =>
      'Point the camera at the QR code on the Dependent\'s My ID screen.';

  @override
  String get cameraPermissionDeniedMessage =>
      'Camera permission is needed to scan a QR code.';

  @override
  String get linkedSuccessSnackbar =>
      'Linked! You can now see this Dependent on your home screen.';

  @override
  String get guardianNotVerifiedLinkError =>
      'You need to verify your own account before you can link a Dependent.';

  @override
  String get secondaryCannotLinkError =>
      'Only a Primary Guardian can link a Dependent - your account is Secondary.';

  @override
  String get dependentNotFoundError =>
      'No account found with that ID - double check it and try again.';

  @override
  String get alreadyLinkedError => 'You\'re already linked to this Dependent.';

  @override
  String get primaryAlreadyExistsError =>
      'This Dependent already has a Primary Guardian.';

  @override
  String get yourRoleLabel => 'Your role:';

  @override
  String get kycStatusColonLabel => 'KYC status:';

  @override
  String get accountActiveColonLabel => 'Account active:';

  @override
  String get linkedGuardiansHeader => 'Linked Guardians';

  @override
  String get inviteASecondaryButton => 'Invite a Secondary Guardian';

  @override
  String get managePermissionsButton => 'Manage Permissions';

  @override
  String get myAccessButton => 'My Access';

  @override
  String get invitePhoneInstructions =>
      'Enter the Secondary Guardian\'s phone number. They\'ll need the code this generates.';

  @override
  String get sendInviteButton => 'Send invite';

  @override
  String get guardianNotVerifiedGenericError =>
      'You need to verify your own account first.';

  @override
  String get notPrimaryGuardianError =>
      'You\'re not this Dependent\'s Primary Guardian.';

  @override
  String get inviteeNotEligibleError =>
      'That number can\'t be invited (it may already belong to an account, or be the Dependent\'s own number).';

  @override
  String get invitePhoneValidationError =>
      'Please check the phone number and try again.';

  @override
  String inviteCreatedMessage(int days) {
    return 'Invite created - valid for $days days. Share this code with them:';
  }

  @override
  String get copyCodeButton => 'Copy code';

  @override
  String get copiedSnackbar => 'Copied.';

  @override
  String get inviteShareFooterNote =>
      'They enter this during registration (if they\'re new) or on the \"Have an invite code?\" screen (if they already have a Secondary account).';

  @override
  String get noSecondariesYetMessage =>
      'No Secondary Guardians yet - invite one first.';

  @override
  String get secondaryNotFoundError =>
      'That Guardian is no longer linked to this Dependent.';

  @override
  String get moduleLiveLocation => 'Live Location';

  @override
  String get moduleHealthRecords => 'Health Records';

  @override
  String get moduleCommunication => 'Communication';

  @override
  String get moduleEmergencyAlerts => 'Emergency Alerts';

  @override
  String get moduleCameraViewing => 'Camera Viewing';

  @override
  String get moduleMedicationManagement => 'Medication Management';

  @override
  String get roleColonLabel => 'Role:';

  @override
  String get notLinkedToDependentError =>
      'You\'re not linked to this Dependent.';

  @override
  String get acceptAnInviteTitle => 'Accept an invite';

  @override
  String get pasteInviteCodeInstructions =>
      'Paste the invite code a Primary Guardian shared with you.';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get acceptButton => 'Accept';

  @override
  String get inviteAcceptedSnackbar =>
      'Accepted! This Dependent now shows on your home screen.';

  @override
  String get primaryCannotAcceptInviteError =>
      'A Primary Guardian account can\'t accept a Secondary invite.';

  @override
  String get inviteNotForYouAcceptError =>
      'This code was sent to a different phone number than the one on your account.';

  @override
  String get liveMapButton => 'Live Map';

  @override
  String get noLocationYetMessage => 'No location received yet.';

  @override
  String get justNowLabel => 'Just now';

  @override
  String lastSeenMinutesMessage(int minutes) {
    return 'Last seen $minutes min ago';
  }

  @override
  String get locationStaleWarning => 'This location may be out of date.';

  @override
  String get zoneStatusInside => 'Inside a safe zone';

  @override
  String get zoneStatusOutside => 'Outside all safe zones';

  @override
  String get zoneStatusNoZones => 'No safe zones set up yet';

  @override
  String get zoneStatusUnknown => 'Location status unknown';

  @override
  String get moduleAccessDeniedLiveMapError =>
      'You don\'t have permission to view this Dependent\'s location.';

  @override
  String get locationSharingActiveLabel => 'Location sharing: Active';

  @override
  String get locationPermissionNeededMessage =>
      'Location permission is needed so your Guardian can see where you are.';

  @override
  String get grantLocationPermissionButton => 'Grant Permission';

  @override
  String get locationPermissionDeniedForeverMessage =>
      'Location permission was permanently denied. Enable it from your phone\'s Settings.';

  @override
  String get locationServiceDisabledMessage =>
      'Turn on Location Services in your phone\'s Settings to share your location.';

  @override
  String get openSettingsButton => 'Open Settings';

  @override
  String get notNowButton => 'Not now';

  @override
  String get fullScreenAlarmPermissionTitle => 'Allow full-screen alerts';

  @override
  String get fullScreenAlarmPermissionBody =>
      'Remote alarms and calls need full-screen alerts to ring and wake your phone\'s screen even when it\'s locked. Please allow this in your phone\'s Settings.';

  @override
  String get dependentHomeTitle => 'Home';

  @override
  String dependentHomeGreeting(String name) {
    return 'Assalam o Alaikum, $name';
  }

  @override
  String get panicButtonLabel => 'PANIC';

  @override
  String get panicButtonSubtitle => 'Press for help';

  @override
  String get iAmOkButtonLabel => 'I am OK';

  @override
  String get myMedicineButtonLabel => 'My medicine';

  @override
  String nextWellnessCheckMessage(String time) {
    return 'Next check: $time';
  }

  @override
  String get noWellnessCheckScheduledMessage => 'No wellness check scheduled';

  @override
  String get wellnessCheckDueNowLabel => 'Check due now — tap to answer';

  @override
  String nextMedicationMessage(String drug, String time) {
    return 'Next: $drug at $time';
  }

  @override
  String medicineDueNowSubtitle(String drug, String dosage, String time) {
    return '$drug $dosage · due $time';
  }

  @override
  String get noMedicationScheduledMessage => 'No medicine scheduled';

  @override
  String get panicScreenTitle => 'Panic';

  @override
  String get panicNeedHelpTitle => 'Need help?';

  @override
  String get panicHoldInstructions => 'Press and hold the button for 2 seconds';

  @override
  String get panicHoldButtonLabel => 'HOLD';

  @override
  String get panicHoldButtonSubtitle => 'to send help';

  @override
  String get panicHoldButtonSemanticsLabel =>
      'Press and hold for 2 seconds to send help to your Guardians';

  @override
  String get panicSendingLabel => 'Sending alert...';

  @override
  String get panicAllGuardiansToldNote =>
      'All your Guardians will be told at once.';

  @override
  String get panicHoldStopsAccidentNote => 'Holding stops accidental alerts.';

  @override
  String get panicHelpIsComingTitle => 'Help is coming';

  @override
  String panicToldCountMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'We told $count Guardians',
      one: 'We told $count Guardian',
    );
    return '$_temp0';
  }

  @override
  String panicTriggeredAtMessage(String time) {
    return 'at $time';
  }

  @override
  String panicAcknowledgedAtMessage(String time) {
    return 'Seen by a Guardian at $time';
  }

  @override
  String get panicWaitingForAckMessage => 'Waiting for a Guardian to see this';

  @override
  String get panicEscalatedMessage =>
      'This has reached your emergency contact.';

  @override
  String get panicAutoEscalateNote =>
      'If nobody answers within 5 minutes, your emergency contact is reached.';

  @override
  String get iAmSafeNowButton => 'I am safe now';

  @override
  String get panicResolvedSnackbar => 'Marked safe. Glad you\'re OK.';

  @override
  String get panicTriggerFailedSnackbar =>
      'Couldn\'t send the alert. Check your connection and try again.';

  @override
  String get panicResolveFailedSnackbar =>
      'Couldn\'t mark you safe. Try again.';

  @override
  String get wellnessCheckScreenTitle => 'Wellness check';

  @override
  String get areYouOkTitle => 'Are you OK?';

  @override
  String get familyCheckingOnYouMessage => 'Your family is checking on you';

  @override
  String answerWithinMessage(String time) {
    return 'Answer within $time';
  }

  @override
  String get yesIAmOkButton => 'Yes, I am OK';

  @override
  String get iNeedHelpButton => 'I need help';

  @override
  String get iNeedHelpOpensPanicNote => '\'I need help\' opens Panic.';

  @override
  String get noAnswerGuardianToldNote => 'No answer → your Guardian is told.';

  @override
  String get noWellnessCheckPendingMessage =>
      'There\'s no wellness check waiting for a response right now.';

  @override
  String get wellnessCheckTimeUpNote =>
      'Time\'s up — your Guardian may be notified. You can still answer below.';

  @override
  String get wellnessCheckRespondedSnackbar => 'Thanks — marked as OK.';

  @override
  String get wellnessCheckRespondFailedSnackbar =>
      'Couldn\'t send your answer. Try again.';

  @override
  String get medicationScreenTitle => 'My medicine';

  @override
  String get medicineStep1OfTwoLabel => 'I took my medicine · Step 1 of 2';

  @override
  String get noMedicineDueMessage => 'There\'s no medicine due right now.';

  @override
  String get medicineTimePromptTitle => 'It\'s time for your medicine';

  @override
  String medicineTimePromptMessage(String drug, String dosage) {
    return '$drug ($dosage) — did you take it?';
  }

  @override
  String get medicineTookItButtonLabel => 'I took it';

  @override
  String get medicineConfirmTitle => 'Confirm you took it';

  @override
  String medicineConfirmMessage(String drug, String dosage) {
    return 'Please confirm: $drug ($dosage)';
  }

  @override
  String medicineConfirmExpiresNote(String time) {
    return 'This confirmation expires in $time';
  }

  @override
  String get medicineConfirmButtonLabel => 'Yes, I took it';

  @override
  String get medicineConfirmExpiredMessage =>
      'This confirmation window expired.';

  @override
  String get medicineTryAgainButtonLabel => 'Try again';

  @override
  String get medicineTakenTitle => 'Marked as taken';

  @override
  String medicineTakenMessage(String drug) {
    return '$drug is marked as taken.';
  }

  @override
  String get medicineDoneButtonLabel => 'Done';

  @override
  String get medicineConfirmRequestFailedSnackbar =>
      'Couldn\'t start the confirmation. Try again.';

  @override
  String get medicineConfirmFailedSnackbar => 'Couldn\'t confirm. Try again.';

  @override
  String get medicationScheduleButton => 'Medication schedule';

  @override
  String get wellnessScheduleButton => 'Wellness check schedule';

  @override
  String get medicationScheduleScreenTitle => 'Medication schedule';

  @override
  String get wellnessScheduleScreenTitle => 'Wellness check schedule';

  @override
  String get careSchedulesButton => 'Care schedules';

  @override
  String get careSchedulesScreenTitle => 'Care schedules';

  @override
  String get medicinesTabLabel => 'Medicines';

  @override
  String get wellnessChecksTabLabel => 'Wellness checks';

  @override
  String get noMedicationSchedulesMessage => 'No medicines scheduled yet.';

  @override
  String get noWellnessSchedulesMessage =>
      'No wellness check times scheduled yet.';

  @override
  String get useDefaultScheduleButton => 'Use default schedule (8am, 2pm, 8pm)';

  @override
  String get medicationManagementDeniedNote =>
      'You don\'t have permission to manage medicines. Ask the Primary Guardian.';

  @override
  String get wellnessManagementDeniedNote =>
      'You don\'t have permission to manage wellness checks. Ask the Primary Guardian.';

  @override
  String get drugNameFieldLabel => 'Medicine name';

  @override
  String get dosageFieldLabel => 'Dosage';

  @override
  String get timeFieldLabel => 'Time';

  @override
  String get frequencyFieldLabel => 'Frequency';

  @override
  String get dailyLabel => 'Daily';

  @override
  String get weeklyLabel => 'Weekly';

  @override
  String get gracePeriodFieldLabel => 'Grace period (minutes)';

  @override
  String gracePeriodMinutesMessage(int minutes) {
    return 'Grace period: $minutes min';
  }

  @override
  String get addMedicationScheduleTitle => 'Add medicine';

  @override
  String get editMedicationScheduleTitle => 'Edit medicine';

  @override
  String get addWellnessCheckTitle => 'Add check time';

  @override
  String get editWellnessCheckTitle => 'Edit check time';

  @override
  String get scheduleSavedSnackbar => 'Saved.';

  @override
  String get scheduleSaveFailedSnackbar => 'Couldn\'t save. Try again.';

  @override
  String get scheduleUpdateFailedSnackbar => 'Couldn\'t update. Try again.';

  @override
  String get weeklyDaysRequiredError =>
      'Pick at least one day for a weekly schedule.';

  @override
  String get wellnessLimitReachedError =>
      'You can have at most 3 wellness check times.';

  @override
  String get wellnessTimeExistsError =>
      'There\'s already a check at that time.';

  @override
  String get dayMonLabel => 'Mon';

  @override
  String get dayTueLabel => 'Tue';

  @override
  String get dayWedLabel => 'Wed';

  @override
  String get dayThuLabel => 'Thu';

  @override
  String get dayFriLabel => 'Fri';

  @override
  String get daySatLabel => 'Sat';

  @override
  String get daySunLabel => 'Sun';

  @override
  String get goBackButtonLabel => 'Go back';

  @override
  String get alertTypePanic => 'Panic alert';

  @override
  String get alertTypeMissedDose => 'Missed dose';

  @override
  String get alertTypeWellnessCheck => 'Wellness check missed';

  @override
  String get alertTypeGeofenceBreach => 'Left the safe zone';

  @override
  String get alertTypeLowBattery => 'Low battery';

  @override
  String get alertTypeDeviceOffline => 'Phone offline';

  @override
  String get alertTypeExternalContact => 'Emergency contact alert';

  @override
  String get alertTypeAlarmStopped => 'Alarm stopped';

  @override
  String get alertTypeAlarmEnded => 'Alarm ended';

  @override
  String get alertTypeRemoteAlarm => 'Remote alarm rang';

  @override
  String get alertTypeAppointmentUpdate => 'Appointment update';

  @override
  String get alertTypeAppointmentReminder => 'Appointment reminder';

  @override
  String get alertTypeBookingUpdate => 'Booking update';

  @override
  String get alertTypeCameraView => 'Someone is watching the camera';

  @override
  String get alertTypeMissedCall => 'Missed call';

  @override
  String get externalContactSentTitle => 'Emergency contact messaged';

  @override
  String get externalContactNoContactTitle => 'No emergency contact set';

  @override
  String get externalContactFailedTitle =>
      'Emergency contact could not be reached';

  @override
  String get alertTypeGeneric => 'Alert';

  @override
  String get tierLevel1PrimaryLabel => 'Level 1 · Primary';

  @override
  String get tierLevel2SecondaryLabel => 'Level 2 · Secondary';

  @override
  String get tierLevel3SmsLabel => 'Level 3 · SMS sent';

  @override
  String get alertsScreenTitle => 'Alerts';

  @override
  String get dependentNoticesScreenTitle => 'Notices';

  @override
  String alertsOpenTabLabel(int count) {
    return 'Open ($count)';
  }

  @override
  String get alertsSeenTabLabel => 'Seen';

  @override
  String alertsNoticesTabLabel(int count) {
    return 'Notices ($count)';
  }

  @override
  String get alertsEmptyOpenMessage => 'No open alerts.';

  @override
  String get alertsEmptySeenMessage => 'No seen alerts yet.';

  @override
  String get alertsEmptyNoticesMessage => 'No notices yet.';

  @override
  String get clearAllNoticesButton => 'Clear all';

  @override
  String get clearAllNoticesConfirmTitle => 'Clear all notices on this phone?';

  @override
  String get clearAllNoticesConfirmBody => 'They stay on the server.';

  @override
  String get clearButtonLabel => 'Clear';

  @override
  String get iveSeenItButton => 'I\'ve seen it';

  @override
  String get seenStopsChainTitle => 'Seen stops the chain';

  @override
  String get seenStopsChainBody => 'Primary → Secondary (5 min) → SMS (5 min)';

  @override
  String get acknowledgeFailedSnackbar => 'Couldn\'t mark as seen. Try again.';

  @override
  String get needsAttentionHeader => 'Needs attention';

  @override
  String get seeAllLabel => 'See all';

  @override
  String get panicBannerTitle => 'PANIC ALERT';

  @override
  String panicBannerBody(String name, String time) {
    return '$name pressed panic · $time';
  }

  @override
  String get openButtonLabel => 'Open';

  @override
  String get missedDoseScreenTitle => 'Missed dose';

  @override
  String missedDoseBannerTitle(String name, String drug) {
    return '$name has not taken $drug';
  }

  @override
  String get whatHappensNextHeader => 'What happens next';

  @override
  String get missedDoseStepYouToldLabel => 'You are told (Primary)';

  @override
  String get missedDoseStepSecondaryLabel => 'Secondaries told if unseen';

  @override
  String get missedDoseStepSmsLabel => 'SMS to emergency contact if unseen';

  @override
  String get giveMoreTimeButton => 'Give more time (+30 min)';

  @override
  String get tellOtherGuardiansButton => 'Tell other Guardians now';

  @override
  String callButtonLabel(String name) {
    return 'Call $name';
  }

  @override
  String get tappingCountsAsSeenNote => 'Tapping any option counts as seen.';

  @override
  String get extendSuccessSnackbar => 'Given 30 more minutes.';

  @override
  String extendSuccessWithDeadlineSnackbar(String name, String time) {
    return '$name has until $time.';
  }

  @override
  String escalateSuccessSnackbar(int count) {
    return '$count Secondary Guardian(s) notified.';
  }

  @override
  String get escalateNoSecondarySnackbar =>
      'No Secondary Guardian can see alerts yet.';

  @override
  String get doseAlreadyResolvedMessage =>
      'This alert has already been resolved.';

  @override
  String get alreadyEscalatedMessage => 'Already told the other Guardians.';

  @override
  String get callFailedSnackbar => 'Couldn\'t start the call.';

  @override
  String get emergencySettingsScreenTitle => 'Emergency settings';

  @override
  String get emergencySettingsButton => 'Emergency settings';

  @override
  String get remoteAlarmSectionTitle => 'Remote alarm';

  @override
  String get primaryOnlyBadge => 'Primary only';

  @override
  String remoteAlarmDescription(String name) {
    return 'Rings $name\'s phone loudly, even on silent. Use it to find them nearby.';
  }

  @override
  String get ringAlarmButton => 'Ring alarm';

  @override
  String alarmDurationLabel(int seconds) {
    return 'Duration: $seconds s';
  }

  @override
  String get stopAlarmButton => 'Stop alarm';

  @override
  String get alarmAlreadyActiveMessage => 'Alarm is already sounding.';

  @override
  String get alarmStartFailedSnackbar =>
      'Couldn\'t start the alarm. Try again.';

  @override
  String get alarmStopFailedSnackbar => 'Couldn\'t stop the alarm. Try again.';

  @override
  String get notPrimaryGuardianNote =>
      'Only the Primary Guardian can use the remote alarm and set the emergency contact.';

  @override
  String get emergencyContactSectionTitle => 'Emergency contact';

  @override
  String get emergencyContactDescription =>
      'Gets one SMS if no Guardian answers an alert in 10 minutes.';

  @override
  String get contactNameFieldLabel => 'Name';

  @override
  String get contactPhoneFieldLabel => 'Phone';

  @override
  String get saveContactButton => 'Save contact';

  @override
  String get contactSavedSnackbar => 'Contact saved.';

  @override
  String get contactSaveFailedSnackbar =>
      'Couldn\'t save the contact. Try again.';

  @override
  String get noEmergencyContactMessage => 'No emergency contact set yet.';

  @override
  String get removeContactButton => 'Remove contact';

  @override
  String get contactRemovedSnackbar => 'Contact removed.';

  @override
  String get contactRemoveFailedSnackbar =>
      'Couldn\'t remove the contact. Try again.';

  @override
  String get emergencyContactDeniedNote =>
      'You can view this but only the Primary Guardian can change it.';

  @override
  String get alarmScreenTitle => 'Alarm';

  @override
  String get alarmLookingForYouTitle => 'Your Guardian is looking for you';

  @override
  String alarmScreenSubtitle(String name, String remaining) {
    return 'Alarm from $name · $remaining left';
  }

  @override
  String get defaultGuardianLabel => 'your Guardian';

  @override
  String get stopAlarmButtonLabel => 'Stop alarm';

  @override
  String callAlarmGuardianButton(String name) {
    return 'Call $name';
  }

  @override
  String get stopAlarmFailedSnackbar => 'Couldn\'t stop the alarm. Try again.';

  @override
  String get noActiveAlarmMessage => 'No alarm is sounding right now.';

  @override
  String get messagesScreenTitle => 'Messages';

  @override
  String get noConversationsYetMessage => 'No conversations yet.';

  @override
  String get noMessagesYetPreview => 'No messages yet';

  @override
  String get urgentVoiceMessageLabel => 'Urgent voice message';

  @override
  String get loadEarlierMessagesButton => 'Load earlier messages';

  @override
  String get startConversationMessage => 'No messages yet. Say hello!';

  @override
  String get messageInputHint => 'Type a message';

  @override
  String get messageSendTooltip => 'Send';

  @override
  String get sendingLabel => 'Sending…';

  @override
  String get notSentTapToRetryLabel => 'Not sent · Tap to retry';

  @override
  String get readLabel => 'Read';

  @override
  String get communicationAccessDeniedMessage =>
      'Only Guardians with Communication access can message right now.';

  @override
  String get messagesButtonLabel => 'Messages';

  @override
  String get messageButtonLabel => 'Message';

  @override
  String unreadMessagesSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: '$count new message',
    );
    return '$_temp0';
  }

  @override
  String get quickReplyIAmFine => 'I am fine';

  @override
  String get quickReplyCallMe => 'Call me';

  @override
  String get quickReplyYes => 'Yes';

  @override
  String get quickReplyNo => 'No';

  @override
  String get recordUrgentVoiceSheetTitle => 'Record an urgent voice message';

  @override
  String urgentVoiceWarningMessage(String peerName) {
    return 'This will ring as a critical alert on $peerName\'s phone, even on silent.';
  }

  @override
  String get tapToStartRecordingLabel => 'Tap to start recording';

  @override
  String recordingInProgressLabel(String time) {
    return 'Recording… $time';
  }

  @override
  String get maxLengthReachedMessage => 'Maximum length reached (2:00).';

  @override
  String get stopRecordingButtonLabel => 'Stop';

  @override
  String get discardRecordingButtonLabel => 'Discard';

  @override
  String get playPreviewButtonLabel => 'Play';

  @override
  String get sendUrgentVoiceButtonLabel => 'Send';

  @override
  String get micPermissionDeniedMessage =>
      'Microphone permission is needed to record a voice message.';

  @override
  String get voiceSendFailedGenericMessage =>
      'Couldn\'t send the voice message. Try again.';

  @override
  String get audioDownloadFailedMessage =>
      'Couldn\'t load the voice message. Try again.';

  @override
  String get playVoiceMessageTooltip => 'Play voice message';

  @override
  String get pauseVoiceMessageTooltip => 'Pause voice message';

  @override
  String get activityBookingCancelled => 'Booking cancelled';

  @override
  String get activityBookingCompleted => 'Booking completed';

  @override
  String get activityBookingConfirmed => 'Booking confirmed';

  @override
  String get activityBookingRequested => 'Visit requested';

  @override
  String get activityLogMenuItem => 'Activity log';

  @override
  String get activityLogScreenTitle => 'Activity Log';

  @override
  String get activityOrgContact => 'Called organization';

  @override
  String get activityFilterCallsLabel => 'Calls';

  @override
  String get activityFilterRequestsLabel => 'Requests';

  @override
  String addedByLabel(String name) {
    return 'Added by $name';
  }

  @override
  String get addAppointmentTitle => 'Add Appointment';

  @override
  String get addRecordTitle => 'Add Record';

  @override
  String get addVitalReadingTitle => 'Add Reading';

  @override
  String get allCategoriesLabel => 'All';

  @override
  String get appointmentCancelledError =>
      'This appointment has already been cancelled.';

  @override
  String get appointmentCancelledLabel => 'Cancelled';

  @override
  String get appointmentExistsError =>
      'You already have an appointment at this time.';

  @override
  String get appointmentInPastError =>
      'Appointments can\'t be scheduled in the past.';

  @override
  String get appointmentNotesFieldLabel => 'Notes';

  @override
  String get appointmentSavedSnackbar => 'Appointment saved';

  @override
  String get appointmentsButton => 'Appointments';

  @override
  String get appointmentsHistoryTabLabel => 'History';

  @override
  String get appointmentsLimitError =>
      'You\'ve reached the limit of upcoming appointments.';

  @override
  String get appointmentsScreenTitle => 'Appointments';

  @override
  String get appointmentsUpcomingTabLabel => 'Upcoming';

  @override
  String get askForPriceLabel => 'Ask for price';

  @override
  String get attachFileButtonLabel => 'Attach File';

  @override
  String get attachFileHelperText => 'PDF, JPG or PNG, up to 10 MB.';

  @override
  String get removeAttachedFileTooltip => 'Remove attached file';

  @override
  String get discardChangesDialogTitle => 'Discard changes?';

  @override
  String get discardChangesDialogBody =>
      'You have unsaved changes on this record. If you leave now, they\'ll be lost.';

  @override
  String get discardChangesButtonLabel => 'Discard';

  @override
  String get takePhotoButtonLabel => 'Take Photo';

  @override
  String get bandAddressFieldLabel => 'Bluetooth Address';

  @override
  String get bandAlreadyPairedMessage =>
      'This Dependent already has a band paired.';

  @override
  String get bandNameFieldLabel => 'Band Name (optional)';

  @override
  String get bandNoDataBanner =>
      'No readings have come in recently. Check that the band is powered on and nearby.';

  @override
  String get bandStatusLabel => 'Status';

  @override
  String get bandStatusNoData => 'No recent data';

  @override
  String get bandStatusNotPaired => 'Not paired';

  @override
  String get bandStatusReceiving => 'Receiving data';

  @override
  String get bandStatusWaitingForFirstData => 'Waiting for first data';

  @override
  String get bloodSugarFieldLabel => 'Blood Sugar';

  @override
  String get bookingAlreadyOpenError =>
      'You already have an open request with this provider.';

  @override
  String get bookingStatusCancelled => 'Cancelled';

  @override
  String get bookingStatusCompleted => 'Completed';

  @override
  String get bookingStatusConfirmed => 'Confirmed';

  @override
  String get bookingStatusConflictMessage =>
      'This booking\'s status has already changed.';

  @override
  String get bookingStatusPending => 'Pending';

  @override
  String get callToArrangeButtonLabel => 'Call to Arrange';

  @override
  String get cancelAppointmentMenuItem => 'Cancel appointment';

  @override
  String get cancelBookingButtonLabel => 'Cancel';

  @override
  String get cancelLinkButtonLabel => 'Cancel Link';

  @override
  String get categoryNotAllowedMessage =>
      'This category isn\'t allowed for records.';

  @override
  String get completeBookingButtonLabel => 'Mark Completed';

  @override
  String get confirmBookingButtonLabel => 'Confirm';

  @override
  String get connectBandButtonLabel => 'Connect Band';

  @override
  String get connectBandInstructions =>
      'Turn on your band\'s Bluetooth and enter its address below to pair it.';

  @override
  String get connectBandScreenTitle => 'Connect Band';

  @override
  String get createDoctorLinkBody =>
      'Create a link anyone can open without logging in. It expires automatically.';

  @override
  String get createDoctorLinkTitle => 'Create Doctor Link';

  @override
  String get createLinkButtonLabel => 'Create Link';

  @override
  String get dateFieldLabel => 'Date';

  @override
  String get deleteAppointmentConfirmTitle => 'Delete this appointment?';

  @override
  String get deleteButtonLabel => 'Delete';

  @override
  String get editButtonLabel => 'Edit';

  @override
  String get deleteRecordConfirmBody =>
      'This record will be permanently removed.';

  @override
  String get deleteRecordConfirmTitle => 'Delete this record?';

  @override
  String get deleteMedicationScheduleConfirmTitle => 'Delete this medicine?';

  @override
  String deleteMedicationScheduleConfirmBody(String drugName) {
    return '$drugName will be permanently removed, not just switched off.';
  }

  @override
  String get medicationScheduleDeletedSnackbar => 'Medicine deleted.';

  @override
  String get medicationScheduleDeleteFailedSnackbar =>
      'Couldn\'t delete the medicine. Try again.';

  @override
  String get demoDataDisabledMessage =>
      'Demo data isn\'t available for this band.';

  @override
  String get diastolicFieldLabel => 'Diastolic';

  @override
  String get directoryButton => 'Directory & Services';

  @override
  String get directoryOrganizationsTabLabel => 'Organizations';

  @override
  String get emergencyNumbersSectionHeader => 'Emergency numbers';

  @override
  String get directoryProvidersTabLabel => 'Home Care';

  @override
  String get directoryScreenTitle => 'Directory';

  @override
  String get directoryTypeHospitalLabel => 'Hospital';

  @override
  String get directoryTypePharmacyLabel => 'Pharmacy';

  @override
  String get directoryTypeAmbulanceLabel => 'Ambulance';

  @override
  String get directoryCallDisclaimerNote =>
      'Calls go from your phone and are logged.';

  @override
  String get doctorLinkShareIntro =>
      'Here is a secure link to view the medical records:';

  @override
  String get doctorLinksMenuItem => 'Doctor links';

  @override
  String get doctorLinksScreenTitle => 'Doctor Links';

  @override
  String get doneButtonLabel => 'Done';

  @override
  String get downloadFileTooltip => 'Download';

  @override
  String get editAppointmentTitle => 'Edit Appointment';

  @override
  String get editRecordTitle => 'Edit Record';

  @override
  String get exportButtonLabel => 'Export';

  @override
  String get exportFailedMessage =>
      'Couldn\'t prepare the export. Please try again.';

  @override
  String get exportRecordsMenuItem => 'Export records';

  @override
  String get exportScopeCompleteLabel => 'Everything';

  @override
  String get exportScopeMonthLabel => 'This month';

  @override
  String get exportScopeYearLabel => 'This year';

  @override
  String get exportSheetTitle => 'Export';

  @override
  String get fileCannotBeReplacedNote =>
      'The file can\'t be replaced. Delete this record and add a new one instead.';

  @override
  String get fileTooLargeMessage =>
      'This file is too large. The limit is 10 MB.';

  @override
  String get fromBandNote => 'From band';

  @override
  String get generateDemoDataButtonLabel => 'Generate Demo Data';

  @override
  String get healthRecordsAccessDeniedMessage =>
      'You don\'t have access to health records for this Dependent.';

  @override
  String get healthRecordsNotGrantedNote =>
      'Health records access isn\'t granted yet.';

  @override
  String get includeVitalsFieldLabel => 'Include Vitals';

  @override
  String get latestHeartRateLabel => 'Latest Heart Rate';

  @override
  String get linkExpiresInFieldLabel => 'Link Expires In';

  @override
  String get loadMoreButtonLabel => 'Load more';

  @override
  String get medicalRecordsButton => 'Medical Records';

  @override
  String get medicalVaultScreenTitle => 'Medical Vault';

  @override
  String get metricBloodPressure => 'Blood Pressure';

  @override
  String get metricBloodSugar => 'Blood Sugar';

  @override
  String get metricHeartRate => 'Heart Rate';

  @override
  String get metricSpo2 => 'SpO2';

  @override
  String get metricTemperature => 'Temperature';

  @override
  String get moreSectionHeader => 'More';

  @override
  String get myBandScreenTitle => 'My Band';

  @override
  String get nearMeButtonLabel => 'Near Me';

  @override
  String get nearYouLabel => 'Near you';

  @override
  String get nearestFirstSectionHeader => 'Nearest first';

  @override
  String get openTwentyFourHoursOnlyLabel => 'Open 24 h only';

  @override
  String get noActivityMessage => 'No activity yet.';

  @override
  String get noDirectoryResultsMessage => 'No results found.';

  @override
  String get noDoctorLinksMessage => 'No doctor links yet.';

  @override
  String get noPastAppointmentsMessage => 'No past appointments.';

  @override
  String get noPreferenceLabel => 'No preference';

  @override
  String get noRecordsMessage => 'No records yet.';

  @override
  String get noSecondariesMessage => 'No Secondary Guardians yet.';

  @override
  String get noUpcomingAppointmentsMessage => 'No upcoming appointments.';

  @override
  String get noVitalsReadingsMessage => 'No readings yet.';

  @override
  String get notPrimaryGuardianMessage =>
      'Only the Primary Guardian can do this.';

  @override
  String get noteTooLongError =>
      'The note is too long. Keep it under 300 characters.';

  @override
  String get nothingSentToProviderNote =>
      'Nothing is sent to the provider — this is just a note for your own records.';

  @override
  String openedCountLabel(int count) {
    return 'Opened $count time(s)';
  }

  @override
  String get pairButtonLabel => 'Pair';

  @override
  String get pickTimeButtonLabel => 'Pick Time';

  @override
  String get preferredTimeFieldLabel => 'Preferred Time';

  @override
  String get preparingExportMessage => 'Preparing your export…';

  @override
  String get providerNameFieldLabel => 'Provider Name';

  @override
  String get recordAccessMenuItem => 'Record access';

  @override
  String get recordAccessScreenTitle => 'Record Access';

  @override
  String get recordCategoryAll => 'All';

  @override
  String get recordCategoryFieldLabel => 'Category';

  @override
  String get recordCategoryHelperText => 'Choose what kind of record this is.';

  @override
  String get recordCategoryLabReport => 'Lab Report';

  @override
  String get recordCategoryOther => 'Other';

  @override
  String get recordCategoryPrescription => 'Prescription';

  @override
  String get recordCategoryXray => 'X-ray';

  @override
  String get recordDateFieldLabel => 'Record Date';

  @override
  String get recordModifyDeniedMessage =>
      'You don\'t have permission to modify this record.';

  @override
  String get recordNeedsContentError =>
      'Add a file or some notes before saving.';

  @override
  String get recordNotFoundMessage => 'This record could not be found.';

  @override
  String get recordNotesFieldLabel => 'Notes';

  @override
  String get recordNotesHelperText =>
      'Required if you\'re not attaching a file.';

  @override
  String get recordTitleFieldLabel => 'Title';

  @override
  String get recordTitleHelperText =>
      'A short name you\'ll recognize later, e.g. \"Dr. Ahmed - blood test\".';

  @override
  String get recordValidationErrorMessage =>
      'Please check the details and try again.';

  @override
  String get recordsLimitMessage =>
      'You\'ve reached the limit of medical records.';

  @override
  String get requestVisitButtonLabel => 'Request Visit';

  @override
  String get requestVisitScreenTitle => 'Request a Visit';

  @override
  String get requestedByLabel => 'Requested by';

  @override
  String get sampleEntryLabel => 'Sample';

  @override
  String get saveRequestButtonLabel => 'Save Request';

  @override
  String get searchDirectoryHint => 'Search by name or specialization';

  @override
  String get shareLimitError =>
      'You\'ve reached the limit of active doctor links.';

  @override
  String get shareStatusActive => 'Active';

  @override
  String get shareStatusExpired => 'Expired';

  @override
  String get shareStatusRevoked => 'Cancelled';

  @override
  String get spo2FieldLabel => 'SpO2 (%)';

  @override
  String get sugarContextAfterMeal => 'After meal';

  @override
  String get sugarContextFasting => 'Fasting';

  @override
  String get sugarContextFieldLabel => 'Context (optional)';

  @override
  String get sugarContextNone => 'None';

  @override
  String get sugarContextRandom => 'Random';

  @override
  String get systolicFieldLabel => 'Systolic';

  @override
  String get temperatureFieldLabel => 'Temperature';

  @override
  String get tooManyOpenBookingsError =>
      'You have too many open requests already. Cancel one first.';

  @override
  String get unitFieldLabel => 'Unit';

  @override
  String get unpairBandConfirmBody =>
      'This band will be unpaired from this Dependent.';

  @override
  String get unpairBandConfirmTitle => 'Unpair this band?';

  @override
  String get unpairButtonLabel => 'Unpair';

  @override
  String get unsupportedFileMessage =>
      'This file type isn\'t supported. Use PDF, JPG, or PNG.';

  @override
  String get visitNoteFieldLabel => 'Note (optional)';

  @override
  String get visitRequestSavedMessage => 'Your visit request has been saved.';

  @override
  String get vitalNoteFieldLabel => 'Note (optional)';

  @override
  String get vitalOutOfRangeMessage =>
      'This value looks out of range. Please check it.';

  @override
  String get vitalsButton => 'Vitals';

  @override
  String get vitalsHistoryHeader => 'History';

  @override
  String get vitalsLimitMessage =>
      'You\'ve reached the limit of vitals readings.';

  @override
  String get vitalsScreenTitle => 'Vitals';

  @override
  String get vitalsRangeTodayLabel => 'Today';

  @override
  String get vitalsRangeSevenDaysLabel => '7 days';

  @override
  String get vitalsRangeThirtyDaysLabel => '30 days';

  @override
  String get vitalsNumbersDisclaimerNote =>
      'Numbers only. Ask the doctor what they mean.';

  @override
  String get addReadingButtonLabel => '+ Add reading';

  @override
  String get exportVitalsPdfLinkLabel => 'Export vitals PDF';

  @override
  String get wearableBandButton => 'Wearable Band';

  @override
  String get shareIdScreenTitle => 'My ID';

  @override
  String get shareIdScreenExplanation =>
      'Show this to your Guardian, or copy or share it so they can link you.';

  @override
  String get copyIdButtonLabel => 'Copy ID';

  @override
  String get idCopiedConfirmation => 'ID copied';

  @override
  String get shareIdButtonLabel => 'Share';

  @override
  String get shareIdShareIntro => 'Here is my Humsafar ID:';

  @override
  String get viewShareMyIdButton => 'View & Share My ID';

  @override
  String get myIdMenuLabel => 'My ID';

  @override
  String get logoutButton => 'Logout';

  @override
  String get cameraButtonLabel => 'Camera';

  @override
  String get cameraScreenTitle => 'Camera';

  @override
  String get cameraNotPairedMessage =>
      'No camera has been paired for this Dependent yet.';

  @override
  String get cameraOfflineError =>
      'The camera is paired but isn\'t reachable right now.';

  @override
  String get moduleAccessDeniedCameraError =>
      'You don\'t have permission to view this camera.';

  @override
  String get cameraMaxViewersError =>
      'Too many Guardians are already watching. Try again shortly.';

  @override
  String get startWatchingButtonLabel => 'Start Watching';

  @override
  String get stopWatchingButtonLabel => 'Stop Watching';

  @override
  String get cameraWatchingPlaceholderMessage =>
      'Live video isn\'t wired up yet - this screen tracks the watch session; the picture itself is a later step.';

  @override
  String cameraViewerCountLabel(int count) {
    return '$count watching now';
  }

  @override
  String get savedClipsButtonLabel => 'Saved Clips';

  @override
  String get cameraClipsScreenTitle => 'Saved Clips';

  @override
  String get noSavedClipsMessage => 'No saved clips yet.';

  @override
  String get clipTriggerPanicLabel => 'Panic Mode';

  @override
  String get clipTriggerAlarmLabel => 'Remote Alarm';

  @override
  String get clipStatusUploaded => 'Saved';

  @override
  String get clipStatusPending => 'Recording...';

  @override
  String get clipStatusMissed => 'Missed';

  @override
  String get downloadClipButtonLabel => 'Download';

  @override
  String get deleteClipButtonLabel => 'Delete';

  @override
  String get deleteClipConfirmTitle => 'Delete this clip?';

  @override
  String get deleteClipConfirmBody => 'This saved clip will be removed.';

  @override
  String get clipDeletedConfirmation => 'Clip deleted';

  @override
  String get cameraBeingViewedBanner =>
      'A Guardian is watching your camera right now';

  @override
  String get cameraModeMenuLabel => 'Use this phone as camera';

  @override
  String get cameraModeScreenTitle => 'Camera mode';

  @override
  String get cameraModeIntroMessage =>
      'Turn this phone into a camera that Guardians can watch. Keep it plugged in, connected to Wi-Fi, and left open on this screen.';

  @override
  String get cameraModeNameFieldLabel => 'Camera name (optional)';

  @override
  String get cameraModeNameFieldHint => 'e.g. Living room';

  @override
  String get cameraModePairButton => 'Pair this phone as camera';

  @override
  String get cameraModePairedIdleStatus =>
      'Paired. Waiting for a Guardian to watch.';

  @override
  String get cameraModeVideoPendingNote =>
      'Live video isn\'t wired up yet - this screen tracks the pairing and watch status; sending the picture itself is a later step.';

  @override
  String get cameraModeStopButton => 'Stop being this Dependent\'s camera';

  @override
  String get cameraModeStopConfirmTitle => 'Stop camera mode?';

  @override
  String get cameraModeStopConfirmBody =>
      'This phone will stop being paired as a camera. Any Guardian currently watching will be disconnected.';

  @override
  String get cameraModeKeepOpenHint =>
      'Keep this screen open while this phone is acting as the camera.';

  @override
  String get cameraModeSetPinTitle => 'Set a PIN for this camera';

  @override
  String get cameraModePinFieldHint => '4-digit PIN';

  @override
  String get cameraModeSetPinButton => 'Set PIN';

  @override
  String get cameraModeEnterPinTitle => 'Enter PIN to stop camera mode';

  @override
  String get cameraModeWrongPinError => 'Wrong PIN. Try again.';

  @override
  String get analyticsButtonLabel => 'Analytics';

  @override
  String get analyticsScreenTitle => 'Analytics';

  @override
  String get analyticsDays7Label => '7 days';

  @override
  String get analyticsDays30Label => '30 days';

  @override
  String get analyticsDays90Label => '90 days';

  @override
  String get adherenceSectionHeader => 'Medication adherence';

  @override
  String get adherenceRateLabel => 'Adherence rate';

  @override
  String get adherenceTakenLabel => 'Taken';

  @override
  String get adherenceMissedLabel => 'Missed';

  @override
  String get adherenceWaitingLabel => 'Waiting';

  @override
  String adherenceStreakLabel(int days) {
    return 'Streak: $days days';
  }

  @override
  String get adherenceChangeVsPreviousLabel => 'Change vs previous period';

  @override
  String get adherencePerMedicineHeader => 'By medicine';

  @override
  String get adherenceAccessDeniedMessage =>
      'You don\'t have permission to view medication adherence for this Dependent.';

  @override
  String get noAdherenceDataMessage =>
      'No medication data yet for this period.';

  @override
  String get vitalsSectionHeader => 'Vitals trends';

  @override
  String get vitalsAccessDeniedMessage =>
      'You don\'t have permission to view vitals trends for this Dependent.';

  @override
  String get vitalsMetricCountLabel => 'Readings';

  @override
  String get vitalsMinLabel => 'Min';

  @override
  String get vitalsMaxLabel => 'Max';

  @override
  String get vitalsAverageLabel => 'Average';

  @override
  String get vitalsLatestLabel => 'Latest';

  @override
  String get vitalsTrendLabel => 'Trend';

  @override
  String get vitalsTrendRising => 'Rising';

  @override
  String get vitalsTrendFalling => 'Falling';

  @override
  String get vitalsTrendSteady => 'Steady';

  @override
  String get noVitalsTrendDataMessage => 'No vitals data yet for this period.';

  @override
  String get bloodPressureChartSystolicOnlyNote =>
      'Chart shows the systolic (top) number only.';

  @override
  String get callDependentButtonLabel => 'Call';

  @override
  String get callButtonTooltip => 'Call';

  @override
  String get voiceCallOption => 'Voice call';

  @override
  String get videoCallOption => 'Video call';

  @override
  String get callStartingLabel => 'Starting call…';

  @override
  String get callRingingLabel => 'Calling…';

  @override
  String get callFailedMessage => 'Couldn\'t start the call. Please try again.';

  @override
  String get callDeclinedMessage => 'Call declined.';

  @override
  String get callNoAnswerMessage => 'No answer.';

  @override
  String get callEndedMessage => 'Call ended.';

  @override
  String get callScreenOkButton => 'OK';

  @override
  String get declineCallButton => 'Decline';

  @override
  String get acceptCallButton => 'Accept';

  @override
  String get incomingVideoCallLabel => 'Incoming video call';

  @override
  String get incomingVoiceCallLabel => 'Incoming voice call';

  @override
  String get callConnectingLabel => 'Connecting…';

  @override
  String get callAlreadyEndedMessage => 'This call has already ended.';

  @override
  String get cancelCallTooltip => 'Cancel call';

  @override
  String get muteMicTooltip => 'Mute microphone';

  @override
  String get unmuteMicTooltip => 'Unmute microphone';

  @override
  String get speakerOnTooltip => 'Turn off speaker';

  @override
  String get speakerOffTooltip => 'Turn on speaker';

  @override
  String get alertsOpenTabLabelNoCount => 'Open';

  @override
  String get alertsNoticesTabLabelNoCount => 'Notices';

  @override
  String get createAccountConsentText =>
      'By creating an account you agree to the Privacy Policy and Terms.';

  @override
  String get createAccountPrivacyLinkLabel => 'Privacy Policy';

  @override
  String get createAccountTermsLinkLabel => 'Terms';

  @override
  String get legalPrivacyTitle => 'Privacy Policy';

  @override
  String get legalTermsTitle => 'Terms';

  @override
  String get legalDraftVersionLabel => 'v0.2 (draft) · 23 Nov 2026';

  @override
  String get privacyWhatThisIsTitle => 'What this is';

  @override
  String get privacyWhatThisIsBody =>
      'Humsafar helps a family look after someone they love. It is a final-year university project, so this is a prototype. Please read this page before you register.';

  @override
  String get privacyWhatWeCollectTitle => 'What we collect';

  @override
  String get privacyWhatWeCollectBody =>
      '• Your name, email address, phone number and password. The password is stored scrambled, never as plain text.\n• For a Dependent: a CNIC number and a live photo to check who they are. Your photo is used only to check that you are a real person. Humsafar does not store it.\n• The location of the Dependent\'s phone.\n• Health information that the Dependent or a Guardian enters: medicines, readings (blood pressure, sugar, SpO2, temperature), records, appointments and wellness check answers.\n• Messages and voice messages.\n• Camera video while a Guardian is watching, and short clips after a Panic or alarm.\n• A notification code for your phone, and a log of who did what (the audit log).';

  @override
  String get privacyWhyWeCollectTitle => 'Why we collect it';

  @override
  String get privacyWhyWeCollectBody =>
      'To keep the Dependent safe: to alert Guardians in an emergency, to send medicine and wellness reminders, to show where the Dependent is, and to keep their records in one place. We do not sell your data and we do not show ads.';

  @override
  String get privacyWhoCanSeeTitle => 'Who can see it';

  @override
  String get privacyWhoCanSeeBody =>
      '• The Primary Guardian can see everything about their Dependent.\n• A Secondary Guardian sees only what the Primary Guardian allows.\n• The Dependent sees their own information, and can see who is watching the camera.\n• An emergency contact gets a text message only when an emergency alert reaches them.\n• A doctor link opens only the records the Guardian chose, for a limited time.';

  @override
  String get privacyServicesWeUseTitle => 'Services we use';

  @override
  String get privacyServicesWeUseBody =>
      'Hosting (Render), notifications (Firebase), and calls and live video (ZegoCloud). Text messages (SMS) are simulated in this prototype.';

  @override
  String get privacyHowWeProtectTitle => 'How we protect it';

  @override
  String get privacyHowWeProtectBody =>
      'Data travels over HTTPS. Record files, video clips and reports are stored encrypted. Too many wrong passwords or codes are blocked for a while. Live video is protected on its way through the video provider, but it is not end-to-end encrypted.';

  @override
  String get privacyHowLongWeKeepTitle => 'How long we keep it';

  @override
  String get privacyHowLongWeKeepBody =>
      'While your account is open. After an account is closed, it can be reopened for 60 days. After that the data is deleted, or the identity is removed. The activity log is kept one year longer.';

  @override
  String get privacyYourChoicesTitle => 'Your choices';

  @override
  String get privacyYourChoicesBody =>
      'You can close your account in Settings. The Primary Guardian can hide record categories from a Secondary Guardian, and can change what each Secondary may do.';

  @override
  String get privacyNotMedicalAdviceTitle => 'Not medical advice';

  @override
  String get privacyNotMedicalAdviceBody =>
      'Humsafar shows numbers and reminders. It does not diagnose or say whether a reading is good or bad. Ask a doctor what a reading means.';

  @override
  String get privacyContactTitle => 'Contact';

  @override
  String get privacyContactBody =>
      'Humsafar project team: humsafar.app.pk@gmail.com.';

  @override
  String get termsAPrototypeTitle => 'A prototype';

  @override
  String get termsAPrototypeBody =>
      'Humsafar is a student project. It can change, stop working or lose test data. It is provided as it is, with no promise that it will always work.';

  @override
  String get termsWhoCanUseTitle => 'Who can use it';

  @override
  String get termsWhoCanUseBody =>
      'Guardians must be adults (18 or older). A Guardian may link a Dependent only with that person\'s knowledge and agreement.';

  @override
  String get termsYourResponsibilitiesTitle => 'Your responsibilities';

  @override
  String get termsYourResponsibilitiesBody =>
      'Give correct information. Keep your password private. Do not use Humsafar to track or watch someone who does not know. Do not use it for anything illegal.';

  @override
  String get termsNotEmergencyServiceTitle => 'It is not an emergency service';

  @override
  String get termsNotEmergencyServiceBody =>
      'The Panic button and alerts can be delayed by the internet, the phone or its battery. In a real emergency, also call the emergency numbers (Edhi 115, Rescue 1122, Police 15).';

  @override
  String get termsHealthInformationTitle => 'Health information';

  @override
  String get termsHealthInformationBody =>
      'What you enter is for your own records. It is not medical advice.';

  @override
  String get termsAccountsTitle => 'Accounts';

  @override
  String get termsAccountsBody =>
      'You can close your account at any time. We may close an account that is misused.';

  @override
  String get termsChangesTitle => 'Changes';

  @override
  String get termsChangesBody =>
      'We may update this page. The version is shown at the top.';

  @override
  String get bandBluetoothPermissionDeniedMessage =>
      'Bluetooth and location permissions are needed to scan for your band. Please allow them in your phone\'s Settings.';

  @override
  String get bandScanButtonLabel => 'Scan for Band';

  @override
  String get bandScanningMessage => 'Scanning for your Humsafar Band…';

  @override
  String get bandScanTimeoutMessage =>
      'Couldn\'t find a nearby Humsafar Band. Make sure it\'s turned on and close to your phone, or enter its address below.';

  @override
  String get bandBluetoothOffMessage =>
      'Bluetooth is turned off. Turn it on, then tap Scan again.';

  @override
  String get liveBandBlockedByCameraModeMessage =>
      'This phone is acting as a camera right now, so it can\'t also run a live band session.';

  @override
  String get cameraModeRecordingClipStatus =>
      'Recording a clip for your Guardian…';

  @override
  String get cameraOnlyLoginHint =>
      'Setting up a spare phone as a Dependent\'s camera?';

  @override
  String get cameraOnlyLoginButton => 'Set up this phone as a camera';

  @override
  String get cameraOnlyLoginGuardianError =>
      'This option is only for a Dependent account.';

  @override
  String get bandTapToConnectHint => 'Tap to connect';

  @override
  String get bandScanAgainLinkLabel => 'Not your band? Scan again';

  @override
  String get bandEnterManuallyLinkLabel => 'Enter the address manually instead';

  @override
  String get bandBackToScanLinkLabel => 'Scan for my band instead';

  @override
  String get liveReadingsButtonLabel => 'Live Readings';

  @override
  String get liveBandScreenTitle => 'Live Band Readings';

  @override
  String get liveBandRequestingPermissionsMessage =>
      'Asking for Bluetooth permission…';

  @override
  String get liveBandScanningMessage => 'Looking for your Humsafar Band…';

  @override
  String get liveBandConnectingMessage => 'Connecting to your band…';

  @override
  String get liveBandConnectedMessage => 'Connected';

  @override
  String get liveBandDisconnectedMessage => 'Disconnected';

  @override
  String get liveBandReconnectPromptMessage =>
      'Your band disconnected. Tap below to reconnect.';

  @override
  String get liveBandReconnectButtonLabel => 'Reconnect';

  @override
  String get liveBandConnectFailedMessage =>
      'Couldn\'t connect to the band. Make sure it\'s turned on and nearby, then try again.';

  @override
  String get liveBandNotFoundMessage =>
      'Couldn\'t find a nearby Humsafar Band. Make sure it\'s turned on and close to your phone.';

  @override
  String get liveBandPermissionDeniedMessage =>
      'Bluetooth and location permissions are needed to connect to your band. Please allow them in your phone\'s Settings.';

  @override
  String get liveHeartRateLabel => 'Heart Rate';

  @override
  String get liveSpo2Label => 'Oxygen (SpO2)';

  @override
  String get liveTemperatureLabel => 'Temperature';

  @override
  String get liveStepsLabel => 'Steps';

  @override
  String get liveNoReadingYetLabel => 'Waiting for a reading…';

  @override
  String get liveBandSyncingMessage => 'Sending readings to your Guardian…';

  @override
  String get liveBandLastSyncedLabel => 'Last sent';

  @override
  String get changePasswordScreenTitle => 'Change password';

  @override
  String get otherPhonesSignedOutNote => 'Your other phones are signed out';

  @override
  String get thisPhoneStaysSignedInNote => 'This phone stays signed in.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmNewPasswordLabel => 'Confirm new password';

  @override
  String get newPasswordRule1 => 'At least 8 characters.';

  @override
  String get newPasswordRule2 => 'Not a common password, such as 12345678.';

  @override
  String get newPasswordRule3 => 'Different from your current password.';

  @override
  String get changePasswordButtonLabel => 'Change password';

  @override
  String get changePasswordSuccessSnackbar =>
      'Password changed. Your other phones were signed out.';

  @override
  String get wrongCurrentPasswordError => 'That\'s not your current password.';

  @override
  String get passwordUnchangedError =>
      'That\'s already your password. Choose a different one.';

  @override
  String tooManyPasswordAttemptsMessage(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s.';
  }

  @override
  String get accountMenuTooltip => 'Account';

  @override
  String get logoutConfirmTitleGuardian => 'Log out of Humsafar?';

  @override
  String get logoutConfirmBodyGuardian =>
      'You will be signed out on every phone where you use Humsafar.';

  @override
  String get logoutConfirmWarningGuardian =>
      'You will not get alerts, calls or messages until you log in again.';

  @override
  String get logoutConfirmTitleDependent => 'Log out?';

  @override
  String get logoutConfirmBodyDependent =>
      'You will stop getting alarms and calls from your family on this phone.';

  @override
  String get logoutConfirmWarningDependent =>
      'You are signed out on all your phones.';

  @override
  String get stayLoggedInButtonLabel => 'Stay logged in';

  @override
  String get logoutNoInternetNote =>
      'No internet? You are still signed out on this phone.';

  @override
  String get signedOutNoticeTitle => 'You were signed out';

  @override
  String get signedOutNoticeBody =>
      'You logged out, or changed your password, on another phone. Please log in again.';

  @override
  String get changePasswordServerOnlyNote =>
      'Matching of the two new passwords is checked on the phone. The server gets only the current and the new password.';

  @override
  String get auditLogButtonLabel => 'Audit log';

  @override
  String get auditLogScreenTitle => 'Audit log';

  @override
  String get auditLogFilterAllTime => 'All time';

  @override
  String get auditLogFilterLast7Days => 'Last 7 days';

  @override
  String get auditLogFilterLast30Days => 'Last 30 days';

  @override
  String get auditLogEmptyMessage => 'No activity recorded yet.';

  @override
  String get closeDependentButtonLabel => 'Close this account';

  @override
  String get closeMyAccountButtonLabel => 'Close my account';

  @override
  String get closeMyAccountScreenTitle => 'Close my account';

  @override
  String get closeMyAccountWarningBody =>
      'Your account will be closed and you\'ll be signed out on every phone. You can reopen it within 60 days by logging in again. After that, your details are permanently deleted.';

  @override
  String get closeMyAccountConfirmButton => 'Close my account';

  @override
  String get closeDependentsFirstError =>
      'You\'re the Primary Guardian for a linked Dependent. Close that Dependent\'s account first, or ask another Guardian to take over as Primary.';

  @override
  String get wrongConfirmationPasswordError => 'That password is wrong.';

  @override
  String closeDependentScreenTitle(String name) {
    return 'Close $name\'s account';
  }

  @override
  String closeDependentWarningBody(String name) {
    return '$name will be signed out and won\'t be able to log in. Every Guardian will lose access, and doctor links, open alerts and schedules will stop. This can still be reopened later if you change your mind — the account is only deleted for good after 60 days.';
  }

  @override
  String get yourPasswordLabel => 'Your password';

  @override
  String get closeDependentConfirmButton => 'Close account';

  @override
  String get aboutScreenTitle => 'About';

  @override
  String get aboutVersionLabel => 'Version';

  @override
  String get aboutAppTagline =>
      'Remote care and monitoring for the people you look after.';

  @override
  String get aboutAppDescription =>
      'Humsafar is a Final Year Project prototype built by a university team. It connects a Guardian with the person they look after for health vitals, reminders, location and emergency alerts.';
}
