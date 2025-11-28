// femcare_plus/lib/services/data_export_service.dart
import 'package:pdf/widgets.dart' as pw;
import '../models/cycle_model.dart';
import '../utils/pdf_utils.dart'; // Maintenant utilisé

class DataExportService {
  Future<pw.Document> exportCyclesToPdf(List<CycleModel> cycles) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            children: cycles.map((cycle) => pw.Text(
              'Cycle: ${cycle.startDate.toString()} - Symptômes: ${cycle.symptoms.join(", ")}',
              style: PdfUtils.defaultTextStyle(), // Utilisation de PdfUtils
            )).toList(),
          );
        },
      ),
    );
    return pdf;
  }
}