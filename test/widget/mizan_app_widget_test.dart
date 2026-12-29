import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app.dart';
import 'package:mizan/data/repositories/group_repository.dart';
import 'package:mizan/data/services/lan_sync_service.dart';
import 'package:mizan/data/services/local_storage_service.dart';
import 'package:mizan/ui/features/app_shell/view_models/mizan_view_model.dart';

void main() {
  testWidgets(
    'starts clean with 3 welcome buttons, creates group with smart suggestion, and navigates core screens',
    (WidgetTester tester) async {
      final repo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
      );
      final vm = MizanViewModel(repository: repo, enableTimers: false);
      await vm.initialize();

      await tester.pumpWidget(MizanApp(viewModel: vm));
      await tester.pumpAndSettle();

      // Verify clean production start (zero demo accounts), Arabic RTL & Dark Mode default
      expect(vm.locale.isRtl, isTrue);
      expect(vm.isDarkMode, isTrue);
      expect(vm.group.members, isEmpty);
      expect(find.text('أهلاً بك في ميزان'), findsOneWidget);
      expect(find.text('تسجيل الدخول'), findsOneWidget);
      expect(find.text('دخول مجموعة'), findsOneWidget);
      expect(find.text('إنشاء مجموعة جديدة'), findsOneWidget);

      // Toggle to Light Mode and back to Dark Mode
      await tester.tap(find.byIcon(Icons.light_mode_rounded));
      await tester.pumpAndSettle();
      expect(vm.isDarkMode, isFalse);
      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.dark_mode_rounded));
      await tester.pumpAndSettle();
      expect(vm.isDarkMode, isTrue);

      // Open Welcome Screen Help (?) modal
      await tester.tap(find.byIcon(Icons.help_outline_rounded));
      await tester.pumpAndSettle();
      expect(find.text('دليل شاشة البداية'), findsOneWidget);
      final gotItBtn = find.text('فهمت، تمام!');
      await tester.ensureVisible(gotItBtn);
      await tester.pumpAndSettle();
      await tester.tap(gotItBtn);
      await tester.pumpAndSettle();

      // Tap "Create New Group" to launch 2-step onboarding wizard
      await tester.tap(find.text('إنشاء مجموعة جديدة'));
      await tester.pumpAndSettle();
      expect(find.text('الخطوة 1 من 2'), findsOneWidget);

      // Fill Step 1: Display name, username, 4-digit PIN
      await tester.enterText(
        find.widgetWithText(TextField, 'الاسم الظاهر'),
        'أحمد',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'اسم المستخدم'),
        'ahmed',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'رمز PIN (4 أرقام)'),
        '1234',
      );
      final nextBtn = find.text('التالي: بيانات جسمك وهدفك');
      await tester.ensureVisible(nextBtn);
      await tester.pumpAndSettle();
      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      // Verify Step 2 shows the Smart Healthy Goal Suggestion card
      expect(find.text('الخطوة 2 من 2'), findsOneWidget);
      expect(find.text('اقتراح ميزان الذكي لصحتك ✨'), findsOneWidget);

      // Submit Step 2 and verify Welcome-to-Championship celebration dialog appears
      final finishBtn = find.text('إنشاء المجموعة والبدء الآن');
      await tester.ensureVisible(finishBtn);
      await tester.pumpAndSettle();
      await tester.tap(finishBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(vm.currentMember, isNotNull);
      expect(vm.currentMember!.username, equals('ahmed'));
      expect(vm.currentMember!.isAdmin, isTrue);
      expect(vm.currentMember!.calorieProfile.heightCm, equals(175));

      expect(find.text('أهلاً بك في بطولة مجموعة ميزان! 🎉'), findsOneWidget);
      await tester.tap(find.text('يلا نبدأ يا بطل! 🚀'));
      await tester.pumpAndSettle();

      expect(find.text('الترتيب'), findsOneWidget);

      // Open Points System Info (i) modal
      await tester.tap(find.byIcon(Icons.info_outline_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('كيف يعمل نظام النقاط والمكافآت؟'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Switch to Tracker tab -> log a weight drop first (top of ListView) & verify celebration!
      await tester.tap(find.text('التتبع'));
      await tester.pumpAndSettle();

      // Step weight down by -0.1 kg and save -> verify celebration animation pops up!
      final minusBtn = find.byIcon(Icons.remove_rounded).first;
      await tester.ensureVisible(minusBtn);
      await tester.pumpAndSettle();
      await tester.tap(minusBtn);
      await tester.pump();
      final saveWeightBtn = find.text('حفظ الوزن');
      await tester.ensureVisible(saveWeightBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveWeightBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('خسيت 0.1 كجم'), findsOneWidget);
      await tester.tap(find.text('استمر يا بطل! 💪'));
      await tester.pumpAndSettle();

      // Scroll down to Weight Progress Curve -> verify Me Only & All Members toggle!
      await tester.scrollUntilVisible(
        find.text('منحنى تطور الوزن'),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('منحنى تطور الوزن'), findsOneWidget);
      expect(find.text('وزني فقط'), findsOneWidget);
      expect(find.text('كل البطولة'), findsOneWidget);

      await tester.tap(find.text('كل البطولة'));
      await tester.pumpAndSettle();

      // Switch to Meals tab and verify Mifflin-St Jeor + staple checklist
      await tester.tap(find.text('الوجبات'));
      await tester.pumpAndSettle();
      expect(find.text('حاسبة السعرات (Mifflin-St Jeor)'), findsOneWidget);

      // Switch to Trophies tab and verify Exclusive Titles section
      await tester.tap(find.text('الجوائز'));
      await tester.pumpAndSettle();
      expect(find.text('الألقاب الحصرية (حامل واحد فقط)'), findsOneWidget);

      vm.dispose();
    },
  );
}
