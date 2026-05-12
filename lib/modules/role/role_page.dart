import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import '../../core/error_helper.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import '../auth/auth_controller.dart';
import 'role_provider.dart';
import 'role_model.dart';

class RolePage extends ConsumerWidget {
  const RolePage({super.key});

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

    final state = ref.watch(roleProvider);

    return BaseLayout(
      title: "Cargos e Papéis",
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text("Novo Papel"),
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
                data: (roles) {
                  if (roles.isEmpty) {
                    return const Center(
                      child: Text("Nenhum papel cadastrado."),
                    );
                  }
                  return DataTable2(
                    columns: const [
                      DataColumn2(label: Text("Nome"), size: ColumnSize.L),
                      DataColumn2(
                        label: Text("Ações"),
                        size: ColumnSize.S,
                        numeric: true,
                      ),
                    ],
                    rows: roles.map((role) {
                      return DataRow(
                        cells: [
                          DataCell(Text(role.name)),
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
                                      _showForm(context, ref, role: role),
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

  void _showForm(BuildContext context, WidgetRef ref, {Role? role}) {
    final nameCtrl = TextEditingController(text: role?.name ?? '');
    final isEdit = role != null;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(isEdit ? "Editar Papel" : "Novo Papel"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: "Nome"),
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
                    const SnackBar(
                      content: Text("O nome é obrigatório."),
                    ),
                  );
                  return;
                }
                final newRole = Role(id: role?.id, name: nameCtrl.text.trim());
                try {
                  if (isEdit) {
                    await ref.read(roleProvider.notifier).update(newRole);
                  } else {
                    await ref.read(roleProvider.notifier).add(newRole);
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
