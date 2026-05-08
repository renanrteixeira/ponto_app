import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:data_table_2/data_table_2.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart';
import 'package:file_saver/file_saver.dart';
import '../../shared/layout.dart';
import '../../core/theme.dart';
import '../employees/employee_provider.dart';
import '../hour/hour_provider.dart';
import '../auth/auth_controller.dart';

class MonthlyReportPage extends ConsumerStatefulWidget {
  const MonthlyReportPage({super.key});

  @override
  ConsumerState<MonthlyReportPage> createState() => _MonthlyReportPageState();
}

class _MonthlyReportPageState extends ConsumerState<MonthlyReportPage> {
  int selectedYear = DateTime.now().year;
  final _nameCtrl = TextEditingController();
  bool _onlyActive = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  static const _monthLabels = [
    'Jan',
    'Fev',
    'Mar',
    'Abr',
    'Mai',
    'Jun',
    'Jul',
    'Ago',
    'Set',
    'Out',
    'Nov',
    'Dez',
  ];

  @override
  Widget build(BuildContext context) {
    final employeesState = ref.watch(employeeProvider);
    final hoursState = ref.watch(hourProvider);

    return BaseLayout(
      title: "Relatório Mensal",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilters(),
          const SizedBox(height: 16),
          Expanded(
            child: Card(
              child: (employeesState.isLoading || hoursState.isLoading)
                  ? const Center(child: CircularProgressIndicator())
                  : (employeesState.hasError || hoursState.hasError)
                  ? const Center(
                      child: Text(
                        "Erro ao carregar dados.",
                        style: TextStyle(color: AppTheme.errorColor),
                      ),
                    )
                  : _buildTable(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Text("Ano:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 16),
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
            const SizedBox(width: 24),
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
          ],
        ),
      ),
    );
  }

  Widget _buildTable() {
    final api = ref.read(apiProvider);
    final companyId = api.currentCompanyId;
    final nameQuery = _nameCtrl.text.toLowerCase().trim();
    final employees = (ref.read(employeeProvider).value ?? [])
        .where((e) => e.companyId == companyId)
        .where((e) => nameQuery.isEmpty ||
            e.name.toLowerCase().contains(nameQuery))
        .toList();
    final hours = ref.read(hourProvider).value ?? [];

    final reportData = <Map<String, dynamic>>[];

    for (var emp in employees) {
      final monthlyMinutes = List<int>.filled(12, 0);
      int totalMinutes = 0;

      for (final hour in hours) {
        if (hour.employeeId != emp.id) continue;

        final balance = _balanceMinutesForTotal(
          hour.balance,
          hour.isNegative,
        );

        totalMinutes += balance;

        if (hour.date.year == selectedYear) {
          monthlyMinutes[hour.date.month - 1] += balance;
        }
      }

      reportData.add({
        "employee": emp.name,
        "status": emp.status,
        "months": monthlyMinutes,
        "total": totalMinutes,
      });
    }

    if (reportData.isEmpty) {
      return const Center(
        child: Text("Nenhum dado para o período selecionado."),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text("PDF"),
              onPressed: () => _exportPdf(reportData),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.print),
              label: const Text("Imprimir"),
              onPressed: () => _exportPdf(reportData, printDoc: true),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              icon: const Icon(Icons.table_chart),
              label: const Text("Excel"),
              onPressed: () => _exportExcel(reportData),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: DataTable2(
            minWidth: 1500,
            columns: [
              const DataColumn2(label: Text("Funcionário"), size: ColumnSize.L),
              ..._monthLabels.map(
                (month) => DataColumn2(
                  label: Text(month),
                  size: ColumnSize.S,
                  numeric: true,
                ),
              ),
              const DataColumn2(
                label: Text("Total"),
                size: ColumnSize.S,
                numeric: true,
              ),
            ],
            rows: reportData
                .where((d) => !_onlyActive || d["status"] == "A")
                .map((data) {
              return DataRow(
                cells: [
                  DataCell(Text(data["employee"])),
                  ...(data["months"] as List<int>).map(
                    (monthMinutes) =>
                        DataCell(Text(_formatMinutes(monthMinutes))),
                  ),
                  DataCell(Text(_formatMinutes(data["total"] as int))),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Future<void> _exportPdf(
    List<Map<String, dynamic>> reportData, {
    bool printDoc = false,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context context) => pw.Column(
          children: [
            pw.Text(
              'Relatorio Mensal - $selectedYear',
              style: const pw.TextStyle(fontSize: 24),
            ),
            pw.SizedBox(height: 20),
            pw.TableHelper.fromTextArray(
              headers: ['Funcionario', ..._monthLabels, 'Total'],
              data: reportData
                  .where((e) => !_onlyActive || e["status"] == "A")
                  .map((e) {
                final months = e['months'] as List<int>;
                return [
                  e['employee'].toString(),
                  ...months.map(_formatMinutes),
                  _formatMinutes(e['total'] as int),
                ];
              }).toList(),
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
        filename: 'relatorio_mensal_$selectedYear.pdf',
      );
    }
  }

  Future<void> _exportExcel(List<Map<String, dynamic>> reportData) async {
    var excel = Excel.createExcel();
    var sheet = excel['Sheet1'];
    sheet.appendRow(['Funcionario', ..._monthLabels, 'Total']);
    for (var row in reportData.where((d) => !_onlyActive || d["status"] == "A")) {
      final months = row['months'] as List<int>;
      sheet.appendRow([
        row['employee'].toString(),
        ...months.map(_formatMinutes),
        _formatMinutes(row['total'] as int),
      ]);
    }

    var fileBytes = excel.save();
    if (fileBytes != null) {
      await FileSaver.instance.saveFile(
        name: 'relatorio_mensal_$selectedYear',
        bytes: Uint8List.fromList(fileBytes),
        fileExtension: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
    }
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
}
