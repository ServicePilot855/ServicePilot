// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Khmer Central Khmer (`km`).
class AppLocalizationsKm extends AppLocalizations {
  AppLocalizationsKm([String locale = 'km']) : super(locale);

  @override
  String get appName => 'ServicePilot';

  @override
  String get commonBack => 'ត្រឡប់ក្រោយ';

  @override
  String get commonOr => 'or';

  @override
  String commonLoading(String label) {
    return '$label, loading';
  }

  @override
  String commonStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String commonStepCount(int step, int total) {
    return '$step of $total';
  }

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get commonLogInLink => 'Log in';

  @override
  String get commonAlreadyHaveAccount => 'Already have an account?';

  @override
  String get commonBackToLogin => 'Back to Login';

  @override
  String get commonYourDetails => 'Your details';

  @override
  String get commonSecurity => 'Security';

  @override
  String get commonFullNameLabel => 'Full Name';

  @override
  String get commonEmailAddressLabel => 'Email Address';

  @override
  String get commonPhoneCambodiaLabel => 'Phone Number (Cambodia)';

  @override
  String get commonPasswordLabel => 'Password';

  @override
  String get commonConfirmPasswordLabel => 'Confirm Password';

  @override
  String get commonPasswordHint => 'Min. 8 characters';

  @override
  String get commonRepeatPasswordHint => 'Repeat your password';

  @override
  String get commonFullNameRequired => 'Full name is required';

  @override
  String get commonEmailRequired => 'Email is required';

  @override
  String get commonEmailInvalid => 'Please enter a valid email address';

  @override
  String get commonPhoneRequired => 'Phone number is required';

  @override
  String get commonPhoneInvalid => 'Enter a valid Cambodian phone (+855...)';

  @override
  String get commonPasswordRequired => 'Password is required';

  @override
  String get commonPasswordMinLength => 'Must be at least 8 characters';

  @override
  String get commonPasswordsDoNotMatch => 'Passwords do not match';

  @override
  String get commonInvalidLinkTitle => 'Invalid or Expired Link';

  @override
  String get roleHomeowner => 'Customer';

  @override
  String get roleIndependentProvider => 'Independent Technician';

  @override
  String get roleCompany => 'Service Company';

  @override
  String get roleCompanyTechnician => 'Company Technician';

  @override
  String get roleAdmin => 'Platform Admin';

  @override
  String get splashTagline => 'Home repairs, booked in one place.';

  @override
  String get splashFootnote =>
      'Student prototype · Phnom Penh · Sample data only';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to book and track your home services.';

  @override
  String get loginIdentifierLabel => 'Phone number or email';

  @override
  String get loginIdentifierHint => 'name@example.com or 012 345 678';

  @override
  String get loginIdentifierRequired =>
      'Please enter your phone number or email';

  @override
  String get loginPasswordHint => 'Your password';

  @override
  String get loginPasswordRequired => 'Please enter your password';

  @override
  String get loginPasswordMinLength => 'Password must be at least 8 characters';

  @override
  String get loginRememberMe => 'Remember me';

  @override
  String get loginForgotPassword => 'Forgot password?';

  @override
  String get loginSubmit => 'Log In';

  @override
  String get loginGoogle => 'Continue with Google (Customer)';

  @override
  String get loginNewPrompt => 'New to ServicePilot?';

  @override
  String get loginCreateAccount => 'Create an account';

  @override
  String get roleSelectTitle => 'How will you use ServicePilot?';

  @override
  String get roleSelectSubtitle =>
      'Pick one. You can create another account later.';

  @override
  String get roleSelectHomeownerTitle => 'Homeowner';

  @override
  String get roleSelectHomeownerDesc => 'Find, book and track home services';

  @override
  String get roleSelectHomeownerContinue => 'Continue as homeowner';

  @override
  String get roleSelectProviderTitle => 'Service provider';

  @override
  String get roleSelectProviderDesc =>
      'Accept requests, send quotes, update jobs';

  @override
  String get roleSelectProviderContinue => 'Continue as service provider';

  @override
  String get roleSelectCompanyTitle => 'Service company';

  @override
  String get roleSelectCompanyDesc => 'Assign technicians to customer bookings';

  @override
  String get roleSelectCompanyContinue => 'Continue as service company';

  @override
  String homeGreeting(String name) {
    return 'សួស្តី $name';
  }

  @override
  String get homeFallbackName => 'អ្នកប្រើប្រាស់';

  @override
  String homeNameWithCompany(String name, String company) {
    return '$name · $company';
  }

  @override
  String get homeSignedIn => 'Signed in';

  @override
  String get homeComingSoonNotice =>
      'Booking, tracking and provider tools arrive in the next sprint.';

  @override
  String get homeLogOut => 'ចាកចេញពីគណនី';

  @override
  String get homeAdminGreeting =>
      'The platform admin dashboard is coming soon.';

  @override
  String get homeCompanyGreeting =>
      'Your team management and booking overview are coming soon.';

  @override
  String get homeCompanyTechnicianGreeting =>
      'ការងារដែលបានចាត់ឱ្យអ្នក រួមទាំងទីកន្លែង និងពេលវេលា មាននៅខាងក្រោម។';

  @override
  String get homeCustomerGreeting =>
      'Your home repair booking dashboard is coming soon.';

  @override
  String get homeTechnicianGreeting =>
      'Your job board and earnings dashboard are coming soon.';

  @override
  String get registerContinue => 'Continue';

  @override
  String get registerPasswordTitle => 'Set up your password';

  @override
  String registerPasswordSubtitle(String email) {
    return 'You will log in with $email and this password.';
  }

  @override
  String get registerRuleLength => 'At least 8 characters';

  @override
  String get registerRuleMatch => 'Both passwords match';

  @override
  String get registerRuleMet => 'done';

  @override
  String get registerRuleNotMet => 'not yet';

  @override
  String get registerOk => 'OK';

  @override
  String get registerCustomerTitle => 'Customer Registration';

  @override
  String get registerCustomerSubmit => 'Create Account';

  @override
  String get registerCustomerHeaderTitle => 'Book repair services';

  @override
  String get registerCustomerHeaderSubtitle =>
      'Create your account to order fixes and maintenance.';

  @override
  String get registerCustomerGoogleButton => 'Sign up with Google';

  @override
  String get registerCustomerOrUseEmail => 'or use your email';

  @override
  String get registerCustomerNameHint => 'Sok Dara';

  @override
  String get registerCustomerNameTooLong => 'Must be 100 characters or fewer';

  @override
  String get registerCustomerEmailHint => 'sok.dara@example.com';

  @override
  String get registerCustomerPhoneHint => '+855 12 345 678 or 012 345 678';

  @override
  String get registerCustomerSuccessTitle => 'Account Created!';

  @override
  String get registerCustomerSuccessMessage =>
      'Your homeowner account has been created. You can now log in to browse providers and book services.';

  @override
  String get registerCustomerGoToLogin => 'Go to Login';

  @override
  String get registerTechnicianTitle => 'Technician Registration';

  @override
  String get registerTechnicianSubmit => 'Register as Technician';

  @override
  String get registerTechnicianHeaderTitle => 'Offer your skills';

  @override
  String get registerTechnicianHeaderSubtitle =>
      'Register as an independent service provider in Phnom Penh.';

  @override
  String get registerTechnicianNotice =>
      'Your account will have Pending Verification status until approved by the platform. You will be notified once active.';

  @override
  String get registerTechnicianNameHint => 'Virak Chan';

  @override
  String get registerTechnicianNameTooLong =>
      'Full name must not exceed 100 characters';

  @override
  String get registerTechnicianEmailHint => 'virak.chan@example.com';

  @override
  String get registerTechnicianPhoneHint => '+855 87 654 321 or 087 654 321';

  @override
  String get registerTechnicianServiceAreaLabel => 'Service Area / Sangkat';

  @override
  String get registerTechnicianServiceAreaHint =>
      'e.g. Toul Kork, Sen Sok, Daun Penh';

  @override
  String get registerTechnicianServiceAreaRequired =>
      'Service area is required';

  @override
  String get registerTechnicianServiceAreaTooLong =>
      'Service area must not exceed 300 characters';

  @override
  String get registerTechnicianConfirmPasswordRequired =>
      'Please confirm your password';

  @override
  String get registerTechnicianSuccessTitle => 'Pending Review';

  @override
  String get registerTechnicianSuccessMessage =>
      'Your independent technician account has been submitted! Our team checks provider skills and IDs before activating bookings.';

  @override
  String get registerCompanyTitle => 'Company Registration';

  @override
  String get registerCompanySubmit => 'Register Company';

  @override
  String get registerCompanyHeaderTitle => 'Manage your team';

  @override
  String get registerCompanyHeaderSubtitle =>
      'Register your repair or maintenance company on ServicePilot.';

  @override
  String get registerCompanyNotice =>
      'Company accounts undergo business verification before receiving customer bookings. We check registration and contact details.';

  @override
  String get registerCompanyDetailsSection => 'Company details';

  @override
  String get registerCompanyOwnerNameLabel => 'Owner / Admin Full Name';

  @override
  String get registerCompanyOwnerNameHint => 'Sophea Lim';

  @override
  String get registerCompanyOwnerNameRequired => 'Owner full name is required';

  @override
  String get registerCompanyNameLabel => 'ឈ្មោះក្រុមហ៊ុន';

  @override
  String get registerCompanyNameHint => 'ក្រុមហ៊ុនសេវាជួសជុល CoolAir';

  @override
  String get registerCompanyNameRequired => 'សូមបញ្ចូលឈ្មោះក្រុមហ៊ុន។';

  @override
  String get registerCompanyNameTooLong => 'Must be 150 characters or fewer';

  @override
  String get registerCompanyEmailLabel => 'Company Email Address';

  @override
  String get registerCompanyEmailHint => 'contact@company.com';

  @override
  String get registerCompanyPhoneLabel => 'Contact Phone Number';

  @override
  String get registerCompanyPhoneHint => '+855 11 223 344';

  @override
  String get registerCompanyAddressLabel => 'Office Address & Service Area';

  @override
  String get registerCompanyAddressHint =>
      'e.g. St. 315, Toul Kork (Serves Sen Sok, 7 Makara)';

  @override
  String get registerCompanyAddressRequired =>
      'Address and service area are required';

  @override
  String get registerCompanySuccessTitle => 'Company Registered';

  @override
  String get registerCompanySuccessMessage =>
      'Your company profile and owner administrator account have been created! Once verified, you will be able to add technicians and accept customer bookings.';

  @override
  String get activationTitle => 'Activate Account';

  @override
  String get activationSubmit => 'Activate Account';

  @override
  String get activationSuccessTitle => 'Account Activated!';

  @override
  String get activationSuccessMessage =>
      'Your company technician account is active. You can now log in to view assigned repair jobs.';

  @override
  String get activationGoToLogin => 'Go to Login';

  @override
  String get activationInvalidLinkMessage =>
      'This technician invitation link is invalid or has expired. Please ask your company administrator to send you a new invitation.';

  @override
  String get activationHeaderTitle => 'Complete your account';

  @override
  String get activationHeaderSubtitle =>
      'Set your full name and password to activate your company technician profile.';

  @override
  String get activationDefaultCompanyName => 'Service Partner Company';

  @override
  String get activationInvitedRole => 'Invited Company Technician';

  @override
  String get activationEmailLabel => 'Email Address (From invitation)';

  @override
  String get activationFullNameHint => 'Borey Nhem';

  @override
  String get activationPasswordLabel => 'Create Password';

  @override
  String get forgotPasswordTitle => 'Reset Password';

  @override
  String get forgotPasswordSubmit => 'Send Reset Link';

  @override
  String get forgotPasswordHeaderTitle => 'Forgot your password?';

  @override
  String get forgotPasswordHeaderSubtitle =>
      'Enter the email you signed up with and we will send you a reset link.';

  @override
  String get forgotPasswordEmailHint => 'you@example.com';

  @override
  String get forgotPasswordSentTitle => 'Check your inbox';

  @override
  String get forgotPasswordSentMessage =>
      'We sent a time-limited password reset link to:';

  @override
  String get forgotPasswordResend => 'Didn\'t get it? Resend email';

  @override
  String forgotPasswordResendCountdown(int seconds) {
    return 'Resend email in ${seconds}s';
  }

  @override
  String get resetPasswordTitle => 'Create New Password';

  @override
  String get resetPasswordSubmit => 'Reset Password';

  @override
  String get resetPasswordSuccessTitle => 'Password Reset!';

  @override
  String get resetPasswordSuccessMessage =>
      'Your password has been successfully updated. You can now log in with your new credentials.';

  @override
  String get resetPasswordGoToLogin => 'Go to Login';

  @override
  String get resetPasswordRequestNewLink => 'Request New Link';

  @override
  String get resetPasswordInvalidLinkMessage =>
      'This password reset link is invalid or has already been used. Please request a new link.';

  @override
  String get resetPasswordHeaderTitle => 'Set new password';

  @override
  String get resetPasswordHeaderSubtitle => 'Use at least 8 characters.';

  @override
  String get resetPasswordNewPasswordLabel => 'New Password';

  @override
  String get resetPasswordConfirmLabel => 'Confirm New Password';

  @override
  String get resetPasswordConfirmHint => 'Repeat your new password';

  @override
  String get resetPasswordStrengthHint =>
      'Add a capital letter and a number to make it stronger.';

  @override
  String get resetPasswordStrengthWeak => 'Strength: Weak';

  @override
  String get resetPasswordStrengthGood => 'Strength: Good';

  @override
  String get resetPasswordStrengthStrong => 'Strength: Strong';

  @override
  String get discoveryLocation => 'ភ្នំពេញ';

  @override
  String get discoveryHomePrompt => 'តើអ្នកត្រូវការសេវាជួសជុល ឬថែទាំអ្វី?';

  @override
  String get discoveryBrowseServices => 'មើលសេវាកម្ម';

  @override
  String get discoveryHomeCategories => 'ប្រភេទសេវាកម្ម';

  @override
  String get discoveryCategoriesTitle => 'សេវាជួសជុល និងថែទាំ';

  @override
  String get discoverySearchLabel => 'ស្វែងរកប្រភេទសេវា';

  @override
  String get discoveryClearSearch => 'សម្អាតការស្វែងរក';

  @override
  String get discoveryNoMatchingCategories =>
      'រកមិនឃើញប្រភេទសេវាដែលត្រូវនឹងការស្វែងរករបស់អ្នកទេ។';

  @override
  String get discoveryNoCategories => 'មិនទាន់មានប្រភេទសេវាកម្មទេ។';

  @override
  String get discoveryLoadingCategories => 'កំពុងផ្ទុកប្រភេទសេវាកម្ម';

  @override
  String get discoveryCategoriesError => 'មិនអាចផ្ទុកប្រភេទសេវាកម្មបានទេ។';

  @override
  String get discoveryHomeBookings => 'ការកក់សេវាជួសជុលរបស់ខ្ញុំ';

  @override
  String get discoveryNoBookings => 'អ្នកមិនទាន់បានកក់សេវាជួសជុលទេ។';

  @override
  String get discoveryBookingsError => 'មិនអាចផ្ទុកការកក់របស់អ្នកបានទេ។';

  @override
  String get discoveryLoadingBookings => 'កំពុងផ្ទុកការកក់របស់អ្នក';

  @override
  String get providerDirectoryTitle => 'អ្នកផ្តល់សេវា';

  @override
  String get providerDirectoryEmpty =>
      'មិនទាន់មានអ្នកផ្តល់សេវាសម្រាប់ប្រភេទនេះទេ។';

  @override
  String get providerDirectoryError => 'មិនអាចផ្ទុកបញ្ជីអ្នកផ្តល់សេវាបានទេ។';

  @override
  String get providerDirectoryRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get providerDirectoryLoading => 'កំពុងផ្ទុកបញ្ជីអ្នកផ្តល់សេវា';

  @override
  String get providerOtherCategories => 'មើលប្រភេទសេវាផ្សេងទៀត';

  @override
  String get providerTypeIndependent => 'ជាងជួសជុលឯករាជ្យ';

  @override
  String get providerTypeCompany => 'ក្រុមហ៊ុនជួសជុល';

  @override
  String get providerProfileTitle => 'ព័ត៌មានអ្នកផ្តល់សេវា';

  @override
  String get providerProfileLoading => 'កំពុងផ្ទុកព័ត៌មានអ្នកផ្តល់សេវា';

  @override
  String get providerProfileError => 'មិនអាចផ្ទុកព័ត៌មានអ្នកផ្តល់សេវានេះបានទេ។';

  @override
  String get providerProfileNotFound => 'រកមិនឃើញអ្នកផ្តល់សេវា';

  @override
  String get providerProfileNotFoundBody => 'ព័ត៌មាននេះលែងអាចមើលបានហើយ។';

  @override
  String get providerBack => 'ត្រឡប់ទៅបញ្ជីអ្នកផ្តល់សេវា';

  @override
  String get providerAvailable => 'អាចទទួលការកក់';

  @override
  String get providerUnavailable => 'មិនអាចទទួលការកក់ឥឡូវនេះ';

  @override
  String get providerSpecialties => 'ជំនាញ';

  @override
  String get providerAreas => 'តំបន់ផ្តល់សេវា';

  @override
  String get providerAbout => 'អំពីអ្នកផ្តល់សេវា';

  @override
  String get providerContactTelegram => 'ផ្ញើសារតាម Telegram';

  @override
  String get providerContactMessenger => 'ផ្ញើសារតាម Messenger';

  @override
  String get providerContactNote =>
      'បើកនៅខាងក្រៅ ServicePilot។ ការកក់ និងតម្លៃរបស់អ្នកនៅដដែល។';

  @override
  String providerContactOpenError(String app) {
    return 'មិនអាចបើក $app បានទេ។ សូមពិនិត្យថាបានដំឡើង $app ឬកម្មវិធីរុករកបណ្ដាញ រួចព្យាយាមម្ដងទៀត។';
  }

  @override
  String get providerNoReviews => 'មិនទាន់មានការវាយតម្លៃ';

  @override
  String get providerRatingUnavailable => 'មិនមានព័ត៌មានវាយតម្លៃ';

  @override
  String providerReviewCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'ការវាយតម្លៃ $countString';
  }

  @override
  String providerRatingSummary(String score, String reviews) {
    return '$score · $reviews';
  }

  @override
  String providerRatingAnnouncement(String score, String reviews) {
    return '$score លើ ៥ ពិន្ទុ។ $reviews';
  }

  @override
  String get providerContinueBooking => 'បន្តទៅការកក់';

  @override
  String get bookingFormTitle => 'Book a repair';

  @override
  String get bookingFormHeading => 'Request a repair';

  @override
  String bookingFormSubtitle(String provider) {
    return '$provider will review your request and confirm or decline it.';
  }

  @override
  String get bookingServiceSection => 'Which service do you need?';

  @override
  String get bookingServiceGeneral => 'General repair visit';

  @override
  String get bookingProblemSection => 'What\'s wrong?';

  @override
  String get bookingProblemLabel => 'Describe the problem';

  @override
  String get bookingProblemHint =>
      'For example: the bedroom AC blows warm air and drips water';

  @override
  String get bookingProblemPrivacyHelper =>
      'អ្នកផ្តល់សេវាអាចអានព័ត៌មាននេះមុនពេលទទួលយកសំណើ។ សូមកុំបញ្ចូលអាសយដ្ឋាន និងលេខទូរសព្ទរបស់អ្នក។';

  @override
  String get bookingAddressLabel => 'Repair address';

  @override
  String get bookingAddressHint => 'House no., street, sangkat, khan';

  @override
  String get bookingAddressHelper =>
      'Include the street and khan so the technician can find you.';

  @override
  String get bookingWhereSection => 'Where is the repair?';

  @override
  String get bookingLocationAdd => 'Pin it on the map';

  @override
  String get bookingLocationAddHelper =>
      'Optional. Helps the technician find a borey or alley.';

  @override
  String get bookingLocationPinned => 'Pinned on the map';

  @override
  String get bookingLocationChange => 'Change pin';

  @override
  String get bookingLocationRemove => 'Remove pin';

  @override
  String get bookingPhotosLabel => 'Photos';

  @override
  String bookingPhotosHelper(int max, int mb) {
    return 'Optional. Up to $max photos, $mb MB each. They help the provider bring the right parts.';
  }

  @override
  String get bookingPhotosAdd => 'Add photo';

  @override
  String get bookingPhotosTake => 'Take a photo';

  @override
  String get bookingPhotosChoose => 'Choose from gallery';

  @override
  String bookingPhotoRemove(int number) {
    return 'Remove photo $number';
  }

  @override
  String bookingPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos attached',
      one: '1 photo attached',
    );
    return '$_temp0';
  }

  @override
  String bookingErrorTooManyPhotos(int max) {
    return 'You can add up to $max photos.';
  }

  @override
  String bookingErrorPhotoTooLarge(int mb) {
    return 'Each photo must be $mb MB or smaller. Choose a smaller photo.';
  }

  @override
  String get bookingErrorPhotoPick =>
      'We couldn\'t open your photos. Check the app\'s camera and photo permissions.';

  @override
  String get bookingSummaryPhotos => 'Photos';

  @override
  String get locationPickerTitle => 'Pin the repair address';

  @override
  String get locationPickerHint =>
      'Move the map until the pin sits on the place that needs the repair.';

  @override
  String get locationPickerConfirm => 'Use this location';

  @override
  String get locationPickerZoomIn => 'Zoom in';

  @override
  String get locationPickerZoomOut => 'Zoom out';

  @override
  String get bookingWhenSection => 'When should they come?';

  @override
  String get bookingDateLabel => 'Date';

  @override
  String get bookingTimeLabel => 'Time';

  @override
  String get bookingDatePlaceholder => 'Choose a date';

  @override
  String get bookingTimePlaceholder => 'Choose a time';

  @override
  String get bookingEstimateLabel => 'Starting price';

  @override
  String bookingEstimateValue(String price) {
    return 'From $price';
  }

  @override
  String get bookingPaymentNote =>
      'This is a request, not a payment. You pay the provider directly after the job, once the final price is agreed.';

  @override
  String get bookingSubmit => 'Send booking request';

  @override
  String get bookingErrorServiceRequired => 'Choose the service you need.';

  @override
  String get bookingErrorDescriptionRequired =>
      'Describe the problem so the provider knows what to expect.';

  @override
  String bookingErrorDescriptionTooShort(int min) {
    return 'Add a little more detail (at least $min characters).';
  }

  @override
  String bookingErrorDescriptionTooLong(int max) {
    return 'Keep the description under $max characters.';
  }

  @override
  String get bookingErrorAddressRequired =>
      'Enter the address where the repair is needed.';

  @override
  String get bookingErrorAddressTooShort =>
      'Add your street and khan so the technician can find you.';

  @override
  String bookingErrorAddressTooLong(int max) {
    return 'Keep the address under $max characters.';
  }

  @override
  String get bookingErrorDateTimeRequired => 'Choose a date and a time.';

  @override
  String bookingErrorDateTimeTooSoon(int hours) {
    return 'Choose a time at least $hours hour from now.';
  }

  @override
  String bookingErrorDateTimeTooFar(int days) {
    return 'Choose a date within the next $days days.';
  }

  @override
  String get bookingErrorSaveFailed =>
      'We couldn\'t send your request. Check your connection and try again.';

  @override
  String bookingProviderUnavailable(String provider) {
    return '$provider isn\'t taking new bookings right now.';
  }

  @override
  String get bookingProviderNotFound => 'We couldn\'t find this provider.';

  @override
  String get bookingSentTitle => 'Request sent';

  @override
  String bookingSentMessage(String provider) {
    return '$provider will review it and confirm or decline. You\'ll see their answer on the booking status page.';
  }

  @override
  String get bookingSentMessageGeneric =>
      'The provider will review it and confirm or decline. You\'ll see their answer on the booking status page.';

  @override
  String get bookingSummaryService => 'Service';

  @override
  String get bookingSummaryWhen => 'កាលបរិច្ឆេទ និងម៉ោង';

  @override
  String get bookingSummaryAddress => 'Address';

  @override
  String get bookingSentViewStatus => 'View booking status';

  @override
  String get bookingSentBackHome => 'Back to home';

  @override
  String get bookingInboxTitle => 'សំណើកក់ចូល';

  @override
  String get bookingInboxDetailTitle => 'សំណើកក់សេវា';

  @override
  String get bookingInboxEmpty => 'អ្នកមិនមានសំណើកក់ដែលកំពុងរង់ចាំទេ។';

  @override
  String get bookingInboxUnavailable => 'សំណើកក់នេះមិនអាចបើកបានទេ។';

  @override
  String get bookingInboxPending => 'កំពុងរង់ចាំ';

  @override
  String get bookingInboxJobDetails => 'ព័ត៌មានលម្អិតអំពីការងារ';

  @override
  String get bookingInboxDateUnavailable => 'មិនមានព័ត៌មានអំពីម៉ោងណាត់ជួប';

  @override
  String get bookingInboxLoading => 'កំពុងផ្ទុកសំណើកក់';

  @override
  String get bookingInboxError =>
      'មិនអាចផ្ទុកសំណើកក់បានទេ។ សូមពិនិត្យការភ្ជាប់អ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។';

  @override
  String get bookingInboxRetry => 'ព្យាយាមម្តងទៀត';

  @override
  String get offeringCreateTitle => 'បន្ថែមសេវាកម្ម';

  @override
  String get offeringEditTitle => 'កែសម្រួលសេវាកម្ម';

  @override
  String get offeringEditSave => 'រក្សាទុកការកែប្រែ';

  @override
  String get offeringEditSuccess => 'បានធ្វើបច្ចុប្បន្នភាពសេវាកម្ម។';

  @override
  String get offeringEditError =>
      'មិនអាចរក្សាទុកការកែប្រែបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get offeringEditUnavailable => 'មិនអាចកែសម្រួលសេវាកម្មនេះបានទេ។';

  @override
  String get offeringWithdrawnBadge => 'បានដកចេញ';

  @override
  String get offeringWithdrawAction => 'ដកសេវាកម្មចេញ';

  @override
  String get offeringRepublishAction => 'ផ្សព្វផ្សាយសេវាកម្មឡើងវិញ';

  @override
  String get offeringWithdrawDialogTitle => 'ដកសេវាកម្មនេះចេញមែនទេ?';

  @override
  String get offeringWithdrawDialogBody =>
      'អតិថិជននឹងលែងឃើញសេវាកម្មនេះ មិនអាចដាក់ក្នុងកន្ត្រក ឬស្នើសុំសម្រង់តម្លៃបានទេ។ ការកក់ និងសម្រង់តម្លៃដែលបានអនុម័តរួច នៅតែមាននៅក្នុងកំណត់ត្រារបស់អ្នក។';

  @override
  String get offeringWithdrawConfirm => 'ដកសេវាកម្មចេញ';

  @override
  String get offeringWithdrawKeep => 'រក្សាទុកឱ្យដំណើរការ';

  @override
  String get offeringRepublishDialogTitle =>
      'ផ្សព្វផ្សាយសេវាកម្មនេះឡើងវិញមែនទេ?';

  @override
  String get offeringRepublishDialogBody =>
      'អតិថិជននឹងឃើញសេវាកម្មនេះម្តងទៀត ហើយអាចកក់ ឬស្នើសុំសម្រង់តម្លៃបាន។';

  @override
  String get offeringRepublishConfirm => 'ផ្សព្វផ្សាយឡើងវិញ';

  @override
  String get offeringRepublishKeep => 'រក្សាទុកជាបានដកចេញ';

  @override
  String get offeringAvailabilityNotAuthorized =>
      'អ្នកអាចផ្លាស់ប្តូរស្ថានភាពសេវាកម្មរបស់អ្នកប៉ុណ្ណោះ។';

  @override
  String get offeringAvailabilityNotFound => 'សេវាកម្មនេះលែងមានហើយ។';

  @override
  String get offeringAvailabilityFailed =>
      'មិនអាចធ្វើបច្ចុប្បន្នភាពសេវាកម្មនេះបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get offeringHeaderTitle => 'សេវាកម្មថ្មី';

  @override
  String get offeringCreateSubtitle =>
      'ផ្សព្វផ្សាយសេវាកម្មថ្មីជាមួយតម្លៃកំណត់ ឬតម្លៃស្នើសុំសម្រង់តម្លៃ។';

  @override
  String get offeringCategoryLabel => 'ប្រភេទសេវាកម្ម';

  @override
  String get offeringCategoryHint => 'ជ្រើសរើសប្រភេទ';

  @override
  String get offeringCategoryRequired => 'សូមជ្រើសរើសប្រភេទសេវាកម្ម។';

  @override
  String get offeringCategoriesEmpty => 'មិនមានប្រភេទសេវាកម្មសកម្មទេ។';

  @override
  String get offeringCategoriesError =>
      'មិនអាចផ្ទុកប្រភេទសេវាកម្មបានទេ។ សូមត្រឡប់ក្រោយ ហើយបើកទម្រង់ម្ដងទៀត។';

  @override
  String get offeringTitleLabel => 'ឈ្មោះសេវាកម្ម';

  @override
  String get offeringTitleHint => 'ឧ. ការផ្លាស់ប្តូរផ្ទាំងសៀគ្វីម៉ាស៊ីនត្រជាក់';

  @override
  String get offeringTitleRequired => 'សូមបញ្ចូលឈ្មោះសេវាកម្ម។';

  @override
  String get offeringTitleMinLength => 'ឈ្មោះត្រូវមានយ៉ាងតិច ៣ តួអក្សរ។';

  @override
  String get offeringDescLabel => 'ការពិពណ៌នា';

  @override
  String get offeringDescHint => 'ពន្យល់ពីទំហំការងារ ឬការធ្វើរោគវិនិច្ឆ័យ...';

  @override
  String get offeringDescRequired => 'សូមបញ្ចូលការពិពណ៌នា។';

  @override
  String get offeringDescMinLength => 'ការពិពណ៌នាត្រូវមានយ៉ាងតិច ១០ តួអក្សរ។';

  @override
  String get offeringPricingModeLabel => 'ទម្រង់កំណត់តម្លៃ';

  @override
  String get offeringModeQuote => 'ត្រូវការសម្រង់តម្លៃផ្ទាល់ខ្លួន';

  @override
  String get offeringModeQuoteDesc =>
      'មិនដាក់ក្នុងកន្ត្រកផ្ទាល់ឡើយ។ អតិថិជនដាក់សំណើដើម្បីទទួលបានការប៉ាន់ស្មានតម្លៃ។';

  @override
  String get offeringNoticeQuoteMode =>
      'ទម្រង់សម្រង់តម្លៃសកម្ម៖ ការទិញក្នុងតម្លៃថេរត្រូវបានបិទ។ អតិថិជននឹងត្រូវស្នើសុំផ្ញើព័ត៌មានលម្អិត និងរូបថតសម្រាប់ការវាយតម្លៃ។';

  @override
  String get offeringBadgeQuoteRequired => 'ត្រូវការសម្រង់តម្លៃ';

  @override
  String get offeringCtaRequestQuote => 'ស្នើសុំសម្រង់តម្លៃ';

  @override
  String get offeringCtaBookService => 'កក់សេវាកម្ម';

  @override
  String get offeringNoticeQuoteRequiredBooking =>
      'អ្នកកំពុងស្នើសុំសម្រង់តម្លៃផ្ទាល់ខ្លួនសម្រាប់សេវាកម្មនេះ។ អ្នកនឹងមិនត្រូវបានគិតប្រាក់ជាមុនទេ។ អ្នកផ្តល់សេវានឹងពិនិត្យមើលការងារ និងផ្តល់ការប៉ាន់ស្មានតម្លៃជាផ្លូវការមុនពេលចាប់ផ្តើម។';

  @override
  String get offeringModeFixed => 'តម្លៃកំណត់ថេរ';

  @override
  String get offeringModeFixedDesc => 'តម្លៃថេរជាក់លាក់ជាមុន។';

  @override
  String get offeringPriceLabel => 'តម្លៃគោល (\$)';

  @override
  String get offeringPriceRequired => 'សូមបញ្ចូលតម្លៃគោលត្រឹមត្រូវ។';

  @override
  String get offeringPricePositive =>
      'សូមបញ្ចូលតម្លៃធំជាងសូន្យ និងមានខ្ទង់ទសភាគយ៉ាងច្រើនពីរខ្ទង់។';

  @override
  String get offeringUnitLabel => 'ខ្នាតតម្លៃ (ជម្រើស)';

  @override
  String get offeringUnitHint => 'ឧ. ការងារ, ម៉ោង, គ្រឿង';

  @override
  String get offeringCreateButton => 'ផ្សព្វផ្សាយសេវាកម្ម';

  @override
  String get offeringSuccessSnackbar => 'សេវាកម្មត្រូវបានផ្សព្វផ្សាយដោយជោគជ័យ!';

  @override
  String get offeringPublishError =>
      'មិនអាចផ្សព្វផ្សាយសេវាកម្មបានទេ។ សូមពិនិត្យការតភ្ជាប់ និងសិទ្ធិគណនីអ្នកផ្តល់សេវា រួចព្យាយាមម្ដងទៀត។';

  @override
  String get offeringUnauthorized =>
      'មានតែគណនីអ្នកផ្តល់សេវា និងក្រុមហ៊ុនប៉ុណ្ណោះដែលអាចផ្សព្វផ្សាយសេវាកម្មបាន។';

  @override
  String get offeringActiveRequired =>
      'គណនីអ្នកផ្តល់សេវាត្រូវតែសកម្មដើម្បីផ្សព្វផ្សាយសេវាកម្ម។';

  @override
  String get offeringDashboardTitle => 'សេវាកម្មរបស់ខ្ញុំ';

  @override
  String get offeringAddButton => 'បន្ថែមសេវាកម្ម';

  @override
  String get offeringEmptyNotice =>
      'អ្នកមិនទាន់បានផ្សព្វផ្សាយសេវាកម្មណាមួយនៅឡើយទេ។ ចុច \"+ បន្ថែមសេវាកម្ម\" ដើម្បីបន្ថែម។';

  @override
  String get offeringLoadError =>
      'មិនអាចផ្ទុកសេវាកម្មបាននៅពេលនេះទេ។ សូមពិនិត្យការតភ្ជាប់អ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។';

  @override
  String get adminDashboardTitle => 'ការគ្រប់គ្រងប្រព័ន្ធ';

  @override
  String get adminAccountLookupTitle => 'ស្វែងរកគណនី';

  @override
  String get adminAccountLookupId => 'លេខសម្គាល់គណនី';

  @override
  String get adminAccountLookupIdHint => 'ឧទាហរណ៍៖ abC123xYz';

  @override
  String get adminAccountLookupSearch => 'ស្វែងរក';

  @override
  String get adminAccountLookupInvalid => 'សូមបញ្ចូលលេខសម្គាល់គណនីត្រឹមត្រូវ។';

  @override
  String get adminAccountLookupResult => 'ព័ត៌មានសង្ខេបអំពីគណនី';

  @override
  String adminAccountLookupRole(String role) {
    return 'តួនាទី៖ $role';
  }

  @override
  String adminAccountLookupStatus(String status) {
    return 'ស្ថានភាព៖ $status';
  }

  @override
  String get adminAccountLookupEmpty => 'រកមិនឃើញគណនីសម្រាប់លេខសម្គាល់នេះទេ។';

  @override
  String get adminAccountLookupDenied =>
      'មានតែអ្នកគ្រប់គ្រងប្រព័ន្ធដែលមានគណនីសកម្មប៉ុណ្ណោះដែលអាចស្វែងរកគណនីបាន។';

  @override
  String get adminAccountLookupError =>
      'មិនអាចស្វែងរកគណនីបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get adminAccountLookupUnknown => 'មិនមានព័ត៌មាន';

  @override
  String get adminAccountStatusActive => 'សកម្ម';

  @override
  String get adminAccountStatusSuspended => 'បានផ្អាក';

  @override
  String get adminBookingLookupTitle => 'ស្វែងរកការកក់';

  @override
  String get adminBookingLookupInvalid => 'សូមបញ្ចូលលេខយោងការកក់ត្រឹមត្រូវ។';

  @override
  String get adminBookingLookupResult => 'ព័ត៌មានសង្ខេបអំពីការកក់';

  @override
  String get adminBookingLookupProvider => 'អ្នកផ្តល់សេវា';

  @override
  String get adminBookingLookupStatus => 'ស្ថានភាព';

  @override
  String get adminBookingLookupEmpty => 'រកមិនឃើញការកក់សម្រាប់លេខសម្គាល់នេះទេ។';

  @override
  String get adminBookingLookupDenied =>
      'មានតែអ្នកគ្រប់គ្រងប្រព័ន្ធដែលមានគណនីសកម្មប៉ុណ្ណោះដែលអាចស្វែងរកការកក់បាន។';

  @override
  String get adminBookingLookupError =>
      'មិនអាចស្វែងរកការកក់បានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get adminPendingProvidersSection =>
      'ពាក្យស្នើសុំអ្នកផ្តល់សេវាដែលកំពុងរង់ចាំ';

  @override
  String get adminApprovedProvidersSection => 'អ្នកផ្តល់សេវាដែលបានអនុម័ត';

  @override
  String get adminPendingProvidersEmpty =>
      'មិនមានពាក្យស្នើសុំអ្នកផ្តល់សេវាដែលត្រូវពិនិត្យទេ។';

  @override
  String get adminPendingBadge => 'កំពុងរង់ចាំការផ្ទៀងផ្ទាត់';

  @override
  String get adminApprovedBadge => 'បានអនុម័ត និងសកម្ម';

  @override
  String get adminProviderReviewTitle => 'ពិនិត្យអ្នកផ្តល់សេវា';

  @override
  String get adminReviewAction => 'ពិនិត្យពាក្យស្នើសុំ';

  @override
  String get adminApproveProviderButton => 'អនុម័តអ្នកផ្តល់សេវា';

  @override
  String adminProviderApprovedNotice(String provider) {
    return '$provider ត្រូវបានអនុម័ត សកម្ម និងអាចទទួលការកក់ពីអតិថិជនបាន។';
  }

  @override
  String get adminPendingVerificationNotice =>
      'អ្នកផ្តល់សេវានេះកំពុងរង់ចាំការផ្ទៀងផ្ទាត់ ហើយមិនទាន់បង្ហាញក្នុងការស្វែងរករបស់អតិថិជនទេ។';

  @override
  String get adminVerificationChecklistTitle => 'ព័ត៌មានផ្ទៀងផ្ទាត់';

  @override
  String get adminContactEmailLabel => 'អ៊ីមែល';

  @override
  String get adminContactPhoneLabel => 'លេខទូរស័ព្ទទំនាក់ទំនង';

  @override
  String get adminAccessDeniedTitle => 'តម្រូវឱ្យមានសិទ្ធិអ្នកគ្រប់គ្រង';

  @override
  String get adminAccessDeniedMessage =>
      'មានតែអ្នកគ្រប់គ្រងប្រព័ន្ធប៉ុណ្ណោះដែលអាចពិនិត្យ ឬអនុម័តគណនីអ្នកផ្តល់សេវាបាន។';

  @override
  String get adminViewCustomerProfileButton => 'មើលទម្រង់សម្រាប់អតិថិជន';

  @override
  String get companyProfileEdit => 'កែព័ត៌មានក្រុមហ៊ុន';

  @override
  String get companyProfileDescription => 'ការពិពណ៌នា (ស្រេចចិត្ត)';

  @override
  String get companyProfileDescriptionHint =>
      'ជួសជុលប្រព័ន្ធទឹក និងអគ្គិសនីតាមផ្ទះ';

  @override
  String get companyProfileAreaHint => 'សែនសុខ ទួលគោក';

  @override
  String get companyProfileAreaRequired => 'សូមបញ្ចូលតំបន់ផ្តល់សេវា។';

  @override
  String get companyProfileContacts => 'តំណទំនាក់ទំនង';

  @override
  String get companyProfileOptionalContacts => 'តំណទំនាក់ទំនង (ស្រេចចិត្ត)';

  @override
  String get companyProfileTelegram => 'Telegram';

  @override
  String get companyProfileTelegramExample => 'https://t.me/coolair';

  @override
  String get companyProfileMessenger => 'Messenger';

  @override
  String get companyProfileMessengerExample => 'https://m.me/coolair';

  @override
  String companyProfileInvalidLink(String example) {
    return 'សូមបញ្ចូលតំណដូចជា $example។';
  }

  @override
  String companyProfileLengthError(int limit) {
    return 'សូមប្រើអក្សរមិនលើសពី $limit តួ។';
  }

  @override
  String get companyProfileUnavailable =>
      'គណនីនេះមិនមានព័ត៌មានក្រុមហ៊ុនដែលអាចកែបានទេ។';

  @override
  String get companyProfileLoading => 'កំពុងផ្ទុកព័ត៌មានក្រុមហ៊ុន';

  @override
  String get companyProfileLoadError =>
      'មិនអាចផ្ទុកព័ត៌មានក្រុមហ៊ុនរបស់អ្នកបានទេ។';

  @override
  String get companyProfileSaveError =>
      'មិនអាចរក្សាទុកការកែប្រែបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get companyProfileSave => 'រក្សាទុកការកែប្រែ';

  @override
  String get companyProfileSaved => 'បានរក្សាទុកព័ត៌មានក្រុមហ៊ុនហើយ។';

  @override
  String get technicianProfileEdit => 'កែព័ត៌មានជាងជួសជុល';

  @override
  String get technicianProfileName => 'ឈ្មោះពេញ';

  @override
  String get technicianProfileNameHint => 'វីរៈ ចាន់';

  @override
  String get technicianProfileNameRequired => 'សូមបញ្ចូលឈ្មោះពេញរបស់អ្នក។';

  @override
  String get technicianProfileDescription => 'ប្រវត្តិរូបសង្ខេប (ស្រេចចិត្ត)';

  @override
  String get technicianProfileDescriptionHint =>
      'ជាងម៉ាស៊ីនត្រជាក់ជំនាញដែលមានបទពិសោធន៍ជាង ៧ ឆ្នាំ';

  @override
  String get technicianProfileAreaHint => 'សែនសុខ ទួលគោក';

  @override
  String get technicianProfileAreaRequired => 'សូមបញ្ចូលតំបន់ផ្តល់សេវា។';

  @override
  String get technicianProfileContacts => 'តំណទំនាក់ទំនង';

  @override
  String get technicianProfileOptionalContacts => 'តំណទំនាក់ទំនង (ស្រេចចិត្ត)';

  @override
  String get technicianProfileTelegram => 'Telegram';

  @override
  String get technicianProfileTelegramExample => 'https://t.me/virakchan';

  @override
  String get technicianProfileMessenger => 'Messenger';

  @override
  String get technicianProfileMessengerExample => 'https://m.me/virakchan';

  @override
  String technicianProfileInvalidLink(String example) {
    return 'សូមបញ្ចូលតំណដូចជា $example។';
  }

  @override
  String technicianProfileLengthError(int limit) {
    return 'សូមប្រើអក្សរមិនលើសពី $limit តួ។';
  }

  @override
  String get technicianProfileUnavailable =>
      'គណនីនេះមិនមានព័ត៌មានជាងដែលអាចកែបានទេ។';

  @override
  String get technicianProfileLoading => 'កំពុងផ្ទុកព័ត៌មានជាងជួសជុល';

  @override
  String get technicianProfileLoadError =>
      'មិនអាចផ្ទុកព័ត៌មានជាងជួសជុលរបស់អ្នកបានទេ។';

  @override
  String get technicianProfileSaveError =>
      'មិនអាចរក្សាទុកការកែប្រែបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get technicianProfileSave => 'រក្សាទុកការកែប្រែ';

  @override
  String get technicianProfileSaved => 'បានរក្សាទុកព័ត៌មានជាងជួសជុលហើយ។';

  @override
  String get providerOfferingsSection => 'សេវាកម្ម និងការផ្តល់ជូនដែលមាន';

  @override
  String get bookingConfirmedAppointmentLabel => 'ពេលវេលាណាត់ជួបដែលបានបញ្ជាក់';

  @override
  String get bookingPreferredAppointmentLabel =>
      'កាលបរិច្ឆេទ និងពេលវេលាដែលចង់បាន';

  @override
  String get providerBookingsTitle => 'ការកក់ដែលបានទទួលយក';

  @override
  String get providerBookingsEmpty => 'អ្នកមិនទាន់មានការកក់ដែលបានទទួលយកទេ។';

  @override
  String get providerBookingsLoadError =>
      'មិនអាចផ្ទុកសំណើកក់បានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get providerBookingDetailTitle => 'ព័ត៌មានសំណើកក់';

  @override
  String get providerBookingConfirmButton => 'បញ្ជាក់ការណាត់ជួប';

  @override
  String get providerBookingConfirmSuccess =>
      'បានបញ្ជាក់ការណាត់ជួប! អតិថិជនអាចមើលឃើញពេលវេលាដែលបានបញ្ជាក់ហើយ។';

  @override
  String get providerBookingNotAuthorized =>
      'អ្នកមិនមានសិទ្ធិបញ្ជាក់ការកក់នេះទេ។';

  @override
  String get providerBookingIneligible =>
      'ការកក់នេះមិនអាចបញ្ជាក់បានក្នុងស្ថានភាពបច្ចុប្បន្នទេ។';

  @override
  String get providerBookingReviewAction => 'ពិនិត្យ';

  @override
  String get providerAssignmentTitle => 'ចាត់តាំងជាង';

  @override
  String get providerAssignmentSave => 'រក្សាទុកការចាត់តាំង';

  @override
  String get providerAssignmentEmpty =>
      'មិនមានជាងសកម្មក្នុងបញ្ជីក្រុមហ៊ុនរបស់អ្នកទេ។';

  @override
  String get providerAssignmentLoadError =>
      'មិនអាចផ្ទុកបញ្ជីជាងរបស់អ្នកបានទេ។ សូមព្យាយាមម្ដងទៀត។';

  @override
  String get providerAssignmentSaveError =>
      'មិនអាចរក្សាទុកការចាត់តាំងបានទេ។ សូមបើកបញ្ជីជ្រើសរើសជាង ហើយព្យាយាមម្ដងទៀត។';

  @override
  String get providerAssignmentIneligible =>
      'មិនអាចចាត់តាំងជាងសម្រាប់ការកក់នេះបានទៀតទេ។';

  @override
  String get providerBookingDeclineButton => 'បដិសេធសំណើ';

  @override
  String get providerBookingDeclineDialogTitle =>
      'តើអ្នកចង់បដិសេធសំណើនេះមែនទេ?';

  @override
  String get providerBookingDeclineDialogBody =>
      'អតិថិជននឹងឃើញសំណើនេះជា «បានបដិសេធ»។ បន្ទាប់ពីនេះ អ្នកនឹងមិនអាចបញ្ជាក់វាទៀតទេ។';

  @override
  String get providerBookingDeclineReasonLabel => 'មូលហេតុនៃការបដិសេធ';

  @override
  String get providerBookingDeclineReasonHint =>
      'ឧទាហរណ៍ ៖ នៅក្រៅតំបន់សេវាកម្មរបស់យើងនៅថ្ងៃនោះ';

  @override
  String get providerBookingDeclineReasonRequired =>
      'សូមបញ្ចូលមូលហេតុខ្លីៗ ដើម្បីឱ្យអតិថិជនអាចរៀបចំការងារផ្សេង។';

  @override
  String get providerBookingDeclineReasonTooLong =>
      'សូមរក្សាមូលហេតុឱ្យក្រោម ៣០០ តួអក្សរ។';

  @override
  String get providerBookingDeclineKeep => 'រក្សាសំណើ';

  @override
  String get providerBookingDeclineConfirm => 'បញ្ជាក់ការបដិសេធ';

  @override
  String get providerBookingDeclineSuccess =>
      'បានបដិសេធសំណើ។ អតិថិជនអាចឃើញការកក់នេះជា «បានបដិសេធ» នៅក្នុងប្រវត្តិរបស់ពួកគេ។';

  @override
  String get providerBookingDeclinedNotice =>
      'អ្នកបានបដិសេធសំណើនេះ។ អតិថិជនអាចឃើញស្ថានភាព «បានបដិសេធ» នៅក្នុងប្រវត្តិការកក់របស់ពួកគេ។';

  @override
  String get providerDeclinedRequestsTitle => 'សំណើដែលបានបដិសេធ';

  @override
  String get providerDeclinedRequestsEmpty => 'អ្នកមិនមានសំណើដែលបានបដិសេធទេ។';

  @override
  String get providerBookingDeclineIneligible => 'សំណើនេះមិនអាចបដិសេធបានទៀតទេ។';

  @override
  String get providerBookingDeclineNotAuthorized =>
      'អ្នកមិនមានសិទ្ធិបដិសេធសំណើនេះទេ។';

  @override
  String get cartAddButton => 'បន្ថែមទៅកន្ត្រក';

  @override
  String cartAddedSnackbar(String serviceTitle) {
    return 'បានបន្ថែម $serviceTitle ទៅក្នុងកន្ត្រក។';
  }

  @override
  String cartErrorDifferentProvider(String providerName) {
    return 'កន្ត្រករបស់អ្នកមានសេវាកម្មពី $providerName រួចហើយ។ សូមសម្អាតកន្ត្រកមុនពេលបន្ថែមពីអ្នកផ្តល់សេវាផ្សេង។';
  }

  @override
  String get cartErrorDifferentProviderGeneric =>
      'កន្ត្រករបស់អ្នកមានសេវាកម្មពីអ្នកផ្តល់សេវាផ្សេងរួចហើយ។ សូមសម្អាតកន្ត្រកមុនពេលបន្ថែមសេវាកម្មនេះ។';

  @override
  String get cartErrorQuoteRequired =>
      'សេវាកម្មដែលត្រូវការសម្រង់តម្លៃមិនអាចបន្ថែមទៅក្នុងកន្ត្រកបានទេ។ សូមប្រើ ស្នើសុំសម្រង់តម្លៃ ជំនួសវិញ។';

  @override
  String get cartErrorUnavailable =>
      'សេវាកម្មនេះមិនអាចប្រើបាននាពេលបច្ចុប្បន្នទេ ហើយមិនអាចបន្ថែមទៅក្នុងកន្ត្រកបានទេ។';

  @override
  String cartBadgeLabel(int count) {
    return 'កន្ត្រក ($count)';
  }

  @override
  String cartActiveProviderNotice(int count, String providerName) {
    return 'កន្ត្រកមានសេវាកម្មចំនួន $count ពី $providerName។';
  }

  @override
  String get cartTitle => 'កន្ត្រក';

  @override
  String get cartHeading => 'ពិនិត្យកន្ត្រករបស់អ្នក';

  @override
  String cartItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'សេវាកម្មចំនួន $count',
    );
    return '$_temp0';
  }

  @override
  String get cartProviderLabel => 'អ្នកផ្តល់សេវា';

  @override
  String get cartProviderUnknown => 'មិនមានឈ្មោះអ្នកផ្តល់សេវា';

  @override
  String cartItemQuantityPrice(int quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String cartRemoveItem(String serviceTitle) {
    return 'ដក $serviceTitle ចេញ';
  }

  @override
  String get cartTotalLabel => 'សរុប';

  @override
  String cartTotalSemantics(String price) {
    return 'សរុប $price';
  }

  @override
  String get cartPaymentNote =>
      'តម្លៃទាំងនេះជាតម្លៃថេររបស់អ្នកផ្តល់សេវា។ កម្មវិធីមិនយកការទូទាត់ទេ អ្នកបង់ប្រាក់ដោយផ្ទាល់ទៅអ្នកផ្តល់សេវាបន្ទាប់ពីការងាររួចរាល់។';

  @override
  String get cartEmptyTitle => 'កន្ត្រករបស់អ្នកទទេ';

  @override
  String get cartEmptyBody =>
      'បន្ថែមសេវាកម្មតម្លៃថេរពីទំព័រអ្នកផ្តល់សេវា ហើយវានឹងបង្ហាញនៅទីនេះ។';

  @override
  String get cartBrowseServices => 'រកមើលសេវាកម្ម';

  @override
  String cartOpenSemantics(int count) {
    return 'បើកកន្ត្រក សេវាកម្មចំនួន $count';
  }

  @override
  String get quoteFormTitle => 'ស្នើសុំសម្រង់តម្លៃ';

  @override
  String get quoteFormHeading => 'ពិពណ៌នាអំពីការងារ';

  @override
  String quoteFormSubtitle(String provider) {
    return '$provider នឹងពិនិត្យមើលព័ត៌មានលម្អិត និងរូបថតរបស់អ្នក រួចផ្ញើសម្រង់តម្លៃមកវិញ។';
  }

  @override
  String get quoteSelectedOfferingLabel => 'សេវាកម្មដែលបានជ្រើស';

  @override
  String get quoteDescriptionHint =>
      'ឧទាហរណ៍៖ បន្ទះម៉ាស៊ីនត្រជាក់ខាងក្រៅលោតកូដ E5 បន្ទាប់ពីដាច់ភ្លើង';

  @override
  String get quoteRequestFooterNote =>
      'សំណើសម្រង់តម្លៃនេះដាច់ដោយឡែកពីកន្ត្រករបស់អ្នក។ អ្នកអាចកក់ម៉ោងបានបន្ទាប់ពីពិនិត្យ និងយល់ព្រមលើតម្លៃរបស់អ្នកផ្តល់សេវា។';

  @override
  String get quoteSubmit => 'ផ្ញើសំណើសម្រង់តម្លៃ';

  @override
  String get quoteErrorSaveFailed =>
      'មិនអាចផ្ញើសំណើសម្រង់តម្លៃបានទេ។ សូមពិនិត្យការភ្ជាប់អ៊ីនធឺណិត ហើយព្យាយាមម្តងទៀត។';

  @override
  String get quoteOfferingUnavailable =>
      'សេវាកម្មនេះមិនអាចស្នើសុំសម្រង់តម្លៃបានទេនាពេលបច្ចុប្បន្ន។';

  @override
  String get quoteOfferingNotFound => 'រកមិនឃើញសេវាកម្មនេះទេ។';

  @override
  String get quoteSentTitle => 'បានផ្ញើសំណើសម្រង់តម្លៃ';

  @override
  String quoteSentMessage(String provider) {
    return '$provider នឹងពិនិត្យមើលសំណើរបស់អ្នក ហើយផ្ញើសម្រង់តម្លៃមកវិញ។ កន្ត្រករបស់អ្នកមិនត្រូវបានកែប្រែទេ។';
  }

  @override
  String get quoteStatusLabel => 'ស្ថានភាព';

  @override
  String get quoteStatusRequested => 'បានស្នើសុំ';

  @override
  String get quoteStatusQuoted => 'បានផ្ដល់តម្លៃ';

  @override
  String get quoteStatusApproved => 'បានអនុម័ត';

  @override
  String get quoteStatusRejected => 'បានបដិសេធ';

  @override
  String get quoteSummaryProvider => 'អ្នកផ្តល់សេវា';

  @override
  String get quoteSummaryDescription => 'ព័ត៌មានលម្អិតអំពីបញ្ហា';

  @override
  String get quoteSentViewStatus => 'មើលសំណើសម្រង់តម្លៃ';

  @override
  String get quoteDetailTitle => 'សំណើសម្រង់តម្លៃ';

  @override
  String get quoteDetailLoading => 'កំពុងផ្ទុកសំណើសម្រង់តម្លៃ';

  @override
  String get quoteDetailNotFound => 'រកមិនឃើញសំណើសម្រង់តម្លៃនេះទេ។';

  @override
  String get quoteDetailLoadFailed =>
      'មិនអាចផ្ទុកសំណើសម្រង់តម្លៃនេះបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String quoteDetailWaitingMessage(String provider) {
    return 'កំពុងរង់ចាំ $provider ពិនិត្យមើលព័ត៌មានលម្អិត និងផ្ញើសម្រង់តម្លៃមកវិញ។';
  }

  @override
  String get discoveryHomeQuotes => 'សំណើសម្រង់តម្លៃរបស់ខ្ញុំ';

  @override
  String get discoveryNoQuotes => 'អ្នកមិនទាន់មានសំណើសម្រង់តម្លៃទេ។';

  @override
  String get discoveryQuotesError => 'មិនអាចផ្ទុកសំណើសម្រង់តម្លៃរបស់អ្នកបានទេ។';

  @override
  String get discoveryLoadingQuotes => 'កំពុងផ្ទុកសំណើសម្រង់តម្លៃរបស់អ្នក';

  @override
  String get quoteLoadMore => 'បង្ហាញសំណើសម្រង់តម្លៃចាស់ៗ';

  @override
  String get providerQuotesTitle => 'សំណើសម្រង់តម្លៃ';

  @override
  String get providerQuotesEmpty => 'មិនទាន់មានសំណើសម្រង់តម្លៃទេ។';

  @override
  String get providerQuotesLoadError =>
      'មិនអាចផ្ទុកសំណើសម្រង់តម្លៃបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get providerQuoteDetailTitle => 'សំណើសម្រង់តម្លៃ';

  @override
  String providerQuotePhotoLabel(int number) {
    return 'រូបថតទី $number នៃសំណើ';
  }

  @override
  String providerQuotePhotoUnavailable(int number) {
    return 'មិនអាចផ្ទុករូបថតទី $number បានទេ។';
  }

  @override
  String get providerQuoteNotFoundOrInaccessible =>
      'សំណើសម្រង់តម្លៃនេះមិនអាចចូលមើលបានសម្រាប់គណនីរបស់អ្នកទេ។';

  @override
  String get providerQuotePriceLabel => 'តម្លៃដែលបានផ្ដល់';

  @override
  String get providerQuotePriceNotSet => 'មិនទាន់បានផ្ដល់តម្លៃ';

  @override
  String get providerQuoteCustomerLabel => 'ម្ចាស់ផ្ទះ';

  @override
  String get providerQuoteDecisionApproved =>
      'ម្ចាស់ផ្ទះបានអនុម័តតម្លៃដែលអ្នកបានផ្ដល់។';

  @override
  String get providerQuoteDecisionRejected =>
      'ម្ចាស់ផ្ទះបានបដិសេធតម្លៃដែលអ្នកបានផ្ដល់។';

  @override
  String get providerQuoteDecisionWaiting =>
      'កំពុងរង់ចាំម្ចាស់ផ្ទះពិនិត្យតម្លៃដែលអ្នកបានផ្ដល់។';

  @override
  String get providerQuoteDecisionRequested =>
      'មិនទាន់មានការផ្ដល់តម្លៃសម្រាប់សំណើនេះទេ។';

  @override
  String get providerQuotePriceSection => 'តម្លៃរបស់អ្នក';

  @override
  String get providerQuotePriceInputLabel => 'តម្លៃ (ដុល្លារ)';

  @override
  String get providerQuotePriceInputHint => '45.00';

  @override
  String get providerQuotePriceInputHelper =>
      'ម្ចាស់ផ្ទះនឹងឃើញតម្លៃនេះ ហើយត្រូវអនុម័តវាមុនពេលកក់ម៉ោង។';

  @override
  String get providerQuotePriceRequired => 'សូមបញ្ចូលតម្លៃសម្រាប់ការងារនេះ។';

  @override
  String get providerQuoteSendPrice => 'ផ្ញើសម្រង់តម្លៃ';

  @override
  String get providerQuoteErrorAlreadyPriced => 'សំណើនេះមានតម្លៃរួចហើយ។';

  @override
  String get providerQuoteErrorNotAllowed =>
      'អ្នកមិនអាចផ្ដល់តម្លៃសម្រាប់សំណើនេះពីគណនីនេះបានទេ។';

  @override
  String get providerQuoteErrorSaveFailed =>
      'មិនអាចផ្ញើតម្លៃរបស់អ្នកបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String quoteDetailReviewMessage(String provider, String price) {
    return '$provider បានផ្ដល់តម្លៃ $price។ សូមអនុម័តដើម្បីកក់ម៉ោង។';
  }

  @override
  String quoteApproveButton(String price) {
    return 'អនុម័ត $price';
  }

  @override
  String get quoteApprovedPriceLabel => 'តម្លៃដែលបានអនុម័ត';

  @override
  String quoteApprovedMessage(String price, String provider) {
    return 'អ្នកបានអនុម័តតម្លៃ $price។ សូមកក់ម៉ោងជាមួយ $provider។';
  }

  @override
  String get quoteApproveErrorChanged =>
      'សម្រង់តម្លៃនេះបានផ្លាស់ប្តូរ។ សូមពិនិត្យស្ថានភាពចុងក្រោយ។';

  @override
  String get quoteApproveErrorFailed =>
      'មិនអាចអនុម័តសម្រង់តម្លៃនេះបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get quoteBookButton => 'កក់ម៉ោង';

  @override
  String get quoteViewBooking => 'មើលការកក់';

  @override
  String get quoteBookedMessage =>
      'អ្នកបានកក់ម៉ោងសម្រាប់សម្រង់តម្លៃនេះហើយ។ សូមតាមដានវានៅលើទំព័រស្ថានភាពការកក់។';

  @override
  String get quoteBookingTitle => 'កក់ម៉ោង';

  @override
  String get quoteBookingHeading => 'ជ្រើសរើសម៉ោង';

  @override
  String quoteBookingSubtitle(String service, String provider) {
    return '$service ជាមួយ $provider';
  }

  @override
  String quoteBookingPriceNote(String price) {
    return 'តម្លៃ $price ដែលអ្នកបានអនុម័តត្រូវបានរក្សាទុកជាមួយសំណើនេះ។ មិនមានការបង់ប្រាក់នៅក្នុងកម្មវិធីទេ។';
  }

  @override
  String get quoteBookingSubmit => 'ផ្ញើសំណើកក់';

  @override
  String get quoteBookingNotApproved =>
      'សូមអនុម័តតម្លៃដែលបានផ្ដល់ មុនពេលកក់ម៉ោង។';

  @override
  String get quoteBookingAlreadyBooked =>
      'អ្នកបានកក់ម៉ោងសម្រាប់សម្រង់តម្លៃនេះរួចហើយ។';

  @override
  String get quoteBookingUnavailable =>
      'សម្រង់តម្លៃនេះមិនអាចកក់ពីគណនីរបស់អ្នកបានទេ។';

  @override
  String get providerActiveBookingsTitle => 'ការណាត់ជួប និងការងារបច្ចុប្បន្ន';

  @override
  String get providerActiveBookingsEmpty =>
      'អ្នកមិនទាន់មានការណាត់ជួប ឬការងារកំពុងដំណើរការទេ។';

  @override
  String get providerAssignedTechnicianLabel => 'ជាងដែលបានចាត់តាំង';

  @override
  String providerBookingTechnicianValue(String name) {
    return 'ចាត់តាំងទៅ $name';
  }

  @override
  String get providerBookingAddressLabel => 'អាសយដ្ឋានសេវាកម្ម';

  @override
  String get providerBookingDescriptionLabel => 'ការពិពណ៌នាបញ្ហា';

  @override
  String get providerBookingEstimatedFeeLabel => 'ថ្លៃប៉ាន់ស្មាន';

  @override
  String get providerBookingStartButton => 'ចាប់ផ្តើមការងារ';

  @override
  String get providerBookingStartDialogTitle => 'ចាប់ផ្តើមការងារនេះមែនទេ?';

  @override
  String get providerBookingStartDialogBody =>
      'អតិថិជននឹងឃើញការងារនេះជា «កំពុងដំណើរការ»។ សូមចាប់ផ្តើមនៅពេលអ្នកទៅដល់ទីតាំង។';

  @override
  String get providerBookingStartConfirm => 'ចាប់ផ្តើមការងារ';

  @override
  String get providerBookingStartKeep => 'មិនទាន់ទេ';

  @override
  String get providerBookingStartedNotice =>
      'បានចាប់ផ្តើមការងារ។ អតិថិជនអាចឃើញវាជា «កំពុងដំណើរការ» ហើយ។';

  @override
  String get providerBookingStartNotAuthorized =>
      'អ្នកមិនមានសិទ្ធិចាប់ផ្តើមការងារនេះទេ។';

  @override
  String get providerBookingStartIneligible =>
      'ការងារនេះមិនអាចចាប់ផ្តើមបានក្នុងស្ថានភាពបច្ចុប្បន្នទេ។';

  @override
  String get providerBookingStartQuotePending =>
      'អតិថិជនមិនទាន់បានអនុម័តសម្រង់តម្លៃសម្រាប់ការងារនេះទេ។';

  @override
  String get bookingStatusConfirmed => 'បានបញ្ជាក់';

  @override
  String get bookingStatusAssigned => 'បានចាត់តាំង';

  @override
  String get bookingStatusInProgress => 'កំពុងដំណើរការ';

  @override
  String get bookingStatusCompleted => 'បានបញ្ចប់';

  @override
  String get bookingStatusCancelled => 'បានបោះបង់';

  @override
  String get bookingStatusDeclined => 'បានបដិសេធ';

  @override
  String get bookingStatusPending => 'កំពុងរង់ចាំ';

  @override
  String get providerHistoryTitle => 'កំណត់ត្រាសេវាកម្ម';

  @override
  String get providerHistorySubtitle =>
      'ការកក់ដែលបានបញ្ចប់ បោះបង់ និងបដិសេធសម្រាប់គណនីរបស់អ្នក។';

  @override
  String get providerHistoryButton => 'កំណត់ត្រាសេវាកម្មដែលបានបញ្ចប់';

  @override
  String get providerHistoryEmpty =>
      'អ្នកមិនទាន់មានកំណត់ត្រាសេវាកម្មដែលបានបញ្ចប់ បោះបង់ ឬបដិសេធទេ។';

  @override
  String get providerHistoryLoadError =>
      'មិនអាចផ្ទុកកំណត់ត្រាសេវាកម្មបានទេ។ សូមព្យាយាមម្តងទៀត។';

  @override
  String get providerBookingCompleteButton => 'សម្គាល់ថាបានបញ្ចប់';

  @override
  String get providerBookingCompleteSuccess =>
      'ការងារត្រូវបានសម្គាល់ថាបានបញ្ចប់! ទាំងអ្នក និងម្ចាស់ផ្ទះអាចមើលឃើញវានៅក្នុងប្រវត្តិសេវាកម្ម។';

  @override
  String get providerBookingCompleteUnauthorized =>
      'មានតែអ្នកផ្តល់សេវាដែលមានសិទ្ធិប៉ុណ្ណោះដែលអាចបញ្ចប់ការកក់នេះបាន។';

  @override
  String get providerBookingCompleteIneligible =>
      'មានតែការងារដែលកំពុងដំណើរការប៉ុណ្ណោះដែលអាចសម្គាល់ថាបានបញ្ចប់។';

  @override
  String get cartCheckoutButton => 'បន្តទៅការបញ្ជាទិញ';

  @override
  String get cartCheckoutTitle => 'ការបញ្ជាទិញ';

  @override
  String get cartCheckoutServicesSection => 'សេវាកម្មរបស់អ្នក';

  @override
  String get bookingErrorCartInvalid =>
      'សេវាកម្មមួយក្នុងកន្ត្រករបស់អ្នកមិនអាចកក់បានទៀតទេ។ សូមត្រឡប់ទៅកន្ត្រក ពិនិត្យវា ហើយព្យាយាមម្តងទៀត។';

  @override
  String get bookingErrorCartMixedProviders =>
      'កន្ត្រករបស់អ្នកមានសេវាកម្មពីអ្នកផ្តល់សេវាច្រើនជាងមួយ។ សូមរក្សាទុកតែសេវាកម្មពីអ្នកផ្តល់សេវាតែមួយ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get bookingSummaryReference => 'លេខយោងការកក់';

  @override
  String get bookingSummaryServices => 'សេវាកម្ម';

  @override
  String get bookingSummaryTotal => 'សរុប';

  @override
  String bookingSummaryItemLine(String serviceTitle, String price) {
    return '$serviceTitle៖ $price';
  }

  @override
  String get technicianJobsTitle => 'ការងារដែលបានចាត់ឱ្យខ្ញុំ';

  @override
  String get technicianJobsEmpty =>
      'បច្ចុប្បន្នមិនមានការងារចាត់ឱ្យអ្នកទេ។ ការងារដែលក្រុមហ៊ុនចាត់ឱ្យអ្នកនឹងបង្ហាញនៅទីនេះ។';

  @override
  String get technicianJobsLoadError =>
      'មិនអាចផ្ទុកការងាររបស់អ្នកបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get technicianJobsLoading => 'កំពុងផ្ទុកការងាររបស់អ្នក';

  @override
  String get technicianJobDetailTitle => 'ព័ត៌មានលម្អិតការងារ';

  @override
  String get technicianJobUnavailable =>
      'ការងារនេះមិនត្រូវបានចាត់ឱ្យអ្នក ឬលែងសកម្មទៀតហើយ។';

  @override
  String get technicianJobAppointmentLabel => 'ពេលណាត់ជួប';

  @override
  String get technicianJobPreferredTimeLabel =>
      'ពេលវេលាដែលចង់បាន (មិនទាន់បញ្ជាក់)';

  @override
  String get technicianJobServiceLabel => 'សេវាកម្ម';

  @override
  String get technicianJobStartedNotice =>
      'បានចាប់ផ្តើមការងារ។ ក្រុមហ៊ុន និងអតិថិជនអាចឃើញវាជា «កំពុងដំណើរការ» ហើយ។';

  @override
  String get technicianJobCompletedNotice =>
      'ការងារត្រូវបានសម្គាល់ថាបានបញ្ចប់! ក្រុមហ៊ុន និងម្ចាស់ផ្ទះអាចមើលឃើញវានៅក្នុងប្រវត្តិសេវាកម្ម។';

  @override
  String get technicianJobCompleteUnauthorized =>
      'មានតែអ្នកបច្ចេកទេសដែលបានចាត់តាំងឱ្យការងារនេះប៉ុណ្ណោះដែលអាចសម្គាល់ថាបានបញ្ចប់។';

  @override
  String technicianJobAppointmentValue(String time) {
    return 'ពេលណាត់ជួប៖ $time';
  }

  @override
  String technicianJobPreferredTimeValue(String time) {
    return 'ពេលវេលាដែលចង់បាន (មិនទាន់បញ្ជាក់)៖ $time';
  }

  @override
  String get companyInviteTechnicianButton => 'អញ្ជើញអ្នកបច្ចេកទេស';

  @override
  String get companyInviteTechnicianTitle => 'អញ្ជើញអ្នកបច្ចេកទេសក្រុមហ៊ុន';

  @override
  String get companyInviteTechnicianSubtitle =>
      'បញ្ចូលអ៊ីមែលរបស់អ្នកបច្ចេកទេស ដើម្បីបង្កើតតំណភ្ជាប់ដំណើរការគណនីសម្រាប់ក្រុមហ៊ុនរបស់អ្នក។';

  @override
  String get companyInviteTechnicianEmailLabel => 'អ៊ីមែលអ្នកបច្ចេកទេស';

  @override
  String get companyInviteTechnicianEmailHint => 'tech@company.com';

  @override
  String get companyInviteTechnicianInvalidEmail =>
      'សូមបញ្ចូលអាសយដ្ឋានអ៊ីមែលត្រឹមត្រូវ។';

  @override
  String get companyInviteTechnicianSubmit => 'បង្កើតតំណអញ្ជើញ';

  @override
  String get companyInviteTechnicianCreated =>
      'បានបង្កើតតំណដំណើរការគណនី! ចែករំលែកតំណនេះទៅកាន់អ្នកបច្ចេកទេស។';

  @override
  String get companyInviteTechnicianCopyLink => 'ចម្លងតំណ';

  @override
  String get companyInviteTechnicianCopied => 'បានចម្លងតំណដំណើរការគណនី។';

  @override
  String get companyInviteTechnicianError =>
      'មិនអាចបង្កើតការអញ្ជើញបានទេ។ សូមប្រាកដថាក្រុមហ៊ុនរបស់អ្នកត្រូវបានផ្ទៀងផ្ទាត់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get adminAddCategoryTitle => 'បន្ថែមប្រភេទសេវាកម្ម';

  @override
  String get adminAddCategorySubtitle =>
      'បង្កើតប្រភេទសេវាកម្មជួសជុលសកម្ម ដើម្បីឱ្យម្ចាស់ផ្ទះស្វែងរកសេវាពាក់ព័ន្ធបាន។';

  @override
  String get adminCategoryNameLabel => 'ឈ្មោះប្រភេទសេវាកម្ម';

  @override
  String get adminCategoryNameHint => 'ឧទាហរណ៍៖ ការកម្ចាត់សត្វល្អិត';

  @override
  String get adminCategoryNameRequired => 'សូមបញ្ចូលឈ្មោះប្រភេទសេវាកម្ម។';

  @override
  String get adminCategoryNameTooLong =>
      'ឈ្មោះប្រភេទសេវាកម្មត្រូវមាន ១០០ តួអក្សរ ឬតិចជាងនេះ។';

  @override
  String get adminCategoryDescriptionLabel => 'ការពិពណ៌នា';

  @override
  String get adminCategoryDescriptionHint =>
      'ឧទាហរណ៍៖ ការកម្ចាត់កណ្តៀរ កណ្តុរ និងការបាញ់ថ្នាំសត្វល្អិត';

  @override
  String get adminCategoryDescriptionRequired =>
      'សូមបញ្ចូលការពិពណ៌នាប្រភេទសេវាកម្ម។';

  @override
  String get adminCategoryDescriptionTooLong =>
      'ការពិពណ៌នាត្រូវមាន ៥០០ តួអក្សរ ឬតិចជាងនេះ។';

  @override
  String get adminCategoryIconLabel => 'រូបតំណាងប្រភេទ';

  @override
  String get adminCategoryIconTools => 'ជាង និងសោរ';

  @override
  String get adminCategoryIconAc => 'ម៉ាស៊ីនត្រជាក់';

  @override
  String get adminCategoryIconPlumbing => 'ប្រព័ន្ធទឹក';

  @override
  String get adminCategoryIconElectrical => 'អគ្គិសនី';

  @override
  String get adminCategoryIconAppliance => 'ឧបករណ៍ប្រើប្រាស់';

  @override
  String get adminCategoryIconCleaning => 'សម្អាត';

  @override
  String get adminCategoryIconGeneral => 'ជួសជុលទូទៅ';

  @override
  String get adminAddCategorySubmit => 'រក្សាទុកប្រភេទសេវាកម្ម';

  @override
  String get adminAddCategorySuccessTitle => 'បានរក្សាទុកប្រភេទសេវាកម្ម';

  @override
  String adminAddCategorySuccessMessage(String name) {
    return '$name ឥឡូវនេះសកម្ម ហើយបង្ហាញក្នុងការស្វែងរកសេវាកម្មរបស់ម្ចាស់ផ្ទះ។';
  }

  @override
  String get adminAddCategoryDone => 'ត្រឡប់ទៅផ្ទាំងគ្រប់គ្រង';

  @override
  String get adminAddCategoryDuplicate =>
      'មានប្រភេទសេវាកម្មដែលមានឈ្មោះនេះរួចហើយ។';

  @override
  String get adminAddCategoryDenied =>
      'មានតែអ្នកគ្រប់គ្រងប្រព័ន្ធដែលមានគណនីសកម្មប៉ុណ្ណោះដែលអាចបន្ថែមប្រភេទសេវាកម្មបាន។';

  @override
  String get adminAddCategoryError =>
      'មិនអាចរក្សាទុកប្រភេទសេវាកម្មបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get adminEditCategoriesTitle => 'កែប្រែប្រភេទសេវាកម្ម';

  @override
  String get adminEditCategoriesSubtitle =>
      'ជ្រើសរើសប្រភេទសេវាកម្ម ដើម្បីកែឈ្មោះ ឬការពិពណ៌នាដែលម្ចាស់ផ្ទះឃើញ។';

  @override
  String get adminEditCategoriesLoading => 'កំពុងផ្ទុកប្រភេទសេវាកម្ម';

  @override
  String get adminEditCategoriesEmpty =>
      'មិនទាន់មានប្រភេទសេវាកម្មសកម្មសម្រាប់កែប្រែនៅឡើយទេ។';

  @override
  String get adminEditCategoriesLoadError =>
      'មិនអាចផ្ទុកប្រភេទសេវាកម្មបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String adminEditCategoryAction(String name) {
    return 'កែប្រែ $name';
  }

  @override
  String get adminEditCategoryTitle => 'កែប្រែប្រភេទសេវាកម្ម';

  @override
  String get adminEditCategorySubtitle =>
      'កែឈ្មោះ ឬការពិពណ៌នាដែលម្ចាស់ផ្ទះឃើញ នៅពេលស្វែងរកសេវាកម្ម។';

  @override
  String get adminEditCategoryKeepsLinks =>
      'ការរក្សាទុកនឹងរក្សាលេខសម្គាល់ប្រភេទសេវាកម្មនេះ ដូច្នេះអ្នកផ្តល់សេវា និងសេវាកម្មរបស់វានៅតែភ្ជាប់ជាមួយវា។';

  @override
  String get adminEditCategorySubmit => 'រក្សាទុកការផ្លាស់ប្តូរ';

  @override
  String get adminEditCategorySuccessTitle => 'បានកែប្រែប្រភេទសេវាកម្ម';

  @override
  String adminEditCategorySuccessMessage(String name) {
    return 'ម្ចាស់ផ្ទះឥឡូវនេះឃើញ $name ជាមួយព័ត៌មានថ្មី។';
  }

  @override
  String get adminEditCategoryDone => 'ត្រឡប់ទៅបញ្ជីប្រភេទសេវាកម្ម';

  @override
  String get adminEditCategoryDenied =>
      'មានតែអ្នកគ្រប់គ្រងប្រព័ន្ធដែលមានគណនីសកម្មប៉ុណ្ណោះដែលអាចកែប្រែប្រភេទសេវាកម្មបាន។';

  @override
  String get adminEditCategoryNotFoundTitle => 'រកមិនឃើញប្រភេទសេវាកម្ម';

  @override
  String get adminEditCategoryNotFound =>
      'ប្រភេទសេវាកម្មនេះមិនមាននៅក្នុងបញ្ជីទៀតទេ។ សូមត្រឡប់ក្រោយ ហើយជ្រើសរើសមួយផ្សេងទៀត។';

  @override
  String get adminEditCategoryLoadError =>
      'មិនអាចផ្ទុកប្រភេទសេវាកម្មនេះបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get adminEditCategoryError =>
      'មិនអាចរក្សាទុកការផ្លាស់ប្តូររបស់អ្នកបានទេ។ សូមពិនិត្យការតភ្ជាប់ ហើយព្យាយាមម្តងទៀត។';

  @override
  String get navHome => 'ទំព័រដើម';

  @override
  String get navBookings => 'ការកក់';

  @override
  String get navQuotes => 'សម្រង់តម្លៃ';

  @override
  String get navAccount => 'គណនី';

  @override
  String get navJobs => 'ការងារ';

  @override
  String get navServices => 'សេវាកម្ម';

  @override
  String get navOverview => 'ទិដ្ឋភាពទូទៅ';

  @override
  String get navTools => 'ឧបករណ៍';

  @override
  String get navBarLabel => 'ម៉ឺនុយមេ';

  @override
  String get homeBookingHistory => 'ប្រវត្តិការកក់';

  @override
  String get accountEmailLabel => 'អ៊ីមែល';

  @override
  String get accountPhoneLabel => 'ទូរស័ព្ទ';

  @override
  String get accountCompanyLabel => 'ក្រុមហ៊ុន';

  @override
  String get adminToolsSupportSection => 'ជំនួយគាំទ្រ';

  @override
  String get adminToolsCatalogSection => 'បញ្ជីសេវាកម្ម';

  @override
  String get homeServicesTitle => 'សេវាកម្មដែលមាន';

  @override
  String homeServiceOpenSemantics(String service, String provider) {
    return '$service ដោយ $provider';
  }
}
