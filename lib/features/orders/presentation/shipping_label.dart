import 'dart:typed_data';

import 'package:flutter/widgets.dart' show Locale;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The PDF the seller prints and sticks on the packages of [summary]
/// (scope 2.15): one A6 page per package, with the shop, the recipient, the
/// phone, the address, the order number, the package reference, the cash to
/// collect and "package i/n".
///
/// The built-in PDF font only draws Latin letters, so other letters (a name
/// typed in Arabic script) print as "?" until a Unicode font is bundled.
/// For the same reason, when the app is in Arabic the label is in French.
Future<Uint8List> shippingLabelsPdf(
  AppLocalizations appL10n,
  OrderSummary summary,
) {
  final l10n = appL10n.localeName.startsWith('ar')
      ? lookupAppLocalizations(const Locale('fr'))
      : appL10n;
  final order = summary.order;
  final delivery = order.delivery;
  final count = order.packageCount < 1 ? 1 : order.packageCount;
  final doc = pw.Document(title: formatOrderNumber(order.number));
  for (var i = 1; i <= count; i++) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a6,
        margin: const pw.EdgeInsets.all(16),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(_latin(l10n.labelFrom(summary.sellerName))),
            pw.Divider(),
            pw.Text(_latin(l10n.labelTo)),
            if (delivery != null) ...[
              pw.Text(
                _latin(delivery.recipientName),
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.Text(
                _latin([delivery.phone, ?delivery.secondPhone].join(' / ')),
                style: const pw.TextStyle(fontSize: 14),
              ),
              pw.Text(_latin(delivery.street)),
              pw.Text(
                _latin('${delivery.delegation}, ${delivery.governorate.label}'),
              ),
              if (delivery.instructions case final note?)
                pw.Text(_latin(note), style: const pw.TextStyle(fontSize: 9)),
            ],
            pw.Divider(),
            pw.Text(
              _latin(l10n.labelCod(formatMillimes(summary.totalMillimes))),
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            if (order.carrier case final carrier?)
              pw.Text(_latin([carrier, ?order.trackingNumber].join(' · '))),
            pw.Spacer(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.BarcodeWidget(
                  barcode: pw.Barcode.code128(),
                  data: shipmentRef(order, i),
                  width: 150,
                  height: 44,
                  textStyle: const pw.TextStyle(fontSize: 9),
                ),
                pw.Text(
                  _latin(l10n.labelPackage(i, count)),
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

/// Keeps what the built-in PDF font can draw (Latin-1) and turns the rest
/// into "?".
String _latin(String text) =>
    String.fromCharCodes(text.runes.map((r) => r <= 0xFF ? r : 0x3F));
