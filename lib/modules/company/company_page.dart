import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import '../../core/error_helper.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import '../auth/auth_controller.dart';
import 'company_provider.dart';
import 'company_model.dart';

class CompanyPage extends ConsumerWidget {
  const CompanyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser?.admin != 'S') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, "/dashboard");
        }
      });
      return const SizedBox.shrink();
    }

    final state = ref.watch(companyProvider);

    return BaseLayout(
      title: "Empresas",
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text("Nova Empresa"),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              child: state.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(
                  child: Text(
                    "Erro: ${apiErrorMessage(e)}",
                    style: const TextStyle(color: AppTheme.errorColor),
                  ),
                ),
                data: (companies) {
                  if (companies.isEmpty) {
                    return const Center(
                      child: Text("Nenhuma empresa cadastrada."),
                    );
                  }
                  return DataTable2(
                    columns: const [
                      DataColumn2(label: Text("Nome"), size: ColumnSize.L),
                      DataColumn2(label: Text("Endereço"), size: ColumnSize.M),
                      DataColumn2(label: Text("Telefone"), size: ColumnSize.M),
                      DataColumn2(
                        label: Text("Ações"),
                        size: ColumnSize.S,
                        numeric: true,
                      ),
                    ],
                    rows: companies.map((company) {
                      return DataRow(
                        cells: [
                          DataCell(Text(company.name)),
                          DataCell(Text(company.address)),
                          DataCell(Text(company.telephone)),
                          DataCell(
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: AppTheme.primaryColor,
                                  ),
                                  onPressed: () =>
                                      _showForm(context, ref, company: company),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showForm(BuildContext context, WidgetRef ref, {Company? company}) {
    final nameCtrl = TextEditingController(text: company?.name ?? '');
    final addressCtrl = TextEditingController(text: company?.address ?? '');
    final telephoneCtrl = TextEditingController(text: company?.telephone ?? '');
    final isEdit = company != null;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEdit ? "Editar Empresa" : "Nova Empresa"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Nome"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: addressCtrl,
                decoration: const InputDecoration(labelText: "Endereço"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: telephoneCtrl,
                decoration: const InputDecoration(labelText: "Telefone"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text("O nome é obrigatório.")),
                  );
                  return;
                }
                if (addressCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text("O endereço é obrigatório.")),
                  );
                  return;
                }
                if (telephoneCtrl.text.trim().isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text("O telefone é obrigatório.")),
                  );
                  return;
                }
                final newCompany = Company(
                  id: company?.id,
                  name: nameCtrl.text.trim(),
                  address: addressCtrl.text.trim(),
                  telephone: telephoneCtrl.text.trim(),
                );
                try {
                  if (isEdit) {
                    await ref.read(companyProvider.notifier).update(newCompany);
                  } else {
                    await ref.read(companyProvider.notifier).add(newCompany);
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(
                      ctx,
                    ).showSnackBar(SnackBar(content: Text("Erro: $e")));
                  }
                }
              },
              child: const Text("Salvar"),
            ),
          ],
        );
      },
    );
  }
}
