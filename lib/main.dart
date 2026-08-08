import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'database/database_service.dart';
import 'providers/landlord_provider.dart';
import 'providers/property_provider.dart';
import 'providers/tenant_provider.dart';
import 'providers/rent_invoice_provider.dart';
import 'providers/electricity_invoice_provider.dart';
import 'providers/dashboard_provider.dart';
import 'screens/splash_screen.dart';
import 'services/notification_service.dart';
import 'services/alarm_service.dart';
import 'screens/rent_bill/generate_rent_invoice_screen.dart';
import 'screens/electricity_bill/generate_electricity_invoice_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize Hive database
  await DatabaseService.initialize();

  // Initialize Notifications and Alarms
  await NotificationService().init();
  await AlarmService.scheduleMonthlyAlarms();

  runApp(const MasRentApp());
}

class MasRentApp extends StatefulWidget {
  const MasRentApp({super.key});

  @override
  State<MasRentApp> createState() => _MasRentAppState();
}

class _MasRentAppState extends State<MasRentApp> {
  @override
  void initState() {
    super.initState();
    // Listen for notification taps
    notificationTapStream.stream.listen((String payload) {
      _handleNotificationRoute(payload);
    });
  }

  void _handleNotificationRoute(String payload) {
    if (!mounted) return;
    
    // Payload format: "rent_{tenantId}" or "electricity_{tenantId}"
    final parts = payload.split('_');
    if (parts.length != 2) return;
    
    final type = parts[0];
    final tenantId = parts[1];
    
    // Fetch tenant from provider
    final tenantProv = Provider.of<TenantProvider>(navigatorKey.currentContext!, listen: false);
    final tenant = tenantProv.tenants.firstWhere((t) => t.id == tenantId, orElse: () => throw Exception('Tenant not found'));
    
    if (type == 'rent') {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => GenerateRentInvoiceScreen(tenant: tenant)),
      );
    } else if (type == 'electricity') {
      navigatorKey.currentState?.push(
        MaterialPageRoute(builder: (_) => GenerateElectricityInvoiceScreen(tenant: tenant)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LandlordProvider()..loadLandlord()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()..loadAll()),
        ChangeNotifierProvider(create: (_) => TenantProvider()..loadAll()),
        ChangeNotifierProvider(create: (_) => RentInvoiceProvider()..loadAll()),
        ChangeNotifierProvider(create: (_) => ElectricityInvoiceProvider()..loadAll()),
        ChangeNotifierProxyProvider4<PropertyProvider, TenantProvider,
            RentInvoiceProvider, ElectricityInvoiceProvider, DashboardProvider>(
          create: (_) => DashboardProvider(),
          update: (_, propertyProv, tenantProv, rentProv, elecProv, dashProv) {
            dashProv!.updateStats(
              properties: propertyProv.properties,
              tenants: tenantProv.tenants,
              rentInvoices: rentProv.invoices,
              electricityInvoices: elecProv.invoices,
            );
            return dashProv;
          },
        ),
      ],
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: "Ma's Rent",
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
