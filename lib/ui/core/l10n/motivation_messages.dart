import '../../../domain/models/enums.dart';

class MotivationCopy {
  const MotivationCopy({
    required this.title,
    required this.body,
    required this.button,
  });

  final String title;
  final String body;
  final String button;
}

class MotivationMessages {
  const MotivationMessages._();

  static String welcomeTitle({
    required AppLocale locale,
    required Sex sex,
    required String groupName,
  }) {
    if (locale == AppLocale.en) {
      return 'Welcome to the $groupName Championship! 🎉';
    }
    return sex == Sex.female
        ? 'أهلاً بكِ في بطولة $groupName! 🎉'
        : 'أهلاً بك في بطولة $groupName! 🎉';
  }

  static String welcomeBody({
    required AppLocale locale,
    required Sex sex,
    required String memberName,
    required double targetKg,
    required int dailyCals,
  }) {
    final t = targetKg.toStringAsFixed(1);
    if (locale == AppLocale.en) {
      return 'Great to have you, $memberName! Your healthy goal is $t kg with a daily budget of $dailyCals kcal — crush the challenge! 💪✨';
    }
    if (sex == Sex.female) {
      return 'منوّرة يا $memberName! هدفك الصحي هو $t كجم وميزانية سعراتك اليومية $dailyCals سعرة — بالتوفيق يا بطلة في التحدي 💪✨';
    }
    return 'منوّر يا $memberName! هدفك الصحي هو $t كجم وميزانية سعراتك اليومية $dailyCals سعرة — بالتوفيق يا بطل في التحدي 💪✨';
  }

  static String welcomeButton({
    required AppLocale locale,
    required Sex sex,
  }) {
    if (locale == AppLocale.en) return 'Let\'s Start! 🚀';
    return sex == Sex.female ? 'يلا نبدأ يا بطلة! 🚀' : 'يلا نبدأ يا بطل! 🚀';
  }

  static MotivationCopy pickWeightLossMessage({
    required AppLocale locale,
    required Sex sex,
    required double lostKg,
    required double newWeightKg,
    required int goalPercent,
    required int index,
  }) {
    final lost = lostKg.toStringAsFixed(1);
    final w = newWeightKg.toStringAsFixed(1);

    if (locale == AppLocale.en) {
      final enPool = [
        MotivationCopy(
          title: 'Awesome! You lost $lost kg! 🔥',
          body: 'Your weight is now $w kg ($goalPercent% of goal) — keep that momentum rolling!',
          button: 'Keep Going! 💪',
        ),
        MotivationCopy(
          title: 'Scale victory: -$lost kg! 🏆',
          body: 'Consistency always wins! Down to $w kg and already $goalPercent% closer to your target.',
          button: 'Next Milestone! 🚀',
        ),
        MotivationCopy(
          title: 'Boom! -$lost kg gone! ⚡',
          body: 'Every small drop builds a massive result. Now at $w kg — proud of your grit!',
          button: 'Unstoppable! 🔥',
        ),
        MotivationCopy(
          title: 'Another golden step: -$lost kg! ✨',
          body: 'You\'re at $w kg ($goalPercent% of goal). Stay focused and own this week!',
          button: 'Let\'s Go! 👑',
        ),
        MotivationCopy(
          title: 'Hard work pays off: -$lost kg! 💥',
          body: 'Down to $w kg! Your discipline is showing right on the scale.',
          button: 'Stay Strong! 💪',
        ),
        MotivationCopy(
          title: 'Shining bright: -$lost kg! 🌟',
          body: 'New weight: $w kg ($goalPercent% achieved). Keep stacking healthy wins!',
          button: 'Champion Mode! 🏆',
        ),
      ];
      return enPool[index.abs() % enPool.length];
    }

    if (sex == Sex.female) {
      final femalePool = [
        MotivationCopy(
          title: 'عاش يا بطلة! خسيتِ $lost كجم! 🔥',
          body: 'مجهود رائع يا نجمة! وزنك بقى $w كجم ($goalPercent% من هدفك) — كمّلي بنفس القوة!',
          button: 'استمري يا بطلة! 💪',
        ),
        MotivationCopy(
          title: 'برافو يا ملكة! -$lost كجم على الميزان! 👑',
          body: 'إيه الالتزام والجمال ده؟ وزنك الآن $w كجم، وكل خطوة بتقرّبك لهدفك أكتر!',
          button: 'يلا نكمّل! ✨',
        ),
        MotivationCopy(
          title: 'شطارة وإرادة حديدية! -$lost كجم! ⚡',
          body: 'الالتزام دايماً بيفوز يا بطلة! بقيتِ $w كجم ووصلتِ $goalPercent% من هدفك — فخورين بيكِ!',
          button: 'القادم أجمل! 🌟',
        ),
        MotivationCopy(
          title: 'خطوة ذهبية جديدة يا نجمة: -$lost كجم! ✨',
          body: 'قوتك وعزيمتك ملهمة! وزنك وصل $w كجم — مفيش حاجة هتوقفك عن حلمك!',
          button: 'إلى القمة! 👑',
        ),
        MotivationCopy(
          title: 'تألقتِ يا بطلة! نزلتِ $lost كجم! 💥',
          body: 'نتيجة تعبك ظاهرة بوضوح! وزنك دلوقتي $w كجم ($goalPercent% من الهدف).',
          button: 'عاش يا بطلة! 💪',
        ),
        MotivationCopy(
          title: 'الميزان بيشهد لالتزامك! -$lost كجم! 🎯',
          body: 'استمرارك هو سر النجاح! بقيتِ $w كجم وكل يوم بتقرّبي أكتر لهدفك.',
          button: 'كمّلي الطريق! ⚡',
        ),
        MotivationCopy(
          title: 'أحسنتِ يا بطلة! ودّعتِ $lost كجم! 🌸',
          body: 'تقدم ممتاز! وزنك الجديد $w كجم ($goalPercent% من الهدف) — حافظي على الإيقاع الرائع ده!',
          button: 'بطلة بحق! 🏆',
        ),
        MotivationCopy(
          title: 'إنجاز جديد يُضاف لرصيدك! -$lost كجم! 🎉',
          body: 'كل خطوة صغيرة بتصنع فرق كبير! وزنك بقى $w كجم — استمري في التألق!',
          button: 'هانت يا بطلة! 🚀',
        ),
      ];
      return femalePool[index.abs() % femalePool.length];
    }

    final malePool = [
      MotivationCopy(
        title: 'عاش يا بطل! خسيت $lost كجم! 🔥',
        body: 'مجهود جبار يا كابتن! وزنك بقى $w كجم ($goalPercent% من هدفك) — كمّل بنفس العزيمة!',
        button: 'استمر يا بطل! 💪',
      ),
      MotivationCopy(
        title: 'وحش يا نجم! -$lost كجم على الميزان! 🏆',
        body: 'ده شغل أبطال حقيقي! وزنك الآن $w كجم، وكل خطوة بتقرّبك أكتر من القمة!',
        button: 'يلا نكمّل! 🚀',
      ),
      MotivationCopy(
        title: 'إيه الجمدان ده يا بطل؟ -$lost كجم! ⚡',
        body: 'الالتزام دايماً بيكسب! بقيت $w كجم ووصلت $goalPercent% من هدفك — فخورين بيك!',
        button: 'القادم أقوى! 🔥',
      ),
      MotivationCopy(
        title: 'خطوة ذهبية جديدة يا بطل: -$lost كجم! ✨',
        body: 'إرادتك من حديد! وزنك وصل $w كجم — مفيش حاجة هتوقفك عن هدفك!',
        button: 'إلى القمة! 👑',
      ),
      MotivationCopy(
        title: 'تسلم إيدك يا كابتن! نزلت $lost كجم! 💥',
        body: 'نتيجة تعبك بدأت تبان بوضوح! وزنك دلوقتي $w كجم ($goalPercent% من الهدف).',
        button: 'عاش يا وحش! 💪',
      ),
      MotivationCopy(
        title: 'الميزان بيشهد لك يا بطل! -$lost كجم! 🎯',
        body: 'ثباتك والتزامك هما السر! بقيت $w كجم وكل يوم بتقرّب لهدفك أكتر.',
        button: 'كمّل الطريق! ⚡',
      ),
      MotivationCopy(
        title: 'برافو يا كبير! ودّعت $lost كجم! 🌟',
        body: 'تقدم ممتاز! وزنك الجديد $w كجم ($goalPercent% من الهدف) — حافظ على الإيقاع ده!',
        button: 'بطل بحق! 🏆',
      ),
      MotivationCopy(
        title: 'إنجاز جديد يُضاف لرصيدك! -$lost كجم! 🎉',
        body: 'كل خطوة صغيرة بتصنع فرق كبير! وزنك بقى $w كجم — استمر في التألق!',
        button: 'هانت يا بطل! 🚀',
      ),
    ];
    return malePool[index.abs() % malePool.length];
  }

  static String rankUpMessage({
    required AppLocale locale,
    required Sex sex,
    required int oldRank,
    required int newRank,
  }) {
    if (locale == AppLocale.en) {
      if (newRank == 1) {
        return '👑 NEW #1 LEADER! You climbed from #$oldRank to #1 in the championship!';
      }
      return '🚀 RANK UP! You jumped from #$oldRank to #$newRank on the Leaderboard!';
    }
    if (newRank == 1) {
      return sex == Sex.female
          ? '👑 مبروك الصدارة! طلعتِ المركز الأول على البطولة كلها يا بطلة!'
          : '👑 مبروك الصدارة! طلعت المركز الأول على البطولة كلها يا بطل!';
    }
    return sex == Sex.female
        ? '🚀 مبروك المركز الجديد! طلعتِ من المركز #$oldRank إلى المركز #$newRank في البطولة!'
        : '🚀 مبروك المركز الجديد! طلعت من المركز #$oldRank إلى المركز #$newRank في البطولة!';
  }

  static String closeToRivalHint({
    required AppLocale locale,
    required Sex sex,
    required String rivalName,
    required int rivalRank,
    required int pointsGap,
  }) {
    if (locale == AppLocale.en) {
      return '🎯 Only $pointsGap pts behind $rivalName to take #$rivalRank!';
    }
    return sex == Sex.female
        ? '🎯 فاضلك $pointsGap نقطة بس وتعدّي $rivalName وتخطفي المركز #$rivalRank!'
        : '🎯 فاضلك $pointsGap نقطة بس وتعدّي $rivalName وتخطف المركز #$rivalRank!';
  }

  static MotivationCopy overtakenMessage({
    required AppLocale locale,
    required Sex sex,
    required String rivalName,
    required int rivalRank,
    required int myNewRank,
    required int pointsGap,
    required int index,
  }) {
    final safeGap = pointsGap < 1 ? 1 : pointsGap;

    if (locale == AppLocale.en) {
      final enPool = [
        MotivationCopy(
          title: 'Heads up! $rivalName just passed you! 🔥',
          body: '$rivalName took #$rivalRank (you\'re #$myNewRank) by just $safeGap pts — time to fight back and reclaim your spot!',
          button: 'Reclaim My Spot ⚡',
        ),
        MotivationCopy(
          title: 'The race is heating up! ⚡',
          body: '$rivalName moved ahead to #$rivalRank — only $safeGap pts separate you. Log a workout or weigh-in to overtake them!',
          button: 'Overtake Now 🚀',
        ),
        MotivationCopy(
          title: 'Don\'t let #$rivalRank slip away! 🏁',
          body: '$rivalName edged ahead by $safeGap pts. Stay sharp and take your rank right back!',
          button: 'Let\'s Catch Up 💪',
        ),
      ];
      return enPool[index.abs() % enPool.length];
    }

    if (sex == Sex.female) {
      final femalePool = [
        MotivationCopy(
          title: 'صحصحي يا بطلة! $rivalName عدّاكِ! 🔥',
          body: '$rivalName خطف المركز #$rivalRank وبقيتِ في المركز #$myNewRank بفارق $safeGap نقطة بس — شدي حيلك وارجعي اسبقيه!',
          button: 'يلا أرجع أسبقه! ⚡',
        ),
        MotivationCopy(
          title: 'التحدي سخن يا نجمة! ⚡',
          body: '$rivalName سبقك للمركز #$rivalRank — الفرق بينكم $safeGap نقطة فقط، تمرينة أو التزام اليوم يرجّعك فوراً!',
          button: 'ورّيه قوتك! 🚀',
        ),
        MotivationCopy(
          title: 'منافسة نارية في البطولة! 🏁',
          body: '$rivalName تقدم عليكِ للمركز #$rivalRank بفارق $safeGap نقطة — إرادتك أقوى، ارجعي اخطفي مركزك!',
          button: 'هارجع لمركزي! 💪',
        ),
        MotivationCopy(
          title: 'تنبيه منافسة يا ملكة! 💥',
          body: 'المركز #$rivalRank راح لـ $rivalName بفارق $safeGap نقطة بس — خطوة واحدة حلوة وترجعي تتفوقي عليه!',
          button: 'يلا نرد بقوة! 🔥',
        ),
      ];
      return femalePool[index.abs() % femalePool.length];
    }

    final malePool = [
      MotivationCopy(
        title: 'صحصح يا بطل! $rivalName عدّاك! 🔥',
        body: '$rivalName خطف المركز #$rivalRank وبقيت في المركز #$myNewRank بفارق $safeGap نقطة بس — شد حيلك وارجع اسبقه!',
        button: 'يلا أرجع أسبقه! ⚡',
      ),
      MotivationCopy(
        title: 'التحدي سخن يا كابتن! ⚡',
        body: '$rivalName سبقك للمركز #$rivalRank — الفرق بينكم $safeGap نقطة فقط، تمرينة أو التزام اليوم يرجّعك فوراً!',
        button: 'ورّيه الرد السريع! 🚀',
      ),
      MotivationCopy(
        title: 'منافسة نارية في البطولة! 🏁',
        body: '$rivalName تقدم عليك للمركز #$rivalRank بفارق $safeGap نقطة — إرادتك أقوى، ارجع اخطف مركزك!',
        button: 'هارجع لمركزي! 💪',
      ),
      MotivationCopy(
        title: 'تنبيه منافسة يا وحش! 💥',
        body: 'المركز #$rivalRank راح لـ $rivalName بفارق $safeGap نقطة بس — خطوة واحدة قوية وترجع تتصدره!',
        button: 'يلا نرد بقوة! 🔥',
      ),
    ];
    return malePool[index.abs() % malePool.length];
  }
}
