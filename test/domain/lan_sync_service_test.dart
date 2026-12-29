import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/repositories/group_repository.dart';
import 'package:mizan/data/services/lan_sync_service.dart';
import 'package:mizan/data/services/local_storage_service.dart';
import 'package:mizan/ui/features/app_shell/view_models/mizan_view_model.dart';

void main() {
  group('LanSyncService (Strict LAN-Only + Offline Queue)', () {
    test('blocks all external internet URLs and allows private LAN hosts', () {
      expect(
        LanSyncService.parseAllowedLanUri('https://api.openai.com/v1'),
        isNull,
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://google.com/sync'),
        isNull,
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://8.8.8.8:8787/sync'),
        isNull,
      );

      expect(
        LanSyncService.parseAllowedLanUri('192.168.1.25')?.toString(),
        equals('http://192.168.1.25:8787/sync'),
      );
      expect(
        LanSyncService.parseAllowedLanUri('192.168.1.25:9000')?.toString(),
        equals('http://192.168.1.25:9000/sync'),
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://192.168.1.25:8787/sync'),
        isNotNull,
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://10.0.0.12:8787/sync'),
        isNotNull,
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://172.16.0.5:8787/sync'),
        isNotNull,
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://127.0.0.1:8787/sync'),
        isNotNull,
      );
      expect(
        LanSyncService.parseAllowedLanUri('http://mizan-host.local:8787/sync'),
        isNotNull,
      );
    });

    test('queues changes offline and auto-syncs to local LAN HTTP host on reconnect', () async {
      final hostService = LanSyncService();
      final clientRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
        seedDemoData: true,
      );
      final vm = MizanViewModel(repository: clientRepo, enableTimers: false);
      await vm.initialize();

      var hostReceivedPush = false;
      final urls = await hostService.startHostServer(
        port: 0, // ephemeral localhost port for deterministic test
        stateProvider: () => vm.group,
        onIncomingState: (_) async {
          hostReceivedPush = true;
        },
      );
      expect(urls, isNotEmpty);

      final localEndpoint = 'http://127.0.0.1:${hostService.boundPort}/sync';
      expect(await vm.setLanEndpoint(localEndpoint), isTrue);

      // Go offline, make a local change, verify it stays queued
      await vm.toggleSimulateOffline();
      expect(vm.lanOnline, isFalse);
      expect(vm.signIn('tariq', '1234'), isTrue);
      vm.logWeight(84.6, note: 'Offline weigh-in');
      expect(vm.syncConfig.pendingOps.length, equals(1));
      expect(hostReceivedPush, isFalse);

      // Reconnect to LAN -> auto-flushes queue to host server
      await vm.toggleSimulateOffline();
      expect(vm.lanOnline, isTrue);
      expect(vm.syncConfig.pendingOps, isEmpty);
      expect(hostReceivedPush, isTrue);

      await hostService.stopHostServer();
      vm.dispose();
    });

    test('two-way LAN sync merges logs from both phones without overwriting either user', () async {
      final hostRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
        seedDemoData: true,
      );
      final clientRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
        seedDemoData: true,
      );

      final hostVm = MizanViewModel(repository: hostRepo, enableTimers: false);
      final clientVm =
          MizanViewModel(repository: clientRepo, enableTimers: false);
      await hostVm.initialize();
      await clientVm.initialize();

      // Host phone logs weight for Tariq
      expect(hostVm.signIn('tariq', '1234'), isTrue);
      hostVm.logWeight(84.2, note: 'Host Tariq log');

      // Client phone logs weight for Lina while offline
      await clientVm.toggleSimulateOffline();
      expect(clientVm.signIn('lina', '2345'), isTrue);
      clientVm.logWeight(68.5, note: 'Client Lina log');

      // Start LAN host server on Host phone (ephemeral port 0 in tests)
      await hostVm.toggleLanHostServer(port: 0);
      addTearDown(() async {
        await hostRepo.lanSyncService.stopHostServer();
        hostVm.dispose();
        clientVm.dispose();
      });
      final port = hostRepo.lanSyncService.boundPort!;
      expect(
        await clientVm.setLanEndpoint('http://127.0.0.1:$port/sync'),
        isTrue,
      );

      // Client reconnects to LAN -> two-way merge happens automatically
      await clientVm.toggleSimulateOffline();
      expect(clientVm.syncConfig.pendingOps, isEmpty);

      // Verify BOTH phones now have BOTH Tariq's 84.2 AND Lina's 68.5!
      final hostTariq =
          hostVm.group.members.firstWhere((m) => m.id == 'm_tariq');
      final hostLina = hostVm.group.members.firstWhere((m) => m.id == 'm_lina');
      final clientTariq =
          clientVm.group.members.firstWhere((m) => m.id == 'm_tariq');
      final clientLina =
          clientVm.group.members.firstWhere((m) => m.id == 'm_lina');

      expect(hostTariq.currentWeight, equals(84.2));
      expect(hostLina.currentWeight, equals(68.5));
      expect(clientTariq.currentWeight, equals(84.2));
      expect(clientLina.currentWeight, equals(68.5));
    });

    test('quick LAN join from Login screen pulls host real group using short IP', () async {
      final hostRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
      );
      final friendRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
      );

      final hostVm = MizanViewModel(repository: hostRepo, enableTimers: false);
      final friendVm =
          MizanViewModel(repository: friendRepo, enableTimers: false);
      await hostVm.initialize();
      await friendVm.initialize();

      // Admin sets up a real group (wiping demo accounts) and starts LAN Host
      hostVm.resetGroupForRealUsers(
        groupName: 'ابطال ميزان',
        adminDisplayName: 'أحمد',
        adminUsername: 'ahmed',
        adminPin: '4321',
        startWeight: 92,
        targetWeight: 80,
      );
      await hostVm.toggleLanHostServer(port: 0);
      addTearDown(() async {
        await hostRepo.lanSyncService.stopHostServer();
        hostVm.dispose();
        friendVm.dispose();
      });
      final port = hostRepo.lanSyncService.boundPort!;

      // Friend joins directly from Login screen using short `127.0.0.1:<port>`
      final res = await friendVm.joinGroupOverLan('127.0.0.1:$port');
      expect(res.ok, isTrue);
      expect(friendVm.group.isDemoMode, isFalse);
      expect(friendVm.group.members.length, equals(1));
      expect(friendVm.group.members.first.username, equals('ahmed'));
    });

    test('compact MIZAN1 share message parses from full WhatsApp text and merges two-way', () async {
      final phoneRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
      );
      final macRepo = GroupRepository(
        storageService: LocalStorageService(MemoryKeyValueStore()),
        lanSyncService: LanSyncService(),
      );
      final phoneVm = MizanViewModel(repository: phoneRepo, enableTimers: false);
      final macVm = MizanViewModel(repository: macRepo, enableTimers: false);
      await phoneVm.initialize();
      await macVm.initialize();
      addTearDown(() {
        phoneVm.dispose();
        macVm.dispose();
      });

      // Phone creates group & exports WhatsApp share message
      phoneVm.resetGroupForRealUsers(
        groupName: 'ابطال العالم',
        adminDisplayName: 'أحمد',
        adminUsername: 'ahmed',
        adminPin: '1234',
        startWeight: 90,
        targetWeight: 80,
      );
      final msgFromPhone = phoneVm.exportShareMessage();
      expect(msgFromPhone, contains('MIZAN1:'));
      expect(msgFromPhone, contains('ابطال العالم'));

      // Friend on Mac in another country pastes ENTIRE WhatsApp message!
      expect(macVm.importBackupJson(msgFromPhone), isTrue);
      expect(macVm.group.members.length, equals(1));
      expect(macVm.group.members.first.username, equals('ahmed'));

      // Friend joins on Mac & logs weight, then sends share message back!
      final joinRes = macVm.createMember(
        username: 'youssef',
        displayName: 'يوسف',
        pin: '5678',
        startWeight: 88,
        targetWeight: 78,
      );
      expect(joinRes.ok, isTrue);
      macVm.logWeight(86.5);
      final msgFromMac = macVm.exportShareMessage();

      // Meanwhile phone logged Ahmed's new weight independently
      phoneVm.logWeight(89.0);

      // Phone pastes Mac's WhatsApp message -> BOTH members & BOTH weigh-ins preserved!
      expect(phoneVm.importBackupJson(msgFromMac), isTrue);
      expect(phoneVm.group.members.length, equals(2));
      final ahmed =
          phoneVm.group.members.firstWhere((m) => m.username == 'ahmed');
      final youssef =
          phoneVm.group.members.firstWhere((m) => m.username == 'youssef');
      expect(ahmed.currentWeight, equals(89.0));
      expect(youssef.currentWeight, equals(86.5));
    });
  });
}
