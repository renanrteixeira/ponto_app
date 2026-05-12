import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import '../../core/error_helper.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import '../auth/auth_controller.dart';
import 'user_provider.dart';
import 'user_model.dart';

class UserPage extends ConsumerWidget {
  const UserPage({super.key});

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

    final state = ref.watch(userListProvider);

    return BaseLayout(
      title: "Usuários",
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text("Novo Usuário"),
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
                    "Erro: $e",
                    style: const TextStyle(color: AppTheme.errorColor),
                  ),
                ),
                data: (users) {
                  if (users.isEmpty) {
                    return const Center(
                      child: Text("Nenhum usuário cadastrado."),
                    );
                  }
                  return DataTable2(
                    columns: const [
                      DataColumn2(label: Text("Nome"), size: ColumnSize.L),
                      DataColumn2(label: Text("Username"), size: ColumnSize.M),
                      DataColumn2(label: Text("Email"), size: ColumnSize.L),
                      DataColumn2(label: Text("Admin"), size: ColumnSize.S),
                      DataColumn2(label: Text("Status"), size: ColumnSize.S),
                      DataColumn2(
                        label: Text("Ações"),
                        size: ColumnSize.S,
                        numeric: true,
                      ),
                    ],
                    rows: users.map((user) {
                      return DataRow(
                        cells: [
                          DataCell(Text(user.name)),
                          DataCell(Text(user.username)),
                          DataCell(Text(user.email)),
                          DataCell(Text(user.admin == 'S' ? "Sim" : "Não")),
                          DataCell(
                            Text(user.status == 'A' ? "Ativo" : "Inativo"),
                          ),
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
                                      _showForm(context, ref, user: user),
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

  void _showForm(BuildContext context, WidgetRef ref, {User? user}) {
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final emailCtrl = TextEditingController(text: user?.email ?? '');
    final usernameCtrl = TextEditingController(text: user?.username ?? '');
    final passCtrl = TextEditingController();
    var admin = user?.admin ?? 'N';
    var status = user?.status ?? 'A';
    final isEdit = user != null;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Text(isEdit ? "Editar Usuário" : "Novo Usuário"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: "Nome"),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailCtrl,
                      decoration: const InputDecoration(labelText: "Email"),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: usernameCtrl,
                      decoration: const InputDecoration(labelText: "Username"),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Senha",
                        helperText: "Deixe em branco para manter a atual",
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: admin,
                      decoration: const InputDecoration(labelText: "Admin"),
                      items: const [
                        DropdownMenuItem(value: 'N', child: Text("Não")),
                        DropdownMenuItem(value: 'S', child: Text("Sim")),
                      ],
                      onChanged: (value) =>
                          setState(() => admin = value ?? 'N'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: status,
                      decoration: const InputDecoration(labelText: "Status"),
                      items: const [
                        DropdownMenuItem(value: 'A', child: Text("Ativo")),
                        DropdownMenuItem(value: 'I', child: Text("Inativo")),
                      ],
                      onChanged: (value) =>
                          setState(() => status = value ?? 'A'),
                    ),
                  ],
                ),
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
                    if (emailCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text("O email é obrigatório."),
                        ),
                      );
                      return;
                    }
                    if (usernameCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text("O username é obrigatório."),
                        ),
                      );
                      return;
                    }
                    final newUser = User(
                      id: user?.id,
                      name: nameCtrl.text.trim(),
                      email: emailCtrl.text.trim(),
                      username: usernameCtrl.text.trim(),
                      password: passCtrl.text.isNotEmpty ? passCtrl.text : null,
                      admin: admin,
                      status: status,
                    );
                    try {
                      if (isEdit) {
                        await ref
                            .read(userListProvider.notifier)
                            .update(newUser);
                      } else {
                        await ref.read(userListProvider.notifier).add(newUser);
                      }
                      if (ctx.mounted) Navigator.pop(ctx);
                    } catch (e) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(
                          ctx,
                        ).showSnackBar(SnackBar(content: Text("Erro: ${apiErrorMessage(e)}")));
                      }
                    }
                  },
                  child: const Text("Salvar"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
