import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_controller.dart';
import '../company/company_controller.dart';
import '../company/company_provider.dart';
import '../company/company_model.dart';
import '../../core/error_helper.dart';
import '../../core/theme.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(40.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.access_time_filled,
                      size: 64,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Sistema de Ponto",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Faça login para continuar",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                    const SizedBox(height: 40),
                    TextField(
                      controller: userCtrl,
                      decoration: const InputDecoration(
                        labelText: "Usuário",
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Senha",
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                    ),
                    const SizedBox(height: 40),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () async {
                                setState(() => isLoading = true);
                                try {
                                  final token = await ref
                                      .read(authProvider.notifier)
                                      .login(userCtrl.text, passCtrl.text);

                                  if (!context.mounted) return;
                                  await _showCompanySelectionDialog(
                                    context,
                                    ref,
                                    token,
                                  );
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          "Erro ao fazer login: ${apiErrorMessage(e)}",
                                        ),
                                        backgroundColor: AppTheme.errorColor,
                                      ),
                                    );
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => isLoading = false);
                                  }
                                }
                              },
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Entrar",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showCompanySelectionDialog(
    BuildContext context,
    WidgetRef ref,
    String token,
  ) async {
    // Fetch companies
    await ref.read(companyProvider.notifier).fetch();
    final companies = ref.read(companyProvider).value ?? [];

    if (companies.isEmpty) {
      // Se não tem empresas, continua sem companyId ou mostra erro. Vamos deixar prosseguir com nulo ou '1'
      ref.read(apiProvider).setAuth(token);
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, "/dashboard");
      }
      return;
    }

    if (companies.length == 1) {
      ref.read(apiProvider).setAuth(token, companyId: companies.first.id);
      ref.read(currentCompanyProvider.notifier).select(companies.first);
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, "/dashboard");
      }
      return;
    }

    if (!context.mounted) return;

    Company? selectedCompany;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text("Selecione a Empresa"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Escolha qual empresa você deseja acessar:"),
                  const SizedBox(height: 16),
                  DropdownButton<Company>(
                    isExpanded: true,
                    value: selectedCompany,
                    hint: const Text("Selecione..."),
                    items: companies
                        .map(
                          (c) =>
                              DropdownMenuItem(value: c, child: Text(c.name)),
                        )
                        .toList(),
                    onChanged: (val) {
                      setDialogState(() => selectedCompany = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    // Cancela o login
                    ref.read(authProvider.notifier).logout();
                    Navigator.pop(ctx);
                  },
                  child: const Text("Cancelar"),
                ),
                ElevatedButton(
                  onPressed: selectedCompany == null
                      ? null
                      : () {
                          ref
                              .read(currentCompanyProvider.notifier)
                              .select(selectedCompany!);
                          ref
                              .read(apiProvider)
                              .setAuth(token, companyId: selectedCompany!.id);
                          Navigator.pop(ctx);
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(
                              context,
                              "/dashboard",
                            );
                          }
                        },
                  child: const Text("Continuar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    userCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }
}
