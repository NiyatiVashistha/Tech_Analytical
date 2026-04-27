import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'data/local/isar_db.dart';
import 'core/theme/app_theme.dart';
import 'core/routes/app_router.dart';

// Global instances for DB accessibility before riverpod takes over (optional)
final isarDb = IsarDatabase();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize OfflineDB
  await isarDb.init();

  runApp(
    const ProviderScope(
      child: TechFeastAnalyticsApp(),
    ),
  );
}

class TechFeastAnalyticsApp extends ConsumerWidget {
  const TechFeastAnalyticsApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goRouter = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'TechFeast Analytics',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: goRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
