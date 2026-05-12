import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:intl/intl.dart';
import '../../core/error_helper.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import '../auth/auth_controller.dart';
import '../company/company_controller.dart';
import '../role/role_provider.dart';
import 'employee_provider.dart';
import 'employee_model.dart';

class EmployeePage extends ConsumerStatefulWidget {
  const EmployeePage({super.key});

  @override
  ConsumerState<EmployeePage> createState() => _EmployeePageState();
}

class _EmployeePageState extends ConsumerState<EmployeePage> {
  final _nameCtrl = TextEditingController();
  bool _onlyActive = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.read(currentUserProvider);
    if (currentUser?.admin != 'S') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, "/dashboard");
        }
      });
      return const SizedBox.shrink();
    }

    ref.listen(currentCompanyProvider, (prev, next) {
      if (prev?.id != next?.id) {
        ref.read(employeeProvider.notifier).fetch();
      }
    });
    final state = ref.watch(employeeProvider);
    ref.watch(roleProvider);
    final fmt = DateFormat('dd/MM/yyyy');
    final companyId = ref.read(apiProvider).currentCompanyId;
    final nameQuery = _nameCtrl.text.toLowerCase().trim();

    return BaseLayout(
      title: "Funcionários",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    hintText: "Filtrar por nome",
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              if (_nameCtrl.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _nameCtrl.clear()),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text("Ativos"),
                selected: _onlyActive,
                onSelected: (v) => setState(() => _onlyActive = v),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showForm(context),
                icon: const Icon(Icons.add),
                label: const Text("Novo Funcionário"),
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
                data: (employees) {
                  final filtered = companyId != null
                      ? employees
                          .where((e) => e.companyId == companyId)
                          .toList()
                      : employees;
                  final filteredByName = nameQuery.isNotEmpty
                      ? filtered
                          .where((e) =>
                              e.name.toLowerCase().contains(nameQuery))
                          .toList()
                      : filtered;
                  final result = _onlyActive
                      ? filteredByName
                          .where((e) => e.status == 'A')
                          .toList()
                      : filteredByName;
                  if (result.isEmpty) {
                    return const Center(
                      child: Text("Nenhum funcionário cadastrado."),
                    );
                  }
                  return DataTable2(
                    columns: const [
                      DataColumn2(label: Text("Nome"), size: ColumnSize.L),
                      DataColumn2(label: Text("Admissão"), size: ColumnSize.M),
                      DataColumn2(label: Text("Cargo"), size: ColumnSize.M),
                      DataColumn2(label: Text("Status"), size: ColumnSize.S),
                      DataColumn2(
                        label: Text("Ações"),
                        size: ColumnSize.S,
                        numeric: true,
                      ),
                    ],
                    rows: result.map((employee) {
                      return DataRow(
                        cells: [
                          DataCell(Text(employee.name)),
                          DataCell(Text(fmt.format(employee.admission))),
                          DataCell(
                            Text(employee.role?.name ?? employee.roleId ?? ''),
                          ),
                          DataCell(Text(
                            employee.status == 'A' ? "Ativo" : "Inativo",
                          )),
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
                                    employee: employee,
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

  void _showForm(BuildContext context, {Employee? employee}) {
    final nameCtrl = TextEditingController(text: employee?.name ?? '');
    var selectedAdmission = employee?.admission ?? DateTime.now();
    final admissionCtrl = TextEditingController(
      text: DateFormat('dd/MM/yyyy').format(selectedAdmission),
    );
    var gender = employee?.gender ?? 'M';
    var status = employee?.status ?? 'A';
    var roleId = employee?.roleId ?? employee?.role?.id;
    final isEdit = employee != null;
    final roles = ref.read(roleProvider).value ?? [];
    if (roleId != null && !roles.any((role) => role.id == roleId)) {
      roleId = null;
    }

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setState) {
            return AlertDialog(
              title: Text(isEdit ? "Editar Funcionário" : "Novo Funcionário"),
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
                      controller: admissionCtrl,
                      readOnly: true,
                      decoration: const InputDecoration(
                        labelText: "Admissão",
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: ctx,
                          initialDate: selectedAdmission,
                          firstDate: DateTime(1950),
                          lastDate: DateTime(DateTime.now().year + 10),
                        );

                        if (pickedDate == null || !ctx.mounted) return;

                        setState(() {
                          selectedAdmission = pickedDate;
                          admissionCtrl.text = DateFormat(
                            'dd/MM/yyyy',
                          ).format(pickedDate);
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: roleId,
                      decoration: const InputDecoration(labelText: "Cargo"),
                      items: roles
                          .map(
                            (role) => DropdownMenuItem(
                              value: role.id,
                              child: Text(role.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => setState(() => roleId = value),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: gender,
                      decoration: const InputDecoration(labelText: "Gênero"),
                      items: const [
                        DropdownMenuItem(value: 'M', child: Text("Masculino")),
                        DropdownMenuItem(value: 'F', child: Text("Feminino")),
                      ],
                      onChanged: (value) =>
                          setState(() => gender = value ?? 'M'),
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
                    if (roleId == null) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        const SnackBar(
                          content: Text("Selecione um cargo."),
                        ),
                      );
                      return;
                    }
                    final newEmployee = Employee(
                      id: employee?.id,
                      name: nameCtrl.text.trim(),
                      admission: selectedAdmission,
                      gender: gender,
                      status: status,
                      roleId: roleId,
                      companyId: employee?.companyId ?? employee?.company?.id,
                    );
                    try {
                      if (isEdit) {
                        await ref
                            .read(employeeProvider.notifier)
                            .update(newEmployee);
                      } else {
                        await ref
                            .read(employeeProvider.notifier)
                            .add(newEmployee);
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
