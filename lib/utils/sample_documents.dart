import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class SampleDocuments {
  /// Generates the sample official Swahili letter PDF matching the user's photo.
  static Future<Uint8List> generateOfficialLetterPdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header Center
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'JAMHURI YA MUUNGANO WA TANZANIA',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'OFISI YA WAZIRI WA MKUU',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'TAWALA ZA MIKOA NA SERIKALI ZA MITAA',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'HALMASHAURI YA WILAYA YA CHALINZE',
                      style: pw.TextStyle(
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      '(Barua zote ziandikwe kwa Mkurugenzi Mtendaji)',
                      style: const pw.TextStyle(
                        fontSize: 9,
                        fontStyle: pw.FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Reference and Date Row
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Kumb. Na. CDC/PF/4263/17',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  ),
                  pw.Text(
                    'Tarehe: 22/04/2026',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  ),
                ],
              ),

              pw.SizedBox(height: 15),

              // Addressee
              pw.Text('Ivan Geofrey Mushumbusi,', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Afisa Tehama II,', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('S.L.P 65,', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('CHALINZE.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),

              pw.SizedBox(height: 10),

              pw.Row(
                children: [
                  pw.Text('K.K   ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Mkuu wa Kitengo cha Tehama', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('S.L.P 65', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('CHALINZE.', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 15),

              // Subject Title
              pw.Center(
                child: pw.Text(
                  'YAH: KUAZIMWA KWA MUDA KATIKA OFISI YA NIDA CHALINZE',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                  ),
                ),
              ),

              pw.SizedBox(height: 12),

              // Body text
              pw.Text(
                'Husika na somo tajwa hapo juu.',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 8),

              pw.Text(
                '2. Ofisi ya Mkurugenzi Mtendaji (W) imepokea barua yenye Kumb. Na NIDA/CHL/02/26 ya tarehe 14/04/2026 kutoka Ofisi ya NIDA Chalinze, ikiomba kukuazima kwa muda ili kushiriki katika zoezi la usajili wa wananchi wa Halmashauri ya Wilaya ya Chalinze litakalofanyika mwishoni mwa mwezi April, 2026.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 8),

              pw.Text(
                '3. Kutokana na umuhimu wa zoezi hilo la kitaifa, umeidhinishwa kuazimwa kwa muda katika ofisi ya NIDA Chalinze kwa cheo chako cha Afisa Tehama Daraja la II kwa kipindi cha siku kumi na nane(18), kuanzia tarehe utakayoripoti rasmi kazini kulingana na ratiba itakayopangwa.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 8),

              pw.Text(
                '4. Kwa kuzingatia maelekezo hayo, unatakiwa kuripoti katika Ofisi ya NIDA Chalinze kwa ajili ya kushiriki kikamilifu katika utekelezaji wa zoezi la usajili wa wananchi ili kuwawezesha kupata Vitambulisho vya Taifa.',
                textAlign: pw.TextAlign.justify,
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 8),

              pw.Text(
                '5. Tunatarajia utatekeleza majukumu yako kwa ufanisi na weledi wa hali ya juu.',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 8),

              pw.Text(
                '6. Nakutakia utekelezaji mwema wa majukumu yako.',
                style: const pw.TextStyle(fontSize: 10),
              ),

              pw.SizedBox(height: 30),

              // Bottom signatory
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Container(
                      height: 25,
                      width: 150,
                      decoration: const pw.BoxDecoration(
                        border: pw.Border(bottom: pw.BorderSide(width: 0.5)),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Ramadhani Possi',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    ),
                    pw.Text(
                      'MKURUGENZI MTENDAJI WILAYA',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    ),
                    pw.Text(
                      'CHALINZE',
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                    ),
                  ],
                ),
              ),

              pw.Spacer(),

              // Footer line
              pw.Divider(thickness: 0.5),
              pw.Text(
                'S.L.P 65, CHALINZE 114 Barabara ya Morogoro, 61315 Chalinze Pwani. Simu: +023 32935403, Nukushi: 023 32935402',
                style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
                textAlign: pw.TextAlign.center,
              ),
              pw.Text(
                'Barua pepe: ded@chalinzedc.go.tz  Tovuti: www.chalinzedc.go.tz',
                style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
                textAlign: pw.TextAlign.center,
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }
}
