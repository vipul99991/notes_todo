import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';
import '../models/note.dart';

class ShareService {
  static final ShareService _instance = ShareService._internal();
  factory ShareService() => _instance;
  ShareService._internal();

  // Share as plain text
  Future<void> shareAsText(Note note) async {
    final text = _formatNoteAsText(note);
    await Share.share(
      text,
      subject: note.title.isNotEmpty ? note.title : 'Shared Note',
    );
  }

  // Share multiple notes as text
  Future<void> shareMultipleAsText(List<Note> notes) async {
    final buffer = StringBuffer();
    buffer.writeln('📝 Shared Notes Collection');
    buffer.writeln('━' * 40);
    buffer.writeln();

    for (int i = 0; i < notes.length; i++) {
      buffer.writeln('${i + 1}. ${_formatNoteAsText(notes[i])}');
      if (i < notes.length - 1) {
        buffer.writeln('${'─' * 20}');
        buffer.writeln();
      }
    }

    buffer.writeln();
    buffer.writeln('Shared from Notes App 📱');

    await Share.share(
      buffer.toString(),
      subject: '${notes.length} Shared Notes',
    );
  }

  // Export as PDF
  Future<void> exportAsPdf(Note note) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.all(20),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.grey200,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        note.title.isNotEmpty ? note.title : 'Untitled Note',
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Row(
                        children: [
                          pw.Text(
                            'Created: ${DateFormat('MMM d, y \'at\' h:mm a').format(note.createdAt)}',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey600,
                            ),
                          ),
                          pw.Spacer(),
                          pw.Text(
                            'Priority: ${note.priority.displayName}',
                            style: const pw.TextStyle(
                              fontSize: 10,
                              color: PdfColors.grey600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                pw.SizedBox(height: 20),

                // Content
                if (note.content.isNotEmpty) ...[
                  pw.Text(
                    'Content',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    note.content,
                    style: const pw.TextStyle(fontSize: 12),
                    textAlign: pw.TextAlign.left,
                  ),
                  pw.SizedBox(height: 20),
                ],

                // Tags
                if (note.tags.isNotEmpty) ...[
                  pw.Text(
                    'Tags',
                    style: pw.TextStyle(
                      fontSize: 16,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: note.tags
                        .map(
                          (tag) => pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: pw.BoxDecoration(
                              color: PdfColors.blue100,
                              borderRadius: pw.BorderRadius.circular(12),
                            ),
                            child: pw.Text(
                              '#$tag',
                              style: const pw.TextStyle(
                                fontSize: 10,
                                color: PdfColors.blue800,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  pw.SizedBox(height: 20),
                ],

                // Reminder
                if (note.reminderAt != null) ...[
                  pw.Container(
                    padding: const pw.EdgeInsets.all(12),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.orange100,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Text(
                          '⏰ Reminder: ${DateFormat('MMM d, y \'at\' h:mm a').format(note.reminderAt!)}',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.orange800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 20),
                ],

                pw.Spacer(),

                // Footer
                pw.Container(
                  width: double.infinity,
                  padding: const pw.EdgeInsets.symmetric(vertical: 8),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(
                      top: pw.BorderSide(color: PdfColors.grey300),
                    ),
                  ),
                  child: pw.Center(
                    child: pw.Text(
                      'Generated by Notes App on ${DateFormat('MMM d, y').format(DateTime.now())}',
                      style: const pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey500,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );

      // Save and share PDF
      final output = await getTemporaryDirectory();
      final fileName =
          '${_sanitizeFileName(note.title)}_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: note.title.isNotEmpty ? note.title : 'Note PDF',
        text: 'Exported note as PDF',
      );
    } catch (e) {
      throw Exception('Failed to export PDF: $e');
    }
  }

  // Export multiple notes as PDF
  Future<void> exportMultipleAsPdf(List<Note> notes) async {
    try {
      final pdf = pw.Document();

      // Cover page
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.center,
                children: [
                  pw.Text(
                    'Notes Collection',
                    style: pw.TextStyle(
                      fontSize: 32,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    '${notes.length} Notes',
                    style: const pw.TextStyle(fontSize: 18),
                  ),
                  pw.SizedBox(height: 10),
                  pw.Text(
                    'Exported on ${DateFormat('MMMM d, y').format(DateTime.now())}',
                    style: const pw.TextStyle(
                      fontSize: 12,
                      color: PdfColors.grey600,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );

      // Add each note as a separate page
      for (final note in notes) {
        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            build: (pw.Context context) {
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Note header
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(16),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey200,
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          note.title.isNotEmpty ? note.title : 'Untitled Note',
                          style: pw.TextStyle(
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'Created: ${DateFormat('MMM d, y \'at\' h:mm a').format(note.createdAt)}',
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(height: 16),

                  // Note content
                  if (note.content.isNotEmpty)
                    pw.Expanded(
                      child: pw.Text(
                        note.content,
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                    ),

                  // Tags
                  if (note.tags.isNotEmpty) ...[
                    pw.SizedBox(height: 16),
                    pw.Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: note.tags
                          .map(
                            (tag) => pw.Container(
                              padding: const pw.EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: pw.BoxDecoration(
                                color: PdfColors.blue100,
                                borderRadius: pw.BorderRadius.circular(10),
                              ),
                              child: pw.Text(
                                '#$tag',
                                style: const pw.TextStyle(
                                  fontSize: 8,
                                  color: PdfColors.blue800,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      }

      // Save and share PDF
      final output = await getTemporaryDirectory();
      final fileName =
          'notes_collection_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File('${output.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Notes Collection PDF',
        text: 'Exported ${notes.length} notes as PDF',
      );
    } catch (e) {
      throw Exception('Failed to export PDF: $e');
    }
  }

  // Format note as readable text
  String _formatNoteAsText(Note note) {
    final buffer = StringBuffer();

    // Title
    buffer
        .writeln('📝 ${note.title.isNotEmpty ? note.title : 'Untitled Note'}');

    // Metadata
    buffer.writeln(
        '📅 Created: ${DateFormat('MMM d, y \'at\' h:mm a').format(note.createdAt)}');
    buffer.writeln('⚡ Priority: ${note.priority.displayName}');
    buffer.writeln('📂 Type: ${note.type.displayName}');

    if (note.reminderAt != null) {
      buffer.writeln(
          '⏰ Reminder: ${DateFormat('MMM d, y \'at\' h:mm a').format(note.reminderAt!)}');
    }

    buffer.writeln();

    // Content
    if (note.content.isNotEmpty) {
      buffer.writeln('Content:');
      buffer.writeln('━' * 20);
      buffer.writeln(note.content);
      buffer.writeln();
    }

    // Tags
    if (note.tags.isNotEmpty) {
      buffer.writeln('Tags: ${note.tags.map((tag) => '#$tag').join(' ')}');
    }

    return buffer.toString();
  }

  // Sanitize filename for file system
  String _sanitizeFileName(String fileName) {
    if (fileName.isEmpty) return 'untitled_note';

    // Remove or replace invalid characters
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase()
        .substring(0, fileName.length > 50 ? 50 : fileName.length);
  }

  // Share options dialog data
  List<ShareOption> get shareOptions => [
        ShareOption(
          title: 'Share as Text',
          subtitle: 'Share note content as plain text',
          icon: Icons.text_fields,
          color: Colors.blue,
        ),
        ShareOption(
          title: 'Export as PDF',
          subtitle: 'Create a formatted PDF document',
          icon: Icons.picture_as_pdf,
          color: Colors.red,
        ),
        ShareOption(
          title: 'Copy to Clipboard',
          subtitle: 'Copy note content to clipboard',
          icon: Icons.content_copy,
          color: Colors.green,
        ),
      ];
}

class ShareOption {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const ShareOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
