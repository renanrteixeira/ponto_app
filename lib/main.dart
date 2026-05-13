import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/theme.dart';
import 'modules/auth/login_page.dart';
import 'modules/dashboard/dashboard_page.dart';
import 'modules/company/company_page.dart';
import 'modules/employees/employee_page.dart';
import 'modules/hour/hour_page.dart';
import 'modules/role/role_page.dart';
import 'modules/typedate/typedate_page.dart';
import 'modules/user/user_page.dart';
import 'modules/reports/monthly_report_page.dart';
import 'modules/reports/individual_report_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  debugPrint("BACKEND_URL: ${dotenv.env['BACKEND_URL']}");
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle de Ponto',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: "/",
      routes: {
        "/": (_) => const LoginPage(),
        "/dashboard": (_) => const DashboardPage(),
        "/companies": (_) => const CompanyPage(),
        "/employees": (_) => const EmployeePage(),
        "/hours": (_) => const HourPage(),
        "/roles": (_) => const RolePage(),
        "/typedates": (_) => const TypeDatePage(),
        "/users": (_) => const UserPage(),
        "/reports/monthly": (_) => const MonthlyReportPage(),
        "/reports/individual": (_) => const IndividualReportPage(),
      },
    );
  }
}
