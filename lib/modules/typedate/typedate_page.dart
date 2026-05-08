import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import '../../core/error_helper.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import 'typedate_provider.dart';
import 'typedate_model.dart';

class TypeDatePage extends ConsumerWidget {
  const TypeDatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(typeDateProvider);

    return BaseLayout(
      title: "Tipos de Data",
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                onPressed: () => _showForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text("Novo Tipo"),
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
                data: (typeDates) {
                  if (typeDates.isEmpty) {
                    return const Center(child: Text("Nenhum tipo cadastrado."));
                  }
                  return DataTable2(
                    columns: const [
                      DataColumn2(label: Text("Nome"), size: ColumnSize.L),
                      DataColumn2(label: Text("Jornada"), size: ColumnSize.M),
                      DataColumn2(
                        label: Text("Fim de Semana"),
                        size: ColumnSize.M,
                      ),
                      DataColumn2(
                        label: Text("Ações"),
                        size: ColumnSize.S,
                        numeric: true,
                      ),
                    ],
                    rows: typeDates.map((typeDate) {
                      return DataRow(
                        cells: [
                          DataCell(Text(typeDate.name)),
                          DataCell(Text(typeDate.time)),
                          DataCell(
                            Text(typeDate.weekend == 'S' ? "Sim" : "Não"),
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
                                  onPressed: () => _showForm(
                                    context,
                                    ref,
                                    typeDate: typeDate,
                                  ),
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

  void _showForm(BuildContext context, WidgetRef ref, {TypeDate? typeDate}) {
    final nameCtrl = TextEditingController(text: typeDate?.name ?? '');
    final timeCtrl = TextEditingController(text: typeDate?.time ?? '08:00:00');
    var weekend = typeDate?.weekend ?? 'N';
    final isEdit = typeDate != null;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Text(isEdit ? "Editar Tipo" : "Novo Tipo"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: "Nome"),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: timeCtrl,
                    decoration: const InputDecoration(
                      labelText: "Jornada",
                      hintText: "HH:mm:ss",
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: weekend,
                    decoration: const InputDecoration(
                      labelText: "Fim de Semana",
                    ),
                    items: const [
                      DropdownMenuItem(value: 'N', child: Text("Não")),
                      DropdownMenuItem(value: 'S', child: Text("Sim")),
                    ],
                    onChanged: (value) =>
                        setState(() => weekend = value ?? 'N'),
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
                    if (!RegExp(r'^\d{2}:\d{2}:\d{2}$')
                        .hasMatch(timeCtrl.text)) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text(
                            "Formato de hora inválido. Use HH:mm:ss.",
                          ),
                        ),
                      );
                      return;
                    }
                    final newTypeDate = TypeDate(
                      id: typeDate?.id,
                      name: nameCtrl.text.trim(),
                      time: timeCtrl.text,
                      weekend: weekend,
                    );
                    try {
                      if (isEdit) {
                        await ref
                            .read(typeDateProvider.notifier)
                            .update(newTypeDate);
                      } else {
                        await ref
                            .read(typeDateProvider.notifier)
                            .add(newTypeDate);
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
      },
    );
  }
}
