import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import '../employees/employee_provider.dart';
import '../hour/hour_provider.dart';
import '../company/company_provider.dart';
import '../auth/auth_controller.dart';
import '../employees/employee_model.dart';
import '../typedate/typedate_provider.dart';

class IndividualReportPage extends ConsumerStatefulWidget {
  const IndividualReportPage({super.key});

  @override
  ConsumerState<IndividualReportPage> createState() =>
      _IndividualReportPageState();
}

class _IndividualReportPageState extends ConsumerState<IndividualReportPage> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  Employee? selectedEmployee;
  final _searchCtrl = TextEditingController();
  bool _showEmployeeResults = false;
  bool _onlyActive = true;

  List<Employee> _employeesForCompany(List<Employee> employees) {
    final companyId = ref.read(apiProvider).currentCompanyId;
    return employees.where((e) => e.companyId == companyId).toList();
  }

  List<Employee> _filteredEmployees(List<Employee> employees) {
    final query = _searchCtrl.text.toLowerCase().trim();
    if (query.isEmpty) return employees.take(10).toList();
    return employees
        .where((e) => e.name.toLowerCase().contains(query))
        .take(10)
        .toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final employeesState = ref.watch(employeeProvider);
    final hoursState = ref.watch(hourProvider);
    final companyState = ref.watch(companyProvider);

    return BaseLayout(
      title: "Relatório Individual",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilters(
            _employeesForCompany(employeesState.value ?? [])
                .where((e) => !_onlyActive || e.status == 'A')
                .toList(),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              color: Colors.white,
              child:
                  (employeesState.isLoading ||
                      hoursState.isLoading ||
                      companyState.isLoading)
                  ? const Center(child: CircularProgressIndicator())
                  : (employeesState.hasError ||
                        hoursState.hasError ||
                        companyState.hasError)
                  ? const Center(
                      child: Text(
                        "Erro ao carregar dados.",
                        style: TextStyle(color: AppTheme.errorColor),
                      ),
                    )
                  : selectedEmployee == null
                  ? const Center(child: Text("Selecione um funcionário."))
                  : _buildDocument(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(List<Employee> employees) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Text(
              "Período:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 16),
            DropdownButton<int>(
              value: selectedMonth,
              items: List.generate(12, (i) => i + 1)
                  .map(
                    (m) => DropdownMenuItem(
                      value: m,
                      child: Text(m.toString().padLeft(2, '0')),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => selectedMonth = val);
              },
            ),
            const SizedBox(width: 8),
            const Text("/"),
            const SizedBox(width: 8),
            DropdownButton<int>(
              value: selectedYear,
              items: List.generate(10, (i) => DateTime.now().year - 5 + i)
                  .map(
                    (y) =>
                        DropdownMenuItem(value: y, child: Text(y.toString())),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => selectedYear = val);
              },
            ),
            const SizedBox(width: 16),
            FilterChip(
              label: const Text("Ativos"),
              selected: _onlyActive,
              onSelected: (v) {
                setState(() {
                  _onlyActive = v;
                  if (v && selectedEmployee?.status != 'A') {
                    selectedEmployee = null;
                  }
                });
              },
            ),
            const SizedBox(width: 16),
            const Text(
              "Funcionário:",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: selectedEmployee?.name ?? "Pesquisar...",
                      suffixIcon: const Icon(Icons.search),
                      isDense: true,
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(
                          () => _showEmployeeResults =
                              _searchCtrl.text.isNotEmpty,
                        ),
                    onTap: () =>
                        setState(() => _showEmployeeResults = true),
                  ),
                  Offstage(
                    offstage: !_showEmployeeResults,
                    child: Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(4),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                      child: _filteredEmployees(employees).isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text('Nenhum resultado encontrado.'),
                            )
                          : ListView(
                              shrinkWrap: true,
                              children: _filteredEmployees(employees)
                                  .map(
                                    (emp) => ListTile(
                                      dense: true,
                                      selected: selectedEmployee == emp,
                                      title: Text(
                                        emp.name,
                                        style: TextStyle(
                                          fontWeight:
                                              selectedEmployee == emp
                                                  ? FontWeight.bold
                                                  : null,
                                        ),
                                      ),
                                      onTap: () {
                                        _searchCtrl.clear();
                                        _showEmployeeResults = false;
                                        selectedEmployee = emp;
                                        setState(() {});
                                      },
                                    ),
                                  )
                                  .toList(),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _parseTimeToMinutes(String time) {
    final parts = time.split(':').map((p) => int.tryParse(p) ?? 0).toList();
    if (parts.isEmpty) return 0;
    return parts[0] * 60 + (parts.length > 1 ? parts[1] : 0);
  }

  String _formatMinutesDouble(double totalMinutes) {
    final isNegative = totalMinutes < 0;
    final absoluteMinutes = totalMinutes.abs();
    final hours = absoluteMinutes ~/ 60;
    final minutes = absoluteMinutes % 60;
    final formatted =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';
    return isNegative ? '-$formatted' : formatted;
  }

  Widget _buildDocument() {
    final hours = ref.read(hourProvider).value ?? [];
    final companies = ref.read(companyProvider).value ?? [];
    final typeDates = ref.read(typeDateProvider).value ?? [];
    final companyName = companies.isNotEmpty
        ? companies.first.name
        : "Empresa Fictícia LTDA";

    final empHours = hours.where((h) {
      return h.employeeId == selectedEmployee!.id &&
          h.date.month == selectedMonth &&
          h.date.year == selectedYear;
    }).toList();

    empHours.sort((a, b) {
      final dateComparison = a.date.compareTo(b.date);
      if (dateComparison != 0) return dateComparison;
      return a.enterMorning.compareTo(b.enterMorning);
    });

    final tdMap = {for (final td in typeDates) td.id: td};
    final fmtDate = DateFormat('dd/MM/yyyy');
    final rows = <DataRow>[];
    var totalMinutes = 0;
    var totalTypeDateMinutes = 0;
    var totalWorkedMinutes = 0.0;

    for (final hour in empHours) {
      final signedBalanceMinutes = _balanceMinutesForTotal(
        hour.balance,
        hour.isNegative,
      );
      totalMinutes += signedBalanceMinutes;

      final td = hour.typeDate ?? tdMap[hour.typeDateId];
      totalTypeDateMinutes += _parseTimeToMinutes(td?.time ?? '00:00:00');
      totalWorkedMinutes += hour.workedHours * 60;

      rows.add(
        DataRow(
          cells: [
            DataCell(Text(fmtDate.format(hour.date))),
            DataCell(Text(_formatTime(hour.enterMorning))),
            DataCell(Text(_formatTime(hour.exitMorning))),
            DataCell(Text(_formatTime(hour.enterAfternoon))),
            DataCell(Text(_formatTime(hour.exitAfternoon))),
            DataCell(Text(_formatTime(hour.enterOvertime))),
            DataCell(Text(_formatTime(hour.exitOvertime))),
            DataCell(Text(_formatBalance(hour.balance, hour.isNegative))),
          ],
        ),
      );
    }
    final grandTotal = _formatTotalBalance(totalMinutes);
    final typeDateTotal = _formatTotalBalance(totalTypeDateMinutes);
    final workedTotal = _formatMinutesDouble(totalWorkedMinutes);

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text("PDF"),
                onPressed: () => _exportPdf(
                  companyName, rows, grandTotal, typeDateTotal, workedTotal,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.print),
                label: const Text("Imprimir"),
                onPressed: () => _exportPdf(
                  companyName, rows, grandTotal, typeDateTotal, workedTotal,
                  printDoc: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            companyName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "Relatório de Ponto - $selectedMonth/$selectedYear",
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.black54),
          ),
          const SizedBox(height: 24),
          Text(
            "Funcionário: ${selectedEmployee!.name}",
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: DataTable2(
              headingRowColor: WidgetStateProperty.all(
                AppTheme.primaryColor.withValues(alpha: 0.1),
              ),
              columns: const [
                DataColumn2(label: Text("Data"), size: ColumnSize.M),
                DataColumn2(label: Text("Ent. Manhã"), size: ColumnSize.S),
                DataColumn2(label: Text("Saí. Manhã"), size: ColumnSize.S),
                DataColumn2(label: Text("Ent. Tarde"), size: ColumnSize.S),
                DataColumn2(label: Text("Saí. Tarde"), size: ColumnSize.S),
                DataColumn2(label: Text("Ent. Extra"), size: ColumnSize.S),
                DataColumn2(label: Text("Saí. Extra"), size: ColumnSize.S),
                DataColumn2(label: Text("Saldo"), size: ColumnSize.S),
              ],
              rows: rows,
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "Total do Mês: $grandTotal    Carga Horária: $typeDateTotal",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "Total de Horas Trabalhadas: ${workedTotal}h",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 64),
          Center(
            child: Column(
              children: [
                Container(width: 300, height: 1, color: Colors.black),
                const SizedBox(height: 8),
                Text("Assinatura - ${selectedEmployee!.name}"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(
    String companyName,
    List<DataRow> rows,
    String grandTotal,
    String typeDateTotal,
    String workedTotal, {
    bool printDoc = false,
  }) async {
    final pdf = pw.Document();

    final List<List<String>> tableData = [];
    for (var row in rows) {
      final cells = row.cells.map((c) => (c.child as Text).data ?? '').toList();
      tableData.add(cells);
    }

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              companyName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Text(
              'Relatorio de Ponto - $selectedMonth/$selectedYear',
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 18),
            ),
            pw.SizedBox(height: 24),
            pw.Text(
              'Funcionario: ${selectedEmployee!.name}',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: [
                'Data',
                'Ent. Manha',
                'Sai. Manha',
                'Ent. Tarde',
                'Sai. Tarde',
                'Ent. Extra',
                'Sai. Extra',
                'Saldo',
              ],
              data: tableData,
            ),
            pw.SizedBox(height: 16),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Total do Mes: $grandTotal    Carga Horaria: $typeDateTotal',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'Total de Horas Trabalhadas: ${workedTotal}h',
                style: pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ),
            pw.SizedBox(height: 64),
            pw.Center(
              child: pw.Column(
                children: [
                  pw.Container(
                    width: 300,
                    height: 1,
                    color: const PdfColor(0, 0, 0),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text('Assinatura - ${selectedEmployee!.name}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final bytes = await pdf.save();
    if (printDoc) {
      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => bytes);
    } else {
      await Printing.sharePdf(
        bytes: bytes,
        filename:
            'relatorio_individual_${selectedEmployee!.id}_${selectedMonth}_$selectedYear.pdf',
      );
    }
  }

  String _formatTime(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return value;
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }

  String _formatBalance(String balance, int isNegative) {
    final minutes = _parseBalanceMinutes(balance).abs();
    final formatted = _formatMinutes(minutes);

    if (minutes == 0) return formatted;
    return isNegative == 1 ? '-$formatted' : formatted;
  }

  int _balanceMinutesForTotal(String balance, int isNegative) {
    final minutes = _parseBalanceMinutes(balance).abs();
    return isNegative == 1 ? -minutes : minutes;
  }

  int _parseBalanceMinutes(String balance) {
    final normalized = balance.trim();
    if (normalized.isEmpty) return 0;

    final isNegative = normalized.startsWith('-');
    final time = isNegative ? normalized.substring(1) : normalized;
    final parts = time
        .split(':')
        .map((part) => int.tryParse(part) ?? 0)
        .toList();
    final hours = parts.isNotEmpty ? parts[0] : 0;
    final minutes = parts.length > 1 ? parts[1] : 0;
    final total = (hours * 60) + minutes;

    return isNegative ? -total : total;
  }

  String _formatMinutes(int totalMinutes) {
    final isNegative = totalMinutes < 0;
    final absoluteMinutes = totalMinutes.abs();
    final hours = absoluteMinutes ~/ 60;
    final minutes = absoluteMinutes % 60;
    final formatted =
        '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}';

    return isNegative ? '-$formatted' : formatted;
  }

  String _formatTotalBalance(int totalMinutes) {
    return '${_formatMinutes(totalMinutes)}h';
  }
}
