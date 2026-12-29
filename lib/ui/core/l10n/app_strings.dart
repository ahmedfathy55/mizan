import '../../../domain/models/enums.dart';

class AppStrings {
  const AppStrings(this.locale);

  final AppLocale locale;
  bool get isAr => locale == AppLocale.ar;

  String pick(String ar, String en) => isAr ? ar : en;

  // Brand & Shell
  String get brand => pick('ميزان', 'Mizan');
  String get brandTagline => pick(
    'تحدي خاص بدون إنترنت لمجموعة الأصدقاء',
    'Private offline group fitness challenge',
  );
  String get switchLang => pick('English', 'العربية');
  String get offlineBadge =>
      pick('تخزين محلي · مزامنة LAN فقط', 'Offline-first · LAN Sync Only');
  String get privacyNotice => pick(
    'لا يتطلب أي أذونات للجهاز أو إنترنت خارجي — بدون كاميرا أو مايكروفون أو جهات اتصال.',
    'Zero device permissions & zero external internet APIs — no camera, mic, or contacts.',
  );

  // Navigation
  String get navLeaderboard => pick('الترتيب', 'Leaderboard');
  String get navTracker => pick('التتبع', 'Tracker');
  String get navMeals => pick('الوجبات', 'Meals');
  String get navTrophies => pick('الجوائز', 'Trophies');
  String get lockAccount => pick('تبديل / قفل', 'Lock');

  // Login, Simplified Welcome & Onboarding Wizard
  String get welcomeHeadline => pick('أهلاً بك في ميزان', 'Welcome to Mizan');
  String get welcomeSubtitle => pick(
    'تحدي خسارة الوزن مع أصحابك — اختر كيف تريد أن تبدأ:',
    'Weight-loss challenge with friends — pick how to start:',
  );
  String get welcomeSignInTitle => pick('تسجيل الدخول', 'Sign In');
  String get welcomeSignInDesc => pick(
    'لو عندك حساب في المجموعة بالفعل',
    'Already have an account in the group',
  );
  String get welcomeJoinTitle => pick('دخول مجموعة', 'Join a Group');
  String get welcomeJoinDesc => pick(
    'أدخل بياناتك واحصل على اقتراح ذكي لهدفك وسعراتك',
    'Enter your details & get a smart goal and calorie plan',
  );
  String get welcomeCreateTitle => pick('إنشاء مجموعة جديدة', 'Create New Group');
  String get welcomeCreateDesc => pick(
    'ابدأ مجموعة جديدة كمشرف وحدد يوم الوزن الشهري',
    'Start a fresh group as Admin & set monthly weigh-in day',
  );
  String get noLocalGroupYetHint => pick(
    'لا توجد حسابات على هذا الجهاز بعد. اختر «دخول مجموعة» أو «إنشاء مجموعة جديدة».',
    'No accounts on this device yet. Choose "Join a Group" or "Create New Group".',
  );
  String groupMembersCountBadge(String groupName, int count) => pick(
    '$groupName · $count ${count == 1 ? 'عضو' : 'أعضاء'}',
    '$groupName · $count ${count == 1 ? 'member' : 'members'}',
  );
  String get backupSheetTitle =>
      pick('مشاركة ومزامنة المجموعة', 'Share & Sync Group');
  String get backupSheetSubtitle => pick(
    'شارك كود المجموعة عبر واتساب أو تليجرام مع أصحابك على أي جهاز (أندرويد، ماك، أيفون).',
    'Share your group sync code via WhatsApp or Telegram across Android, Mac, or iPhone.',
  );
  String get shareSheetTitle =>
      pick('مشاركة وتوحيد المجموعة 🌍', 'Share & Sync Anywhere 🌍');
  String get shareSheetSubtitle => pick(
    'يعمل بين أندرويد وماك وأيفون وحتى لو صاحبك في بلد تانية!',
    'Works across Android, Mac & iPhone — even in another country!',
  );
  String get shareHowItWorksTitle =>
      pick('طريقة المشاركة في 3 خطوات بسيطة:', 'How sharing works in 3 simple steps:');
  String get shareStep1 => pick(
    'اضغط «نسخ رسالة التحديث» وابعتها لصاحبك على واتساب أو تليجرام.',
    'Tap "Copy Sync Message" and send it to your friend on WhatsApp or Telegram.',
  );
  String get shareStep2 => pick(
    'صاحبك (على أندرويد أو ماك/أيفون) ينسخ الرسالة بالكامل ويضغط «لصق ودمج التحديث» داخل التطبيق.',
    'Your friend (Android, Mac, or iPhone) copies the full message and taps "Paste & Merge".',
  );
  String get shareStep3 => pick(
    'لما يبعتلك كود التحديث بتاعه وتعمله لصق، التطبيق يدمج بياناتكم وأوزانكم كلها تلقائياً بدون مسح أي سجل!',
    'When they send their update back and you paste it, Mizan merges both sides automatically with zero data loss!',
  );
  String get shareCopyMsgBtn =>
      pick('نسخ رسالة التحديث للمشاركة', 'Copy Sync Message to Share');
  String get sharePasteBtn =>
      pick('لصق ودمج تحديث من صديق', 'Paste & Merge Friend\'s Update');
  String get sharePasteInputLabel => pick(
    'الصق رسالة الواتساب بالكامل هنا (أو كود MIZAN1 / JSON):',
    'Paste the full WhatsApp message here (or MIZAN1 / JSON code):',
  );
  String get shareMergeNowBtn =>
      pick('دمج وتحديث المجموعة الآن', 'Merge & Update Group Now');
  String get shareCopiedGuideToast => pick(
    'تم نسخ رسالة التحديث بنجاح! الصقها الآن في واتساب أو تليجرام وأرسلها لصاحبك.',
    'Sync message copied! Paste it in WhatsApp or Telegram to send to your group.',
  );
  String get shareEmptyGroupError => pick(
    'أنشئ مجموعة أو أضف عضواً أولاً قبل نسخ كود المشاركة.',
    'Create a group or add a member first before sharing.',
  );
  String get sharePasteEmptyError => pick(
    'الصق رسالة أو كود التحديث أولاً.',
    'Please paste a sync message or code first.',
  );
  String shareMergedSuccessToast(String groupName, int count) => pick(
    'تم دمج وتحديث مجموعة «$groupName» بنجاح ($count أعضاء)! 🎉',
    'Merged & updated "$groupName" ($count members)! 🎉',
  );
  String get shareRemoteShortcutBtn => pick(
    'مشاركة مع صديق في بلد آخر أو على ماك (واتساب) 🌍',
    'Share with a Friend Abroad or on Mac (WhatsApp) 🌍',
  );
  String get onboardingStep1Of2 => pick('الخطوة 1 من 2', 'Step 1 of 2');
  String get onboardingStep2Of2 => pick('الخطوة 2 من 2', 'Step 2 of 2');
  String get onboardingStep1AccountTitle =>
      pick('بيانات المجموعة وحسابك', 'Group & Account Details');
  String get onboardingStep2BodyTitle =>
      pick('بيانات جسمك وهدفك الصحي', 'Your Body & Healthy Goal');
  String get onboardingNextBtn =>
      pick('التالي: بيانات جسمك وهدفك', 'Next: Body & Smart Goal');
  String get onboardingBackBtn => pick('رجوع', 'Back');
  String get onboardingFinishJoinBtn =>
      pick('انضمام للمجموعة والبدء الآن', 'Join Group & Start');
  String get onboardingFinishCreateBtn =>
      pick('إنشاء المجموعة والبدء الآن', 'Create Group & Start');
  String get lanPullOptionalTitle => pick(
    'هل مجموعتك على موبايل صاحبك؟',
    'Is your group on a friend\'s phone?',
  );
  String get lanPullOptionalSubtitle => pick(
    'اكتب رقم الـ IP من جهاز المشرف لسحب المجموعة على نفس الواي فاي (أو أكمل مباشرة على هذا الجهاز).',
    'Enter the Admin\'s LAN IP to pull the group over Wi-Fi (or continue directly on this device).',
  );
  String get lanGroupReadyLabel =>
      pick('المجموعة الجاهزة على هذا الجهاز', 'Group ready on this device');
  String get smartSuggestionTitle =>
      pick('اقتراح ميزان الذكي لصحتك ✨', 'Mizan Smart Healthy Suggestion ✨');
  String get smartSuggestionHealthyRange =>
      pick('نطاق الوزن الصحي لطولك', 'Healthy weight range');
  String get smartSuggestionTarget => pick('الهدف المقترح', 'Suggested goal');
  String get smartSuggestionPace => pick('السرعة الآمنة', 'Safe pace');
  String get smartSuggestionCalories =>
      pick('السعرات اليومية', 'Daily calories');
  String smartSuggestionWeeks(int weeks) => pick(
    'المدة المتوقعة: ~$weeks أسبوع',
    'Estimated time: ~$weeks weeks',
  );
  String get applySmartSuggestionBtn =>
      pick('تطبيق الاقتراح الذكي', 'Apply Smart Suggestion');
  String get customizeGoalHeader =>
      pick('هدفك المختار (يمكنك تعديله بحرية)', 'Your chosen goal (fully editable)');
  String get errorInvalidBodyMetrics => pick(
    'أدخل طولاً صحيحاً (120-230 سم) وعمراً صحيحاً (14-90 سنة).',
    'Enter a valid height (120–230 cm) and age (14–90 years).',
  );

  // Welcome Championship & Weight Loss Celebrations
  String get welcomeChampBadge => pick('مرحباً بك في التحدي 🏆', 'Welcome Aboard 🏆');
  String welcomeChampTitle(String groupName) => pick(
    'أهلاً بك في بطولة $groupName! 🎉',
    'Welcome to the $groupName Championship! 🎉',
  );
  String welcomeChampBody(String memberName, double targetKg, int dailyCals) =>
      pick(
        'منوّر يا $memberName! هدفك الصحي هو ${targetKg.toStringAsFixed(1)} كجم وميزانية سعراتك اليومية $dailyCals سعرة — بالتوفيق في التحدي 💪✨',
        'Great to have you, $memberName! Your target is ${targetKg.toStringAsFixed(1)} kg with a daily budget of $dailyCals kcal — crush the challenge! 💪✨',
      );
  String get welcomeChampStartBtn => pick('يلا نبدأ التحدي! 🚀', 'Let\'s Start! 🚀');

  String weightLossCelebrateTitle(double lostKg) => pick(
    'عاش يا بطل! خسيت ${lostKg.toStringAsFixed(1)} كجم! 🔥',
    'Awesome! You lost ${lostKg.toStringAsFixed(1)} kg! 🔥',
  );
  String weightLossCelebrateBody(double newWeightKg, int goalPercent) => pick(
    'وزنك الجديد ${newWeightKg.toStringAsFixed(1)} كجم ووصلت إلى $goalPercent% من هدفك — كل خطوة صغيرة تصنع فرقاً كبيراً! 💪',
    'Your new weight is ${newWeightKg.toStringAsFixed(1)} kg ($goalPercent% of goal) — every step counts, keep going! 💪',
  );
  String get weightLossCelebrateBtn => pick('استمر يا بطل! 💪', 'Keep Going! 💪');

  // Weight Progress Curve Chart
  String get weightChartTitle => pick('منحنى تطور الوزن', 'Weight Progress Curve');
  String get weightChartMeSubtitle =>
      pick('تقدم وزنك بمرور الزمن مقارنة بالهدف', 'Your weight curve over time vs goal');
  String get weightChartAllSubtitle =>
      pick('مقارنة منحنى الوزن لكل أبطال المجموعة', 'Compare weight curves across the championship');
  String get weightChartMeOnly => pick('وزني فقط', 'Me Only');
  String get weightChartWholeGroup => pick('كل البطولة', 'All Members');
  String get weightChartGoalLineLabel => pick('الهدف', 'Goal');
  String get weightChartYouTag => pick('أنت', 'You');
  String get weightChartNeedMoreLogs => pick(
    'سجّل وزنك القادم ليظهر منحنى تقدمك بمرور الزمن 📈',
    'Log your next weigh-in to see your progress curve grow 📈',
  );

  String get loginTitle => pick('دخول المجموعة الخاصة', 'Join your closed group');
  String get loginSubtitle => pick(
    'سجّل باسم المستخدم ورمز PIN محلي من 4 أرقام. كل البيانات تبقى على جهازك.',
    'Sign in with a local username and 4-digit PIN. Everything stays on this device.',
  );
  String get tabSignIn => pick('تسجيل الدخول', 'Sign in');
  String get tabCreate => pick('عضو جديد', 'New member');
  String get usernameLabel => pick('اسم المستخدم', 'Username');
  String get displayNameLabel => pick('الاسم الظاهر', 'Display name');
  String get pinLabel => pick('رمز PIN (4 أرقام)', '4-digit PIN');
  String get startWeightLabel => pick('الوزن الحالي (كجم)', 'Starting weight (kg)');
  String get targetWeightLabel => pick('الوزن المستهدف (كجم)', 'Target weight (kg)');
  String get avatarStyleLabel => pick('شكل الأيقونة', 'Avatar icon');
  String get avatarToneLabel => pick('اللون المميز', 'Accent color');
  String get signInBtn => pick('دخول المجموعة', 'Enter group');
  String get createBtn => pick('إنشاء ملف محلي', 'Create local profile');
  String get quickSwitchTitle => pick('أعضاء المجموعة المحليون', 'Local group members');
  String get quickSwitchHint => pick(
    'اضغط على أي عضو لتعبئة الاسم سريعاً (الرموز التجريبية ظاهرة للاختبار المحلي).',
    'Tap a member to prefill username. Demo PINs shown for local testing.',
  );
  String get quickSwitchRealHint => pick(
    'اضغط على اسمك لتعبئة اسم المستخدم ثم أدخل رمز الـ PIN السري الخاص بك.',
    'Tap your name to prefill username, then enter your private 4-digit PIN.',
  );
  String get joinLanBtn => pick(
    'انضمام لمجموعة على نفس الواي فاي (LAN)',
    'Join Group on Same Wi-Fi (LAN)',
  );
  String get joinLanTitle => pick('انضمام سريع على نفس الشبكة', 'Quick Join Over Local Wi-Fi');
  String get joinLanDesc => pick(
    'اطلب من المشرف تشغيل خادم LAN، ثم اكتب رقم الـ IP فقط (مثل 192.168.1.10) وسيتم سحب المجموعة فوراً.',
    'Ask the admin to start LAN Host, then enter just their IP (e.g. 192.168.1.10) to pull the group immediately.',
  );
  String get joinLanIpHint => pick('192.168.1.10', '192.168.1.10');
  String get joinLanSubmitBtn => pick('اتصال وسحب المجموعة', 'Connect & Pull Group');
  String get joinLanSuccessToast => pick(
    'تم الانضمام وسحب بيانات المجموعة بنجاح! اختر اسمك أو أنشئ حساباً جديداً.',
    'Connected and pulled group data! Sign in or create your profile.',
  );
  String get joinLanFailedToast => pick(
    'تعذر الاتصال بالـ IP — تأكد أن الجهازين على نفس الواي فاي وأن خادم LAN يعمل.',
    'Could not reach that IP — verify both phones are on the same Wi-Fi and LAN Host is running.',
  );

  String get errorFillFields =>
      pick('أدخل اسم المستخدم ورمز PIN من 4 أرقام.', 'Enter username and a 4-digit PIN.');
  String get errorInvalidCreds =>
      pick('اسم المستخدم أو رمز PIN غير صحيح.', 'Username or PIN did not match.');
  String get errorUsernameTaken =>
      pick('اسم المستخدم مسجل بالفعل في المجموعة.', 'That username already exists.');
  String get errorWeightGoal => pick(
    'يجب أن يكون الوزن المستهدف أقل من الوزن الحالي.',
    'Target weight must be lower than starting weight.',
  );
  String get errorInvalidWeights => pick(
    'أدخل أوزاناً صحيحة بين 30 و 300 كجم.',
    'Enter valid weights between 30 and 300 kg.',
  );
  String get exportJson => pick('نسخ JSON', 'Copy JSON');
  String get importJson => pick('استيراد JSON', 'Import JSON');
  String get backupCopied =>
      pick('تم نسخ النسخة الاحتياطية للحافظة.', 'Backup JSON copied to clipboard.');
  String get backupImported =>
      pick('تم دمج واستيراد بيانات المجموعة بنجاح.', 'Group backup merged & imported.');
  String get backupInvalid =>
      pick('تعذر قراءة ملف النسخة الاحتياطية.', 'Invalid backup JSON payload.');

  // Leaderboard
  String get monthlyLeaderLabel => pick('متصدر الشهر الحالي', 'Current monthly leader');
  String get monthlyPrizeNote => pick(
    '+1 يوم مجاني إضافي لصاحب المركز الأول نهاية الشهر',
    '+1 Bonus Free Day goes to #1 at month end',
  );
  String get rankByPoints => pick('بالنقاط', 'Points');
  String get rankByGoal => pick('بنسبة الهدف', 'Goal %');
  String get ptsUnit => pick('نقطة', 'pts');
  String get goalAchieved => pick('من الهدف', 'goal achieved');
  String get daysLeftSuffix => pick('يوم متبقٍ بالشهر', 'days left');
  String get groupLostTotal => pick('مجموع خسارة المجموعة', 'Group total lost');
  String get freeDaysPool => pick('الأيام المجانية المتبقية', 'Group free days left');
  String get gapToFirst => pick('الفارق عن الأول', 'Gap to #1');
  String get youAreFirst => pick('أنت في الصدارة!', 'You are #1!');
  String get badgesPopupTitle => pick('أوسمة العضو المكتسبة', 'Earned Badges');
  String get noBadgesYet => pick('لا توجد أوسمة مكتسبة بعد.', 'No badges earned yet.');

  // Tracker
  String get trackerTitle => pick('تتبع الوزن والأيام المجانية', 'Weight & Free Days Tracker');
  String get logWeightTitle => pick('تسجيل قياس وزن جديد', 'Log new weigh-in');
  String get logWeightBtn => pick('حفظ الوزن', 'Save weigh-in');
  String get optionalNoteHint =>
      pick('ملاحظة اختيارية (مثال: قياس الصباح)', 'Optional note (e.g. Morning weigh-in)');
  String get weightLoggedToast =>
      pick('تم تسجيل الوزن وتحديث النقاط.', 'Weight logged and points updated.');
  String get annualFreeDaysTitle => pick('رصيد الأيام المجانية السنوي', 'Annual Free Days');
  String get freeDaysRemainingLabel => pick('يوم متبقٍ', 'days left');
  String get useFreeDayBtn => pick('استخدام يوم فري واحد', 'Use 1 Free Day');
  String get freeDayUsedToast =>
      pick('تم تسجيل يوم مجاني بدون خصم نقاط.', '1 Free Day used with zero point penalty.');
  String get noFreeDaysLeft => pick('لا توجد أيام مجانية متبقية.', 'No free days remaining.');
  String get overCalorieDeductedLabel => pick('تجاوز سعرات', 'Over-cal days');
  String get manualUsedLabel => pick('استخدام يدوي', 'Manual used');
  String get shieldsAvailableLabel => pick('دروع الحماية', 'Shields');
  String get historyTitle => pick('السجل الأخير', 'Recent History');
  String get filterAll => pick('الكل', 'All');
  String get filterWeight => pick('وزن', 'Weight');
  String get filterMeals => pick('وجبات', 'Meals');
  String get filterExercise => pick('رياضة', 'Exercise');
  String get filterFreeDays => pick('أيام فري', 'Free Days');
  String get entryRemovedToast => pick('تم التراجع وحذف السجل.', 'Entry removed.');

  // Meals & Calorie Calculator
  String get kcalUnit => pick('سعرة', 'kcal');
  String get remainingToday => pick('المتبقي اليوم', 'Remaining today');
  String get overTargetBy => pick('تجاوزت الحد بـ', 'Over target by');
  String get consumedLabel => pick('المستهلك', 'Consumed');
  String get burnedLabel => pick('حرق الرياضة (+)', 'Exercise burned (+)');
  String get dailyTargetLabel => pick('الهدف اليومي', 'Daily target');
  String get adjustedTargetLabel => pick('الحد المعدّل', 'Adjusted limit');
  String get bmrLabel => pick('معدل الحرق الأساسي BMR', 'BMR');
  String get tdeeLabel => pick('سعرات الثبات TDEE', 'TDEE');
  String get calculatorTitle =>
      pick('حاسبة السعرات (Mifflin-St Jeor)', 'Calorie Calculator (Mifflin-St Jeor)');
  String get maleLabel => pick('ذكر', 'Male');
  String get femaleLabel => pick('أنثى', 'Female');
  String get heightLabel => pick('الطول (سم)', 'Height (cm)');
  String get ageLabel => pick('العمر', 'Age');
  String get activityLabel => pick('مستوى النشاط', 'Activity level');
  String get lossPaceLabel =>
      pick('سرعة نزول الوزن (عجز السعرات)', 'Weight-loss pace (daily deficit)');
  String get safetyWarningTitle =>
      pick('تنبيه صحي: الحد الأدنى الآمن للسعرات', 'Health Safety Floor Warning');
  String safetyWarningBody(int target, int safeMin, int bmr) => pick(
    'هدفك الحالي ($target سعرة/يوم) أقل من الحد الأدنى الآمن ($safeMin سعرة) أو أقل من معدل الحرق الأساسي BMR ($bmr سعرة). يُنصح باختيار وتيرة أهدأ.',
    'Your current target ($target kcal/day) is below the safe minimum ($safeMin kcal) or below your BMR ($bmr kcal). Consider a gentler deficit pace.',
  );
  String get overCalorieRiskWarning => pick(
    'تنبيه: تجاوزت سعراتك اليوم بدون رياضة! إذا انتهى اليوم بدون تسجيل تمرين سيُخصم 1 يوم فري تلقائياً.',
    'Warning: Over daily calories with no exercise! If the day ends without a workout, 1 Free Day will be auto-deducted.',
  );
  String get activateShieldBtn =>
      pick('تفعيل درع حماية السعرات اليوم 🛡️', 'Use Calorie Shield Today 🛡️');
  String get todayShieldedBadge => pick(
    'محمي بدرع السعرات اليوم 🛡️ — لن يُخصم يوم فري',
    'Protected by Calorie Shield today 🛡️ — Free Day safe',
  );
  String get shieldActivatedToast => pick(
    'تم تفعيل درع حماية السعرات لليوم بنجاح! 🛡️',
    'Calorie Shield activated for today! 🛡️',
  );
  String doubleBoostActiveBadge(String until) => pick(
    'بوست ×2 نشط حتى $until 🔥 (+20 نقطة لكل يوم التزام)',
    '×2 Boost active until $until 🔥 (+20 pts per compliant day)',
  );

  String activityName(ActivityLevel level) => switch (level) {
    ActivityLevel.sedentary => pick('خامل (×1.2)', 'Sedentary (×1.2)'),
    ActivityLevel.light => pick('خفيف (×1.375)', 'Light (×1.375)'),
    ActivityLevel.moderate => pick('متوسط (×1.55)', 'Moderate (×1.55)'),
    ActivityLevel.heavy => pick('عالي (×1.725)', 'Heavy (×1.725)'),
  };

  String paceTitle(WeightLossPace pace) => switch (pace) {
    WeightLossPace.maintain => pick('ثبات (0)', 'Maintain (0)'),
    WeightLossPace.slow => pick('هادئ (-250 · 0.25 كجم/أسبوع)', 'Slow (-250 · 0.25 kg/wk)'),
    WeightLossPace.moderate => pick('معتدل (-500 · 0.5 كجم/أسبوع)', 'Moderate (-500 · 0.5 kg/wk)'),
    WeightLossPace.fast => pick('سريع (-750 · 0.75 كجم/أسبوع)', 'Fast (-750 · 0.75 kg/wk)'),
    WeightLossPace.aggressive =>
      pick('مكثف (-1000 · 1 كجم/أسبوع)', 'Aggressive (-1000 · 1 kg/wk)'),
  };

  String get dailyChecklistTitle =>
      pick('قائمة الوجبات اليومية الثابتة (3-5 وجبات)', 'Daily Staple Meals Checklist (3–5)');
  String get dailyChecklistHint => pick(
    'ضغطة واحدة لخصم أو استرداد السعرات · تُصفَّر تلقائياً منتصف الليل',
    'One-tap deduct/refund · Auto-resets at midnight',
  );
  String get editDailyMealsBtn => pick('تعديل القائمة', 'Edit meals');
  String get manageDailyMealsTitle =>
      pick('تخصيص الوجبات اليومية (حتى 5)', 'Customize Daily Meals (up to 5)');
  String get addMealRowBtn => pick('إضافة وجبة', 'Add meal');
  String get saveBtn => pick('حفظ', 'Save');
  String get cancelBtn => pick('إلغاء', 'Cancel');
  String get mealsSavedToast =>
      pick('تم حفظ قائمة الوجبات اليومية.', 'Daily meal checklist saved.');

  String get quickMealTitle => pick('إضافة وجبة يدوية سريعة', 'Quick Manual Meal Entry');
  String get mealNameOptionalHint => pick('اسم الوجبة (اختياري)', 'Meal name (optional)');
  String get caloriesRequiredHint =>
      pick('السعرات الحرارية (مطلوب)', 'Calories (required)');
  String get saveToChecklistLabel =>
      pick('حفظ في القائمة اليومية الثابتة', 'Also save to daily checklist');
  String get logMealBtn => pick('تسجيل الوجبة', 'Log meal');
  String get customMealDefaultName => pick('وجبة مخصصة', 'Custom meal');

  String get logExerciseTitle => pick('تسجيل تمرين / حرق سعرات', 'Log Exercise Burn');
  String get burnedCaloriesHint =>
      pick('السعرات المحروقة (تُضاف للمتبقي)', 'Burned kcal (added back to remaining)');
  String get workoutNoteHint =>
      pick('نوع التمرين (اختياري، مثال: مشي 45 د)', 'Workout note (optional, e.g. 45m walk)');
  String get logExerciseBtn => pick('إضافة الحرق', 'Add burn');
  String get exerciseLoggedToast => pick(
    'تمت إضافة سعرات التمرين لرصيدك اليومي وتحديث إنجازاتك الرياضية!',
    'Workout logged! Burned calories added & workout achievements updated.',
  );

  String get recipesTitle =>
      pick('مكتبة الوصفات المصرية الصحية (46 وصفة محلية)', 'Offline Egyptian Healthy Recipes (46)');
  String get searchRecipesHint => pick('ابحث في الوصفات المصرية...', 'Search Egyptian recipes...');
  String get logRecipeBtn => pick('تسجيل كوجبة اليوم', 'Log as today\'s meal');
  String get ingredientsTitle => pick('المكونات', 'Ingredients');
  String get stepsTitle => pick('طريقة التحضير', 'Preparation steps');
  String get proteinShort => pick('بروتين', 'Protein');
  String get carbsShort => pick('كارب', 'Carbs');
  String get fatShort => pick('دهون', 'Fat');

  String recipeCategoryLabel(RecipeCategoryId id) => switch (id) {
    RecipeCategoryId.poultry => pick('دواجن', 'Poultry'),
    RecipeCategoryId.meat => pick('لحوم', 'Meat'),
    RecipeCategoryId.seafood => pick('أسماك', 'Seafood'),
    RecipeCategoryId.egyptianVeg => pick('خضار مصري', 'Egyptian Veg'),
    RecipeCategoryId.carbs => pick('نشويات صحية', 'Healthy Carbs'),
    RecipeCategoryId.eggsSalads => pick('بيض وسلطات', 'Eggs & Salads'),
    RecipeCategoryId.dessertsDrinks => pick('حلويات ومشروبات', 'Desserts & Drinks'),
    RecipeCategoryId.quickEgyptian => pick('سريعة ومصرية', 'Quick Egyptian'),
  };

  // Points Rules Modal (Positive Rewards System — No Violations!)
  String get pointsInfoTitle =>
      pick('كيف يعمل نظام النقاط والمكافآت؟', 'How Points & Achievement Rewards Work');
  String get ruleGoalTitle => pick('تحقيق هدف الوزن', 'Weight Goal Progress');
  String get ruleGoalDesc => pick(
    '+50 نقطة مقابل كل 1% يتم تحقيقه من هدف فقدان الوزن.',
    '+50 pts for every 1% of your weight-loss goal achieved.',
  );
  String get ruleCalorieTitle => pick('الالتزام بالسعرات اليومية', 'Daily Calorie Discipline');
  String get ruleCalorieDesc => pick(
    '+10 نقاط عن كل يوم التزام بالسعرات (تتضاعف إلى +20 نقطة خلال بوست الفئة الذهبية 🔥).',
    '+10 pts per compliant day (doubles to +20 pts during a Gold 7-day boost 🔥).',
  );
  String get ruleRewardsTierTitle =>
      pick('مكافآت الإنجازات المتصاعدة حسب الندرة', 'Escalating Achievement Rewards');
  String get ruleRewardsTierDesc => pick(
    'برونزي +50 · فضي +150 + درع حماية 🛡️ · ذهبي +400 + 1 فري + بوست ×2 🔥 · أبطال +800 + 2 فري + هالة ولقب خاص 👑.',
    'Bronze +50 · Silver +150 + Shield 🛡️ · Gold +400 +1 Free + ×2 Boost 🔥 · Champions +800 +2 Free + Aura & Title 👑.',
  );
  String get ruleOverCalFreeTitle =>
      pick('تجاوز السعرات بدون رياضة', 'Over-Calorie Day Without Exercise');
  String get ruleOverCalFreeDesc => pick(
    'إذا انتهى اليوم وتجاوزت سعراتك بدون تسجيل تمرين رياضي (وبدون يوم فري أو درع حماية 🛡️)، يُخصم يوم فري واحد تلقائياً.',
    'If a day ends over daily calories with zero exercise (and no Free Day or Shield 🛡️), 1 Free Day is auto-deducted.',
  );
  String get ruleMonthlyTitle => pick('مكافأة بطل الشهر', 'Monthly Champion Bonus');
  String get ruleMonthlyDesc => pick(
    '+1 يوم مجاني إضافي لصاحب المركز الأول نهاية الشهر مع نقل تاج بطل الشهر حصرياً.',
    '+1 bonus Free Day for #1 at month end with exclusive Monthly Champion crown transfer.',
  );
  String get yourBreakdownTitle => pick('تفاصيل نقاطك الحالية', 'Your Current Points Breakdown');
  String get goalPtsLabel => pick('نقاط الهدف', 'Goal points');
  String get caloriePtsLabel => pick('أيام الالتزام', 'Calorie days');
  String get rewardPtsLabel => pick('مكافآت الإنجازات 🎁', 'Achievement rewards 🎁');
  String get adminAdjLabel => pick('تعديل المشرف', 'Admin adj.');
  String get netPtsLabel => pick('صافي النقاط', 'Net points');

  // Trophies, Workout Achievements & Escalating Rewards
  String get trophiesTitle => pick('الإنجازات والمكافآت', 'Achievements & Rewards');
  String get trophiesSubtitle => pick(
    '26 إنجازاً (تشمل 11 إنجازاً رياضياً) · مكافآت أكبر كلما كان الإنجاز أندر!',
    '26 achievements (11 workout milestones) · bigger rewards for rarer tiers!',
  );
  String get exclusiveSectionTitle =>
      pick('الألقاب الحصرية (حامل واحد فقط)', 'Exclusive Titles (Strictly 1 Holder)');
  String get exclusiveTag => pick('حصري · 1 فقط', 'Exclusive · 1 Only');
  String get noHolderYet => pick('لا يوجد حامل حالياً', 'Unclaimed');
  String get awardMonthlyBtn =>
      pick('تتويج بطل الشهر الآن (+1 فري)', 'Crown Monthly Champion (+1 Free Day)');
  String get cycleAwardedToast => pick(
    'تم تتويج بطل الشهر ونقل التاج حصرياً (+1 يوم فري).',
    'Monthly Champion crowned & transferred (+1 Free Day).',
  );
  String get awardLegendTitle =>
      pick('منح لقب أسطورة العام (للمشرف)', 'Assign Annual Legend (Admin)');
  String get legendAwardedToast =>
      pick('تم نقل لقب أسطورة العام بنجاح.', 'Annual Legend title transferred.');
  String get awardHistoryTitle => pick('سجل أبطال الشهور السابقة', 'Monthly Champion History');

  String get filterWorkouts => pick('التمارين 🏋️', 'Workouts 🏋️');
  String get rewardsWalletTitle => pick('محفظة القوى والمكافآت 🎁', 'Your Rewards & Power-Ups 🎁');
  String get claimRewardBtn => pick('استلام المكافأة 🎁', 'Claim Reward 🎁');
  String get rewardClaimedBadge => pick('تم استلام المكافأة ✓', 'Reward Claimed ✓');
  String get customTitleLabel => pick('لقبك الخاص في الترتيب 🏷️', 'Your Custom Champion Title 🏷️');
  String get customTitleHint => pick('مثال: الوحش · الكابتن · الأسطورة', 'e.g. The Beast · Captain');
  String get customTitleSavedToast =>
      pick('تم حفظ لقبك الخاص وسيظهر في لوحة الترتيب!', 'Custom title saved to the Leaderboard!');

  String tierRewardSummary(BadgeTier tier) => switch (tier) {
    BadgeTier.bronze => pick('+50 نقطة', '+50 pts'),
    BadgeTier.silver => pick('+150 نقطة + 🛡️ درع حماية', '+150 pts + 🛡️ Shield'),
    BadgeTier.gold => pick('+400 نقطة + 1 فري + 🔥 بوست ×2', '+400 pts +1 Free + 🔥 ×2 Boost'),
    BadgeTier.champion =>
      pick('+800 نقطة + 2 فري + ✨ هالة ولقب خاص', '+800 pts +2 Free + ✨ Aura & Title'),
  };

  String tierLabel(BadgeTier tier) => switch (tier) {
    BadgeTier.champion => pick('الأبطال', 'Champions'),
    BadgeTier.gold => pick('ذهبي', 'Gold'),
    BadgeTier.silver => pick('فضي', 'Silver'),
    BadgeTier.bronze => pick('برونزي', 'Bronze'),
  };

  ({String name, String desc}) trophyCopy(TrophyId id) => switch (id) {
    // Champions
    TrophyId.monthlyChampion => (
      name: pick('بطل الشهر', 'Monthly Champion'),
      desc: pick(
        'تاج حصري لعضو واحد فقط؛ يُسحب تلقائياً من البطل السابق عند تتويج بطل جديد.',
        'Exclusive single-holder crown; auto-revoked from previous holder on new win.',
      ),
    ),
    TrophyId.recordHolder => (
      name: pick('صاحب الرقم القياسي', 'Record Holder'),
      desc: pick(
        'وسام حصري لصاحب أكبر عدد من مرات الفوز ببطل الشهر (monthlyWinsCount).',
        'Exclusive badge for the highest monthlyWinsCount in the group.',
      ),
    ),
    TrophyId.annualLegend => (
      name: pick('أسطورة العام', 'Annual Legend'),
      desc: pick(
        'أعلى لقب حصري يمنحه مشرف المجموعة لأكثر الأعضاء إلهاماً.',
        'Highest exclusive title awarded by the Group Admin.',
      ),
    ),
    TrophyId.perfectFinish => (
      name: pick('الوصول المثالي', 'Perfect Finish'),
      desc: pick('تحقيق 100% من هدف فقدان الوزن بالكامل.', 'Achieve 100% of your target weight-loss goal.'),
    ),
    TrophyId.streak90 => (
      name: pick('انضباط 90 يوماً', '90-Day Discipline'),
      desc: pick('الاستمرار في التسجيل والتتبع لمدة 90 يوماً.', 'Maintain consistent tracking for 90 days.'),
    ),
    TrophyId.ironAthlete50 => (
      name: pick('الرياضي الحديدي (50 تمريناً)', 'Iron Athlete (50 Workouts)'),
      desc: pick('إتمام 50 جلسة تمرين رياضي مسجّلة في ميزان.', 'Complete 50 logged workout sessions.'),
    ),
    TrophyId.infernoBurn25k => (
      name: pick('إعصار الـ 25,000 سعرة', 'Inferno 25,000 kcal Burn'),
      desc: pick('حرق 25,000 سعرة حرارية إجمالاً بالتمارين الرياضية.', 'Burn 25,000 total kcal via workouts.'),
    ),

    // Gold
    TrophyId.goalCrusher => (
      name: pick('نصف الطريق (50%)', 'Halfway Crusher'),
      desc: pick('تحقيق 50% على الأقل من هدف فقدان الوزن.', 'Reach at least 50% of your weight-loss goal.'),
    ),
    TrophyId.streak30 => (
      name: pick('التزام 30 يوماً', '30-Day Streak'),
      desc: pick('30 يوماً من التسجيل المنتظم.', '30 days of consistent logging.'),
    ),
    TrophyId.cleanMonth => (
      name: pick('شهر مثالي بالسعرات', 'Perfect Calorie Month'),
      desc: pick('30 يوماً من الالتزام بصافي السعرات اليومية.', '30 days staying within your daily calorie target.'),
    ),
    TrophyId.freeSpirit => (
      name: pick('رصيد قوي', 'Free Spirit'),
      desc: pick('الحفاظ على 25 يوماً مجانياً أو أكثر في رصيدك.', 'Keep 25 or more annual free days intact.'),
    ),
    TrophyId.centuryClub => (
      name: pick('نادي الألف نقطة', '1000-Point Club'),
      desc: pick('جمع 1000 نقطة تقدم أو أكثر.', 'Earn 1,000+ progress points.'),
    ),
    TrophyId.workoutMachine25 => (
      name: pick('ماكينة التمرين (25 تمريناً)', 'Workout Machine (25)'),
      desc: pick('إتمام 25 جلسة تمرين رياضي بنجاح.', 'Complete 25 workout sessions.'),
    ),
    TrophyId.burnTitan10k => (
      name: pick('عملاق الـ 10,000 سعرة', '10,000 kcal Burn Titan'),
      desc: pick('حرق 10,000 سعرة حرارية إجمالاً بالرياضة.', 'Burn 10,000 total kcal through exercise.'),
    ),
    TrophyId.beastSession600 => (
      name: pick('جلسة وحش (600+ سعرة)', 'Beast Session (600+ kcal)'),
      desc: pick('حرق 600 سعرة أو أكثر في جلسة تمرين واحدة!', 'Burn 600+ kcal in a single workout session!'),
    ),

    // Silver
    TrophyId.streak14 => (
      name: pick('أسبوعان متواصلان', '14-Day Streak'),
      desc: pick('14 يوماً من التتبع المنتظم.', '14 days of consistent logging.'),
    ),
    TrophyId.goal5 => (
      name: pick('أول 5% من الهدف', 'First 5% Goal'),
      desc: pick('تحقيق 5% من هدف فقدان الوزن.', 'Reach 5% of your weight-loss goal.'),
    ),
    TrophyId.ironWill => (
      name: pick('إرادة حديدية (7 أيام سعرات)', 'Iron Will (7 Calorie Days)'),
      desc: pick('الالتزام بالسعرات اليومية لمدة 7 أيام.', 'Stay within your daily calorie target for 7 days.'),
    ),
    TrophyId.workoutWarrior10 => (
      name: pick('محارب التمرين (10 تمارين)', 'Workout Warrior (10)'),
      desc: pick('إتمام 10 جلسات تمرين رياضي.', 'Complete 10 logged workouts.'),
    ),
    TrophyId.burnMaster2500 => (
      name: pick('نادي الـ 2,500 سعرة حرق', '2,500 kcal Burn Club'),
      desc: pick('حرق 2,500 سعرة حرارية إجمالاً بالتمارين.', 'Burn 2,500 total kcal through exercise.'),
    ),
    TrophyId.workoutDays5 => (
      name: pick('5 أيام نشاط رياضي', '5 Active Workout Days'),
      desc: pick('التمرين في 5 أيام مختلفة.', 'Exercise on 5 distinct days.'),
    ),

    // Bronze
    TrophyId.firstDrop => (
      name: pick('أول كيلو مفقود', 'First Drop'),
      desc: pick('خسارة أول 1.0 كجم من وزن البداية.', 'Lose your first 1.0 kg from starting weight.'),
    ),
    TrophyId.streak3 => (
      name: pick('بداية ثابتة (3 أيام)', '3-Day Kickoff'),
      desc: pick('3 أيام من التسجيل النشط.', '3 days of active logging.'),
    ),
    TrophyId.workoutStarter => (
      name: pick('بداية رياضية (3 تمارين)', 'Workout Starter (3)'),
      desc: pick('تسجيل أول 3 تمارين رياضية لك.', 'Log your first 3 workouts.'),
    ),
    TrophyId.calorieBurner500 => (
      name: pick('محرقة 500 سعرة', '500 kcal Burner'),
      desc: pick('حرق أول 500 سعرة بالتمارين الرياضية.', 'Burn your first 500 kcal through exercise.'),
    ),
    TrophyId.singleSession300 => (
      name: pick('تمرينة قوية (300+ سعرة)', 'Power Session (300+ kcal)'),
      desc: pick('حرق 300 سعرة أو أكثر في تمرينة واحدة.', 'Burn 300+ kcal in a single workout.'),
    ),
  };

  // Admin & Real Group Setup
  String get adminBadge => pick('مشرف المجموعة', 'Group Admin');
  String get adminEditTitle => pick('تعديل بيانات العضو (مشرف)', 'Admin Edit Member');
  String get adminEditSubtitle => pick(
    'تعديل مباشر للاسم، PIN، الوزن، النقاط، الأيام الفري والألقاب الحصرية.',
    'Directly edit name, PIN, weight, points, free days, and exclusive titles.',
  );
  String get adminWeightField => pick('الوزن الحالي (كجم)', 'Current weight (kg)');
  String get adminPointsField => pick('صافي النقاط', 'Net points');
  String get adminFreeDaysField => pick('الأيام المجانية المتبقية', 'Free days remaining');
  String get adminWinsCountField =>
      pick('عدد مرات الفوز ببطل الشهر (monthlyWinsCount)', 'Monthly Champion wins count');
  String get adminMakeChampion => pick(
    'تعيين كبطل الشهر الحصري (يسحب التاج من البطل السابق)',
    'Set as exclusive Monthly Champion (auto-revokes previous)',
  );
  String get adminMakeLegend =>
      pick('تعيين كأسطورة العام الحصري', 'Set as exclusive Annual Legend');
  String get adminSavedToast =>
      pick('تم حفظ تعديلات المشرف وتحديث الألقاب.', 'Admin changes saved and titles updated.');
  String get deleteMemberBtn => pick('حذف هذا العضو نهائياً', 'Delete member permanently');
  String get deleteMemberConfirmTitle => pick('تأكيد حذف العضو', 'Confirm Delete Member');
  String deleteMemberConfirmBody(String name) => pick(
    'هل أنت متأكد من حذف "$name" وكل سجلاته من المجموعة؟ لا يمكن التراجع عن هذه الخطوة.',
    'Are you sure you want to permanently remove "$name" and all their logs from this group?',
  );
  String get memberDeletedToast =>
      pick('تم حذف العضو وتحديث الترتيب والألقاب.', 'Member removed and titles recalculated.');
  String get cannotDeleteAdminHint => pick(
    'لا يمكن حذف مشرف المجموعة الوحيد. يمكنك تعديل اسمه ورمزه من الأعلى.',
    'The sole Group Admin cannot be deleted. You can edit their name & PIN above.',
  );
  String get startRealGroupBtn => pick(
    'مسح الحسابات التجريبية والبدء بمجموعة حقيقية',
    'Clear Demo Accounts & Start Real Group',
  );
  String get startRealGroupTitle => pick('إعداد مجموعتك الحقيقية', 'Set Up Your Real Group');
  String get startRealGroupDesc => pick(
    'سيتم حذف كل الحسابات التجريبية وإنشاء حسابك الحقيقي كمشرف للمجموعة.',
    'This clears all seeded demo accounts and sets up your real account as the sole Group Admin.',
  );
  String get groupNameLabel => pick('اسم المجموعة', 'Group name');
  String get realGroupCreatedToast => pick(
    'تم مسح الحسابات التجريبية وإنشاء مجموعتك الحقيقية!',
    'Demo accounts cleared! Your real group is ready.',
  );

  // Monthly Weigh-In Reminder
  String get weighInReminderTitle => pick('ميعاد الوزن الشهري', 'Monthly Weigh-In Schedule');
  String get weighInDueTodayTitle =>
      pick('اليوم ميعاد الوزن الشهري!', 'Monthly Weigh-In Day is Today!');
  String get weighInOverdueTitle =>
      pick('تنبيه: فات ميعاد الوزن الشهري!', 'Reminder: Monthly Weigh-In Due!');
  String get weighInDoneTitle =>
      pick('تم تسجيل وزن الشهر بنجاح ✓', 'Monthly Weigh-In Completed ✓');
  String weighInCountdownText(int days, int dayOfMonth) => pick(
    'متبقي $days يوم على ميعاد الوزن الشهري (يوم $dayOfMonth من كل شهر)',
    '$days days left until monthly weigh-in (day $dayOfMonth of each month)',
  );
  String weighInDueBody(int dayOfMonth) => pick(
    'حان موعد قياس الوزن الشهري المحدد يوم $dayOfMonth من الشهر. سجّل وزنك الآن لتحديث نقاطك وترتيب المجموعة!',
    'Your group\'s monthly weigh-in (day $dayOfMonth) is due. Log your weight now to update points and standings!',
  );
  String get weighInNowBtn => pick('سجّل وزنك الآن', 'Log Weight Now');
  String get weighInLaterBtn => pick('تذكيري لاحقاً', 'Remind me later');
  String get weighInDaySettingLabel =>
      pick('يوم الوزن الشهري (للمشرف)', 'Monthly weigh-in day (Admin)');
  String weighInDayBadge(int day) => pick('يوم $day شهرياً', 'Day $day / mo');
  String get weighInDaySavedToast =>
      pick('تم تحديث ميعاد الوزن الشهري للمجموعة.', 'Monthly weigh-in day updated for the group.');

  // LAN Sync
  String get lanSynced => pick('متزامن محلياً', 'LAN Synced');
  String get lanOffline => pick('بدون اتصال · محفوظ محلياً', 'Offline · Queued locally');
  String get lanSyncing => pick('جارٍ المزامنة...', 'Syncing...');
  String get lanSheetTitle =>
      pick('مزامنة الشبكة المحلية (LAN فقط)', 'Local LAN Sync & Offline Queue');
  String get lanSheetSubtitle => pick(
    'تُحفظ كل التغييرات محلياً وتُدمج تلقائياً بين أجهزة المجموعة على نفس الواي فاي. لا يوجد أي اتصال بالإنترنت الخارجي.',
    'All changes save locally and auto-merge across phones on the same Wi-Fi. External internet URLs are blocked.',
  );
  String get lanPendingLabel => pick('تغييرات معلقة محلياً', 'Queued offline ops');
  String get lanLastSyncedLabel => pick('آخر مزامنة', 'Last synced');
  String get lanNeverSynced => pick('لم تتم بعد', 'Never');
  String get lanEmptyQueue => pick(
    'لا توجد تغييرات معلقة. كل البيانات محفوظة ومتزامنة.',
    'No pending changes. Everything is saved and synced.',
  );
  String get lanSyncNowBtn => pick('مزامنة الآن', 'Sync now');
  String get lanSimulateOfflineBtn => pick('تجربة وضع بدون اتصال', 'Simulate offline');
  String get lanReconnectBtn => pick('إعادة الاتصال والمزامنة', 'Reconnect & auto-sync');
  String get lanEndpointLabel =>
      pick('رقم IP أو رابط خادم LAN المحلي', 'Local LAN IP or Server URL');
  String get lanEndpointHint => pick(
    'يكفي كتابة رقم الـ IP فقط مثل 192.168.1.10 (يُرفض أي رابط إنترنت خارجي)',
    'Just enter the short IP like 192.168.1.10 (external URLs are rejected)',
  );
  String get lanHostServerTitle =>
      pick('استضافة خادم مزامنة LAN على هذا الجهاز', 'Host Local LAN Sync Server');
  String get lanHostStartBtn =>
      pick('تشغيل خادم LAN (منفذ 8787)', 'Start LAN Host (Port 8787)');
  String get lanHostStopBtn => pick('إيقاف خادم LAN', 'Stop LAN Host');
  String get lanExternalBlockedToast => pick(
    'ممنوع! يُسمح فقط بعناوين الشبكة المحلية الخاصة (LAN).',
    'Blocked! Only private LAN addresses (192.168.x / 10.x / localhost) are allowed.',
  );
  String get lanSyncedToast =>
      pick('تمت مزامنة ودمج البيانات بنجاح.', 'Queued offline changes synced & merged.');
  String get lanQueuedToast =>
      pick('محفوظ محلياً · سيُزامَن عند عودة الشبكة', 'Saved offline · queued for LAN sync');
}
