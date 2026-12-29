import 'package:flutter/material.dart';

import '../../../domain/models/enums.dart';
import '../theme/mizan_theme.dart';

enum ScreenHelpTopic {
  login,
  leaderboard,
  tracker,
  meals,
  trophies;

  static ScreenHelpTopic fromTab(ScreenTab tab) => switch (tab) {
    ScreenTab.leaderboard => ScreenHelpTopic.leaderboard,
    ScreenTab.tracker => ScreenHelpTopic.tracker,
    ScreenTab.meals => ScreenHelpTopic.meals,
    ScreenTab.trophies => ScreenHelpTopic.trophies,
  };
}

class _HelpItem {
  const _HelpItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String body;
}

class ScreenHelpModal extends StatelessWidget {
  const ScreenHelpModal({
    super.key,
    required this.topic,
    required this.locale,
  });

  final ScreenHelpTopic topic;
  final AppLocale locale;

  static Future<void> show(
    BuildContext context, {
    required ScreenHelpTopic topic,
    required AppLocale locale,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ScreenHelpModal(topic: topic, locale: locale),
    );
  }

  ({String title, String subtitle, List<_HelpItem> items}) _content() {
    final ar = locale == AppLocale.ar;
    String t(String a, String e) => ar ? a : e;

    return switch (topic) {
      ScreenHelpTopic.login => (
        title: t('دليل شاشة البداية', 'Welcome Screen Guide'),
        subtitle: t(
          '3 خيارات بسيطة فقط للبدء مع أصحابك بدون إنترنت وبدون أي أذونات.',
          'Just 3 simple choices to start offline with friends.',
        ),
        items: [
          _HelpItem(
            icon: Icons.lock_open_rounded,
            color: MizanColors.emeraldLight,
            title: t('تسجيل الدخول', 'Sign In'),
            body: t(
              'لو عندك حساب في المجموعة بالفعل، اضغط هنا واختر اسمك ثم أدخل رمز الـ PIN السري (4 أرقام).',
              'Already in the group? Tap Sign In, pick your name, and enter your 4-digit PIN.',
            ),
          ),
          _HelpItem(
            icon: Icons.group_add_rounded,
            color: MizanColors.sky,
            title: t('دخول مجموعة', 'Join a Group'),
            body: t(
              'انضم لمجموعة أصحابك (أو اسحبها على نفس الواي فاي)، وأدخل طولك ووزنك وعمرك ليقترح لك ميزان هدفاً صحياً وسعراتك اليومية تلقائياً.',
              'Join your group (or pull it over local Wi-Fi) and enter height, weight, and age for a smart healthy goal suggestion.',
            ),
          ),
          _HelpItem(
            icon: Icons.add_circle_outline_rounded,
            color: MizanColors.goldLight,
            title: t('إنشاء مجموعة جديدة', 'Create New Group'),
            body: t(
              'ابدأ مجموعة جديدة كمشرف للمجموعة، اختر اسمها ويوم الوزن الشهري، ثم أضف بياناتك وهدفك.',
              'Start a brand-new group as Group Admin, set the group name and monthly weigh-in day, and configure your goal.',
            ),
          ),
          _HelpItem(
            icon: Icons.share_rounded,
            color: MizanColors.sky,
            title: t('أيقونة المشاركة في الأعلى 🌍', 'Top Share & Sync Icon 🌍'),
            body: t(
              'انسخ رسالة تحديث المجموعة وابعتها على واتساب لصاحبك في أي بلد أو على ماك/أيفون، ولصق تحديثه لدمج البيانات تلقائياً.',
              'Copy a shareable sync message for WhatsApp/Telegram to merge with friends abroad or on Mac/iPhone.',
            ),
          ),
        ],
      ),
      ScreenHelpTopic.leaderboard => (
        title: t('دليل شاشة الترتيب', 'Leaderboard Guide'),
        subtitle: t(
          'هنا تتابع ترتيب أصحابك، النقاط، الأوسمة، وميعاد الوزن الشهري.',
          'Track group standings, points, badges, and monthly weigh-in reminders.',
        ),
        items: [
          _HelpItem(
            icon: Icons.notifications_active_rounded,
            color: MizanColors.rose,
            title: t('كارت ميعاد الوزن الشهري', 'Monthly Weigh-In Card'),
            body: t(
              'يذكّرك بالعد التنازلي ليوم الوزن الشهري. المشرف فقط يقدر يغير يوم الوزن (من 1 إلى 28) للجميع.',
              'Counts down to monthly weigh-in day and alerts you when due. Only the Admin can change the day.',
            ),
          ),
          _HelpItem(
            icon: Icons.workspace_premium_rounded,
            color: MizanColors.goldLight,
            title: t('متصدر الشهر والتاج الحصري', 'Monthly Leader & Crown'),
            body: t(
              'يعرض صاحب المركز الأول حالياً. الفائز بنهاية الشهر يحصل على +1 يوم فري وتاج بطل الشهر الحصري.',
              'Highlights current #1. At month end, #1 receives +1 Free Day and the exclusive Monthly Champion crown.',
            ),
          ),
          _HelpItem(
            icon: Icons.military_tech_rounded,
            color: MizanColors.championPurple,
            title: t('الأوسمة واللقب الخاص', 'Badges & Custom Title'),
            body: t(
              'الأيقونات أسفل كل عضو هي إنجازاته المكتسبة — اضغط عليها لعرض التفاصيل. الأبطال يظهر لهم إطار لامع ولقب خاص.',
              'Icons under each member show earned achievements (tap to inspect). Champions get a glowing aura & custom title.',
            ),
          ),
          _HelpItem(
            icon: Icons.edit_note_rounded,
            color: MizanColors.emeraldLight,
            title: t('تعديل وحذف الأعضاء (للمشرف)', 'Edit & Delete Members (Admin)'),
            body: t(
              'تظهر أيقونة التعديل للمشرف فقط لتعديل بيانات أي عضو أو رمزه أو حذفه من المجموعة.',
              'Only the Group Admin sees the edit icon to adjust member stats, PINs, titles, or remove members.',
            ),
          ),
          _HelpItem(
            icon: Icons.wifi_rounded,
            color: MizanColors.sky,
            title: t('زر الواي فاي في الأعلى (LAN)', 'Top Wi-Fi Sync Pill'),
            body: t(
              'يفتح نافذة مزامنة الشبكة المحلية لتشغيل خادم LAN أو توحيد السجلات بين موبايلات المجموعة بدون إنترنت.',
              'Opens Local LAN Sync to host a Wi-Fi server or merge logs across phones offline.',
            ),
          ),
        ],
      ),
      ScreenHelpTopic.tracker => (
        title: t('دليل شاشة التتبع', 'Tracker Screen Guide'),
        subtitle: t(
          'هنا تسجّل وزنك وتتابع رصيد أيامك المجانية السنوية وسجلاتك الأخيرة.',
          'Log weigh-ins, manage your 30 annual free days, and review recent logs.',
        ),
        items: [
          _HelpItem(
            icon: Icons.scale_rounded,
            color: MizanColors.emeraldLight,
            title: t('تسجيل الوزن والاحتفال بالإنجاز 🎉', 'Log Weight & Celebration 🎉'),
            body: t(
              'استخدم + و - لضبط وزنك واضغط «حفظ الوزن». كل 1% تقتربه من هدفك يمنحك +50 نقطة، وعند أي نزول في الوزن يظهر احتفال تشجيعي تلقائياً!',
              'Adjust weight with +/- and save. Every 1% of your goal awards +50 pts, and any weight drop triggers a celebration!',
            ),
          ),
          _HelpItem(
            icon: Icons.show_chart_rounded,
            color: MizanColors.teal,
            title: t('منحنى تطور الوزن (وزني / كل البطولة)', 'Weight Progress Curve'),
            body: t(
              'يرسم كرف تقدم وزنك بمرور الزمن مقارنة بخط هدفك، وتقدر تبدّل بين «وزني فقط» أو «كل البطولة» لمقارنة تقدمك مع أصحابك.',
              'Plots your weight curve over time against your target line, with a toggle between "Me Only" and "All Members".',
            ),
          ),
          _HelpItem(
            icon: Icons.pie_chart_rounded,
            color: MizanColors.goldLight,
            title: t('دائرة الأيام المجانية (30 يوم)', 'Annual Free Days Gauge'),
            body: t(
              'تبدأ بـ 30 يوماً مجانياً في السنة وتزيد بمكافآت الإنجازات والفوز. اضغط «استخدام يوم فري» لو يومك مفتوح بدون خصم نقاط.',
              'Starts at 30 days/year plus rewards. Tap "Use 1 Free Day" on a planned cheat day with zero penalty.',
            ),
          ),
          _HelpItem(
            icon: Icons.shield_rounded,
            color: MizanColors.sky,
            title: t('تجاوز السعرات ودروع الحماية 🛡️', 'Over-Calorie Days & Shields'),
            body: t(
              'لو انتهى يوم بسعرات أعلى من هدفك بدون رياضة (وبدون يوم فري أو درع حماية 🛡️)، يُخصم يوم فري واحد تلقائياً.',
              'Finishing a day over calories with zero exercise deducts 1 Free Day unless protected by a Free Day or Shield 🛡️.',
            ),
          ),
          _HelpItem(
            icon: Icons.undo_rounded,
            color: MizanColors.textSecondary,
            title: t('السجل الأخير والتراجع', 'Recent History & Undo'),
            body: t(
              'تقدر تفلتر سجلاتك (وزن، وجبات، رياضة، أيام فري) وتضغط سهم التراجع لحذف أي إدخال سجلته بالخطأ.',
              'Filter past entries by type and tap Undo to remove any accidental log entry.',
            ),
          ),
        ],
      ),
      ScreenHelpTopic.meals => (
        title: t('دليل شاشة الوجبات والسعرات', 'Meals & Calories Guide'),
        subtitle: t(
          'هنا تحسب سعراتك اليومية، تسجّل وجباتك وتمارينك، وتتصفح الوصفات المصرية.',
          'Calculate daily calories, check off staple meals, log workouts, and browse 46 recipes.',
        ),
        items: [
          _HelpItem(
            icon: Icons.local_fire_department_rounded,
            color: MizanColors.emeraldLight,
            title: t('السعرات المتبقية وحرق الرياضة', 'Remaining Calories & Workouts'),
            body: t(
              'يعرض كم سعرة متبقية لك اليوم. أي تمرين رياضي تسجّله يُضاف مباشرة لرصيدك ويحميك من خصم اليوم الفري.',
              'Shows your remaining daily budget. Burned workout calories are added right back to your daily limit.',
            ),
          ),
          _HelpItem(
            icon: Icons.calculate_rounded,
            color: MizanColors.sky,
            title: t('حاسبة السعرات (Mifflin-St Jeor)', 'Mifflin-St Jeor Calculator'),
            body: t(
              'احسب حرقك الأساسي (BMR) وثباتك (TDEE) واختر سرعة النزول. يظهر تنبيه صحي لو الهدف نزل تحت الحد الآمن.',
              'Computes BMR, TDEE, and deficit pace (0 to -1000 kcal/day) with health safety floor warnings.',
            ),
          ),
          _HelpItem(
            icon: Icons.checklist_rounded,
            color: MizanColors.goldLight,
            title: t('الوجبات اليومية الثابتة (3–5)', 'Daily Staple Meals Checklist'),
            body: t(
              'ضغطة واحدة على الوجبة تخصم سعراتها، وإلغاء العلامة يرجّعها، وتتصفّر تلقائياً الساعة 12 منتصف الليل.',
              'One tap deducts or refunds meal calories and resets automatically at midnight.',
            ),
          ),
          _HelpItem(
            icon: Icons.restaurant_menu_rounded,
            color: MizanColors.teal,
            title: t('الإدخال اليدوي والـ 46 وصفة مصرية', 'Quick Entry & 46 Egyptian Recipes'),
            body: t(
              'أضف أي وجبة بسعراتها فقط (الاسم اختياري)، أو ابحث في 46 وصفة مصرية صحية بالكامل بدون إنترنت واضغط + لتسجيلها.',
              'Log custom calories (name optional) or search 46 offline Egyptian healthy recipes with full ingredients & steps.',
            ),
          ),
        ],
      ),
      ScreenHelpTopic.trophies => (
        title: t('دليل شاشة الجوائز والمكافآت', 'Achievements & Rewards Guide'),
        subtitle: t(
          'هنا تستلم مكافآتك المتصاعدة وتتابع الـ 26 إنجازاً والألقاب الحصرية.',
          'Claim escalating tier rewards, track 26 achievements, and view exclusive titles.',
        ),
        items: [
          _HelpItem(
            icon: Icons.card_giftcard_rounded,
            color: MizanColors.goldLight,
            title: t('استلام المكافآت 🎁 حسب الندرة', 'Escalating Tier Rewards 🎁'),
            body: t(
              'كلما كان الإنجاز أندر كبرت مكافأته: برونزي (+50) · فضي (+150 + درع 🛡️) · ذهبي (+400 + يوم فري + بوست ×2 🔥) · أبطال (+800 + يومين فري + هالة ولقب خاص 👑).',
              'Rarer tiers grant bigger rewards: Bronze (+50) · Silver (+150 + Shield 🛡️) · Gold (+400 +1 Free + ×2 Boost 🔥) · Champions (+800 +2 Free + Aura & Title 👑).',
            ),
          ),
          _HelpItem(
            icon: Icons.fitness_center_rounded,
            color: MizanColors.emeraldLight,
            title: t('فلتر التمارين 🏋️ (11 إنجاز رياضي)', 'Workouts Filter 🏋️ (11 Milestones)'),
            body: t(
              'اضغط «التمارين 🏋️» لمتابعة إنجازاتك الرياضية المتنوعة: عدد التمارين، السعرات المحروقة، وقوة الجلسة الواحدة.',
              'Filter by Workouts to track diverse exercise milestones across all 4 rarity tiers.',
            ),
          ),
          _HelpItem(
            icon: Icons.workspace_premium_rounded,
            color: MizanColors.championPurple,
            title: t('الألقاب الحصرية الـ 3 (شخص واحد فقط)', '3 Exclusive Single-Holder Titles'),
            body: t(
              'بطل الشهر، صاحب الرقم القياسي، وأسطورة العام — كل لقب يحمله عضو واحد فقط وينتقل تلقائياً عند تتويج بطل جديد.',
              'Monthly Champion, Record Holder, and Annual Legend are strictly held by 1 member at a time.',
            ),
          ),
          _HelpItem(
            icon: Icons.auto_awesome_rounded,
            color: MizanColors.sky,
            title: t('محفظة القوى واللقب الخاص 🏷️', 'Power-Ups Wallet & Custom Title'),
            body: t(
              'تتابع فيها رصيد دروع الحماية وحالة بوست ×2، وعند فتح أي إنجاز من فئة الأبطال تقدر تكتب لقبك الخاص ليظهر للجميع في الترتيب.',
              'View active shields & ×2 boost, and customize your Champion flair title displayed on the Leaderboard.',
            ),
          ),
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = _content();
    final ar = locale == AppLocale.ar;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: MizanColors.borderMuted,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: MizanColors.goldSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.help_outline_rounded,
                      color: MizanColors.goldLight,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          content.subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: MizanColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              for (final item in content.items)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: MizanColors.surfaceInset,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MizanColors.borderSubtle),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: item.color, size: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.body,
                              style: TextStyle(
                                color: MizanColors.textSecondary,
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 4),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(ar ? 'فهمت، تمام!' : 'Got it!'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
