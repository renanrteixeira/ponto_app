import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme.dart';
import '../modules/company/company_controller.dart';
import '../modules/company/company_provider.dart';
import '../modules/auth/auth_controller.dart';

class BaseLayout extends ConsumerWidget {
  final Widget child;
  final String title;

  const BaseLayout({super.key, required this.child, required this.title});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCompany = ref.watch(currentCompanyProvider);
    final companies = ref.watch(companyProvider).value ?? [];
    final currentUser = ref.watch(currentUserProvider);
    final isAdmin = currentUser?.admin == 'S';

    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.primaryColor),
              accountName: const Text("Admin"),
              accountEmail: Text(
                currentCompany?.name ?? "Nenhuma empresa",
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  color: AppTheme.primaryColor,
                  size: 40,
                ),
              ),
            ),
            if (companies.length > 1)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: DropdownButton<String>(
                  value: currentCompany?.id,
                  isExpanded: true,
                  hint: const Text("Selecionar empresa"),
                  items: companies
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.name),
                        ),
                      )
                      .toList(),
                  onChanged: (id) {
                    final company = companies.firstWhere((c) => c.id == id);
                    ref
                        .read(currentCompanyProvider.notifier)
                        .select(company);
                  },
                ),
              ),
            _buildNavItem(context, Icons.dashboard, "Dashboard", "/dashboard"),
            if (isAdmin)
              _buildNavItem(
                context, Icons.business, "Empresas", "/companies",
              ),
            if (isAdmin)
              _buildNavItem(
                context, Icons.people, "Funcionários", "/employees",
              ),
            _buildNavItem(context, Icons.schedule, "Horas", "/hours"),
            const Divider(),
            _buildNavItem(
              context,
              Icons.summarize,
              "Relatório Mensal",
              "/reports/monthly",
            ),
            _buildNavItem(
              context,
              Icons.assignment_ind,
              "Relatório Individual",
              "/reports/individual",
            ),
            const Divider(),
            if (isAdmin)
              _buildNavItem(
                context, Icons.security, "Cargos/Papéis", "/roles",
              ),
            _buildNavItem(
              context,
              Icons.date_range,
              "Tipos de Data",
              "/typedates",
            ),
            if (isAdmin)
              _buildNavItem(
                context, Icons.person_outline, "Usuários", "/users",
              ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.exit_to_app,
                color: AppTheme.errorColor,
              ),
              title: const Text(
                "Sair",
                style: TextStyle(color: AppTheme.errorColor),
              ),
              onTap: () {
                // Clear state here if needed
                Navigator.pushReplacementNamed(context, "/");
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
      body: Padding(padding: const EdgeInsets.all(24.0), child: child),
    );
  }

  Widget _buildNavItem(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) {
    final bool isActive = ModalRoute.of(context)?.settings.name == route;
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppTheme.primaryColor : Colors.grey[700],
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? AppTheme.primaryColor : Colors.grey[800],
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
      selectedTileColor: AppTheme.primaryColor.withValues(alpha: 0.1),
      onTap: () {
        Navigator.pop(context); // Close drawer
        if (!isActive) {
          Navigator.pushReplacementNamed(context, route);
        }
      },
    );
  }
}
