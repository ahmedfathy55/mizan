import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/group_repository.dart';
import 'data/services/lan_sync_service.dart';
import 'data/services/local_storage_service.dart';
import 'ui/features/app_shell/view_models/mizan_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = await SharedPreferencesStore.create();
  final storageService = LocalStorageService(store);
  final lanSyncService = LanSyncService();
  final repository = GroupRepository(
    storageService: storageService,
    lanSyncService: lanSyncService,
  );

  final viewModel = MizanViewModel(repository: repository);
  await viewModel.initialize();

  runApp(MizanApp(viewModel: viewModel));
}
