import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:intl/intl.dart';
import '../../core/error_helper.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import 'hour_provider.dart';
import 'hour_model.dart';
import '../employees/employee_provider.dart';
import '../typedate/typedate_provider.dart';
import '../typedate/typedate_model.dart';
import '../auth/auth_controller.dart';
import '../company/company_controller.dart';
import '../employees/employee_model.dart';

class HourPage extends ConsumerStatefulWidget {
  const HourPage({super.key});

  @override
  ConsumerState<HourPage> createState() => _HourPageState();
}

class _HourPageState extends ConsumerState<HourPage> {
  final _nameCtrl = TextEditingController();
  DateTime? _selectedDate;
  bool _onlyActive = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(currentCompanyProvider, (prev, next) {
      if (prev?.id != next?.id) {
        ref.read(hourProvider.notifier).fetch();
      }
    });
    final state = ref.watch(hourProvider);
    final employees = ref.watch(employeeProvider).value ?? [];
    ref.watch(typeDateProvider);
    final fmt = DateFormat('dd/MM/yyyy');
    final companyId = ref.read(apiProvider).currentCompanyId;
    final companyEmployeeIds = companyId != null
        ? employees
            .where((e) => e.companyId == companyId)
            .map((e) => e.id)
            .toSet()
        : null;

    final nameQuery = _nameCtrl.text.toLowerCase().trim();

    return BaseLayout(
      title: "Horas Registradas",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    hintText: "Filtrar por funcionário",
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 160,
                child: TextField(
                  readOnly: true,
                  controller: TextEditingController(
                    text: _selectedDate != null
                        ? fmt.format(_selectedDate!)
                        : '',
                  ),
                  decoration: const InputDecoration(
                    hintText: "Filtrar por data",
                    prefixIcon: Icon(Icons.calendar_today),
                    isDense: true,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() => _selectedDate = picked);
                    }
                  },
                ),
              ),
              if (_selectedDate != null || _nameCtrl.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _nameCtrl.clear();
                      _selectedDate = null;
                    });
                  },
                ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text("Ativos"),
                selected: _onlyActive,
                onSelected: (v) => setState(() => _onlyActive = v),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showForm(context, ref),
                icon: const Icon(Icons.add),
                label: const Text("Registrar Horário"),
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
                data: (hours) {
                  final activeEmployeeIds = _onlyActive
                      ? employees
                          .where((e) => e.status == 'A')
                          .map((e) => e.id)
                          .toSet()
                      : null;
                  var filtered = hours;
                  if (companyEmployeeIds != null) {
                    filtered = filtered
                        .where((h) =>
                            companyEmployeeIds.contains(h.employeeId))
                        .toList();
                  }
                  if (activeEmployeeIds != null) {
                    filtered = filtered
                        .where((h) => activeEmployeeIds.contains(h.employeeId))
                        .toList();
                  }
                  if (nameQuery.isNotEmpty) {
                    filtered = filtered
                        .where((h) =>
                            h.employee?.name
                                .toLowerCase()
                                .contains(nameQuery) ??
                            false)
                        .toList();
                  }
                  if (_selectedDate != null) {
                    filtered = filtered
                        .where((h) =>
                            h.date.year == _selectedDate!.year &&
                            h.date.month == _selectedDate!.month &&
                            h.date.day == _selectedDate!.day)
                        .toList();
                  }
                  if (filtered.isEmpty) {
                    return const Center(
                      child: Text("Nenhum registro encontrado."),
                    );
                  }
                  return DataTable2(
                    columns: const [
                      DataColumn2(
                        label: Text("Funcionário"),
                        size: ColumnSize.L,
                      ),
                      DataColumn2(label: Text("Data"), size: ColumnSize.M),
                      DataColumn2(label: Text("Tipo"), size: ColumnSize.M),
                      DataColumn2(label: Text("Manhã"), size: ColumnSize.M),
                      DataColumn2(label: Text("Tarde"), size: ColumnSize.M),
                      DataColumn2(label: Text("Extra"), size: ColumnSize.M),
                      DataColumn2(label: Text("Saldo"), size: ColumnSize.S),
                      DataColumn2(
                        label: Text("Ações"),
                        size: ColumnSize.S,
                        numeric: true,
                      ),
                    ],
                    rows: filtered.map((hour) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(hour.employee?.name ?? hour.employeeId),
                          ),
                          DataCell(Text(fmt.format(hour.date))),
                          DataCell(
                            Text(hour.typeDate?.name ?? hour.typeDateId),
                          ),
                          DataCell(
                            Text("${hour.enterMorning} - ${hour.exitMorning}"),
                          ),
                          DataCell(
                            Text(
                              "${hour.enterAfternoon} - ${hour.exitAfternoon}",
                            ),
                          ),
                          DataCell(
                            Text(
                              "${hour.enterOvertime} - ${hour.exitOvertime}",
                            ),
                          ),
                          DataCell(Text(hour.balance)),
                          DataCell(
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: AppTheme.errorColor,
                                  ),
                                  onPressed: () =>
                                      _confirmDelete(context, ref, hour.id!),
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

  void _showForm(BuildContext context, WidgetRef ref) {
    final companyId = ref.read(apiProvider).currentCompanyId;
    final employees = (ref.read(employeeProvider).value ?? [])
        .where((e) => e.companyId == companyId)
        .toList();
    final typeDates = ref.read(typeDateProvider).value ?? [];

    showDialog(
      context: context,
      builder: (_) =>
          _HourFormDialog(employees: employees, typeDates: typeDates, ref: ref),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Excluir Registro"),
        content: const Text(
          "Tem certeza que deseja excluir este registro de hora?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () async {
              try {
                await ref.read(hourProvider.notifier).delete(id);
                if (ctx.mounted) Navigator.pop(ctx);
              } catch (e) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(
                    ctx,
                  ).showSnackBar(SnackBar(content: Text("Erro: ${apiErrorMessage(e)}")));
                }
              }
            },
            child: const Text("Excluir"),
          ),
        ],
      ),
    );
  }
}

class _HourFormDialog extends StatefulWidget {
  final List<Employee> employees;
  final List<TypeDate> typeDates;
  final WidgetRef ref;

  const _HourFormDialog({
    required this.employees,
    required this.typeDates,
    required this.ref,
  });

  @override
  State<_HourFormDialog> createState() => _HourFormDialogState();
}

class _HourFormDialogState extends State<_HourFormDialog> {
  final _searchCtrl = TextEditingController();
  bool _showResults = false;
  Employee? _selectedEmployee;
  String? _typeDateId;
  late DateTime _selectedDate;

  late final _dateCtrl = TextEditingController(
    text: DateFormat('dd/MM/yyyy').format(_selectedDate),
  );
  final _enterMorningCtrl = TextEditingController(text: '08:00:00');
  final _exitMorningCtrl = TextEditingController(text: '12:00:00');
  final _enterAfternoonCtrl = TextEditingController(text: '13:00:00');
  final _exitAfternoonCtrl = TextEditingController(text: '17:00:00');
  final _enterOvertimeCtrl = TextEditingController(text: '00:00:00');
  final _exitOvertimeCtrl = TextEditingController(text: '00:00:00');

  @override
  void initState() {
    super.initState();
    if (widget.employees.isNotEmpty) {
      _selectedEmployee = widget.employees.first;
    }
    _typeDateId = widget.typeDates.isNotEmpty
        ? widget.typeDates.first.id
        : null;
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _dateCtrl.dispose();
    _enterMorningCtrl.dispose();
    _exitMorningCtrl.dispose();
    _enterAfternoonCtrl.dispose();
    _exitAfternoonCtrl.dispose();
    _enterOvertimeCtrl.dispose();
    _exitOvertimeCtrl.dispose();
    super.dispose();
  }

  List<Employee> _filteredEmployees() {
    final query = _searchCtrl.text.toLowerCase().trim();
    if (query.isEmpty) return widget.employees.take(10).toList();
    return widget.employees
        .where((e) => e.name.toLowerCase().contains(query))
        .take(10)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Dialog(
      child: Container(
        constraints: BoxConstraints(maxWidth: screenWidth * 0.5),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DefaultTextStyle(
                  style: Theme.of(context).textTheme.headlineSmall!,
                  child: const Text("Registrar Horário"),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText:
                        _selectedEmployee?.name ?? "Pesquisar funcionário",
                    suffixIcon: const Icon(Icons.search),
                  ),
                  onChanged: (_) => setState(
                    () => _showResults = _searchCtrl.text.isNotEmpty,
                  ),
                  onTap: () => setState(() => _showResults = true),
                ),
                if (_showResults)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 200),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(4),
                      ),
                    ),
                    child: _filteredEmployees().isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: Text('Nenhum resultado encontrado.'),
                          )
                        : ListView(
                            shrinkWrap: true,
                            children: _filteredEmployees()
                                .map(
                                  (emp) => ListTile(
                                    dense: true,
                                    selected: _selectedEmployee?.id == emp.id,
                                    title: Text(
                                      emp.name,
                                      style: TextStyle(
                                        fontWeight:
                                            _selectedEmployee?.id == emp.id
                                            ? FontWeight.bold
                                            : null,
                                      ),
                                    ),
                                    onTap: () {
                                      _searchCtrl.clear();
                                      _showResults = false;
                                      _selectedEmployee = emp;
                                      setState(() {});
                                    },
                                  ),
                                )
                                .toList(),
                          ),
                  ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _typeDateId,
                  decoration: const InputDecoration(labelText: "Tipo de Data"),
                  items: widget.typeDates
                      .map(
                        (typeDate) => DropdownMenuItem(
                          value: typeDate.id,
                          child: Text(typeDate.name),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _typeDateId = value),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _dateCtrl,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: "Data",
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  onTap: () async {
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(1950),
                      lastDate: DateTime(DateTime.now().year + 10),
                    );

                    if (pickedDate == null || !context.mounted) return;

                    setState(() {
                      _selectedDate = pickedDate;
                      _dateCtrl.text = DateFormat(
                        'dd/MM/yyyy',
                      ).format(pickedDate);
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _enterMorningCtrl,
                  decoration: const InputDecoration(labelText: "Entrada Manhã"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _exitMorningCtrl,
                  decoration: const InputDecoration(labelText: "Saída Manhã"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _enterAfternoonCtrl,
                  decoration: const InputDecoration(labelText: "Entrada Tarde"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _exitAfternoonCtrl,
                  decoration: const InputDecoration(labelText: "Saída Tarde"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _enterOvertimeCtrl,
                  decoration: const InputDecoration(labelText: "Entrada Extra"),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _exitOvertimeCtrl,
                  decoration: const InputDecoration(labelText: "Saída Extra"),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancelar"),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (_selectedEmployee == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Selecione um funcionário."),
                            ),
                          );
                          return;
                        }
                        if (_typeDateId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Selecione o tipo de data."),
                            ),
                          );
                          return;
                        }
                        final timeRegex = RegExp(r'^\d{2}:\d{2}:\d{2}$');
                        final timeFields = {
                          "Entrada Manhã": _enterMorningCtrl.text,
                          "Saída Manhã": _exitMorningCtrl.text,
                          "Entrada Tarde": _enterAfternoonCtrl.text,
                          "Saída Tarde": _exitAfternoonCtrl.text,
                          "Entrada Extra": _enterOvertimeCtrl.text,
                          "Saída Extra": _exitOvertimeCtrl.text,
                        };
                        for (final entry in timeFields.entries) {
                          if (!timeRegex.hasMatch(entry.value)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Formato inválido em '${entry.key}'. Use HH:mm:ss.",
                                ),
                              ),
                            );
                            return;
                          }
                        }
                        final newHour = Hour(
                          employeeId: _selectedEmployee!.id!,
                          date: _selectedDate,
                          typeDateId: _typeDateId!,
                          enterMorning: _enterMorningCtrl.text,
                          exitMorning: _exitMorningCtrl.text,
                          enterAfternoon: _enterAfternoonCtrl.text,
                          exitAfternoon: _exitAfternoonCtrl.text,
                          enterOvertime: _enterOvertimeCtrl.text,
                          exitOvertime: _exitOvertimeCtrl.text,
                        );
                        try {
                          await widget.ref
                              .read(hourProvider.notifier)
                              .add(newHour);
                          if (context.mounted) Navigator.pop(context);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(SnackBar(content: Text("Erro: ${apiErrorMessage(e)}")));
                          }
                        }
                      },
                      child: const Text("Salvar"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
