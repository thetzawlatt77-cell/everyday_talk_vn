import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'screens/home_screen.dart';
import 'services/database_service.dart';
import 'services/audio_service.dart';
import 'services/json_data_service.dart';
import 'services/update_service.dart';
import 'services/data_initialization_service.dart';
import 'services/admob_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AdMobService.setUseTestAds(false);
  // Initialize services
  final databaseService = DatabaseService();
  final jsonDataService = JsonDataService();
  final updateService = UpdateService(
    databaseService: databaseService,
    jsonDataService: jsonDataService,
  );
  final dataInitService = DataInitializationService(
    databaseService: databaseService,
    jsonDataService: jsonDataService,
    updateService: updateService,
  );
  
    // Initialize AdMob (non-blocking)
  try {
    print('🚀 Starting AdMob initialization...');
    // Initialize AdMob in the background to prevent blocking app startup
    AdMobService.initialize().then((_) {
      print('✅ AdMob initialization completed');
    }).catchError((e) {
      print('❌ Error initializing AdMob: $e');
    });
  } catch (e) {
    print('❌ Error starting AdMob initialization: $e');
  }
  
  // Initialize database with data from GitHub
  try {
    print('🚀 Starting app initialization...');
    await dataInitService.initializeDatabase();
    print('✅ Database initialization completed');
  } catch (e) {
    print('❌ Error initializing database: $e');
    print('🔄 Attempting to recover...');
    
    // Try to recover by checking if database is empty and forcing a refresh
    try {
      final categories = await databaseService.getCategories();
      if (categories.isEmpty) {
        print('📊 Database is empty, attempting to force refresh...');
        await dataInitService.forceRefreshDatabase();
        print('✅ Database recovery completed');
      }
    } catch (recoveryError) {
      print('❌ Database recovery failed: $recoveryError');
    }
  }
  
  runApp(MyApp(
    databaseService: databaseService,
    audioService: AudioService(),
    updateService: updateService,
    dataInitService: dataInitService,
  ));
}

class MyApp extends StatelessWidget {
  final DatabaseService databaseService;
  final AudioService audioService;
  final UpdateService updateService;
  final DataInitializationService dataInitService;

  const MyApp({
    super.key,
    required this.databaseService,
    required this.audioService,
    required this.updateService,
    required this.dataInitService,
  });

  @override
  Widget build(BuildContext context) {

    return ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        // Use builder only if you need to use library outside ScreenUtilInit context
        builder: (_, child) {
          return MultiProvider(
      providers: [
        Provider<DatabaseService>.value(value: databaseService),
        Provider<AudioService>.value(value: audioService),
        Provider<UpdateService>.value(value: updateService),
        Provider<DataInitializationService>.value(value: dataInitService),
      ],
      child: MaterialApp(
        title: 'Everyday Talk Vietnam',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
        ),
        home: const HomeScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );});
  }
}
