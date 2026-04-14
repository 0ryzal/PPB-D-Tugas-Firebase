import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore.dart';
import '../services/auth_service.dart';

// ─── Ferrari design constants ─────────────────────────────────────────────────
const Color ferrariRed = Color(0xFFDC0000);
const Color blackBg = Color(0xFF0A0A0A);
const Color cardBg = Color(0xFF141414);
const Color cardBgAlt = Color(0xFF1A1A1A);
const Color dividerCol = Color(0xFF232323);

// ─── Label definitions ────────────────────────────────────────────────────────
const List<Map<String, dynamic>> kLabels = [
  {'name': 'PRIBADI', 'color': Color(0xFFDC0000)},
  {'name': 'KERJA', 'color': Color(0xFFFFFFFF)},
  {'name': 'PENTING', 'color': Color(0xFFFFBB00)},
  {'name': 'IDE', 'color': Color(0xFF00C4B4)},
  {'name': 'LAINNYA', 'color': Color(0xFF888888)},
];

Color labelColor(String label) {
  final match = kLabels.firstWhere(
    (l) => l['name'] == label,
    orElse: () => {'color': const Color(0xFFDC0000)},
  );
  return match['color'] as Color;
}

// ─── Home Page ────────────────────────────────────────────────────────────────
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthService _authService = AuthService();

  // ── Dialog CRUD ──────────────────────────────────────────────────────────
  void _openNoteDialog({
    String? docId,
    DocumentReference<Map<String, dynamic>>? docRef,
    String? existingTitle,
    String? existingContent,
    DateTime? existingTgl,
    String? existingLabel,
  }) {
    final titleCtrl = TextEditingController(text: existingTitle ?? '');
    final contentCtrl = TextEditingController(text: existingContent ?? '');
    final labelCtrl = TextEditingController(
      text: existingLabel ?? kLabels[0]['name'],
    );
    DateTime selectedDate = existingTgl ?? DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setBS) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sheet header
                  Container(height: 3, color: ferrariRed),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          docId == null ? 'CATATAN BARU' : 'EDIT CATATAN',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.5,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white54,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sheetField(ctrl: titleCtrl, label: 'JUDUL'),
                          const SizedBox(height: 14),
                          _sheetField(
                            ctrl: contentCtrl,
                            label: 'ISI CATATAN',
                            maxLines: 4,
                          ),
                          const SizedBox(height: 14),
                          _sheetField(
                            ctrl: labelCtrl,
                            label: 'LABEL (ISI MANUAL)',
                          ),
                          const SizedBox(height: 20),

                          // Tanggal
                          _sheetLabel('TANGGAL'),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                                builder: (ctx, child) => Theme(
                                  data: ThemeData.dark().copyWith(
                                    colorScheme: const ColorScheme.dark(
                                      primary: ferrariRed,
                                      surface: Color(0xFF1A1A1A),
                                    ),
                                  ),
                                  child: child!,
                                ),
                              );
                              if (picked != null) {
                                setBS(() => selectedDate = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 13,
                              ),
                              decoration: BoxDecoration(
                                color: cardBgAlt,
                                border: Border.all(color: dividerCol),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today_outlined,
                                    color: ferrariRed,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    DateFormat(
                                      'dd MMMM yyyy',
                                      'id',
                                    ).format(selectedDate),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Label Chips Shortcuts
                          _sheetLabel('REKOMENDASI LABEL'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: kLabels.map((l) {
                              final name = l['name'] as String;
                              final color = l['color'] as Color;
                              final selected =
                                  labelCtrl.text.toUpperCase() == name;
                              return GestureDetector(
                                onTap: () {
                                  labelCtrl.text = name;
                                  setBS(
                                    () {},
                                  ); // Refresh logic for "selected" state
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 7,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? color
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: selected ? color : dividerCol,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: selected
                                          ? (color == Colors.white
                                                ? Colors.black
                                                : Colors.white)
                                          : Colors.white38,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.5,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),

                          const SizedBox(height: 28),

                          // Submit button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () async {
                                final navigator = Navigator.of(context);
                                final messenger = ScaffoldMessenger.of(context);
                                if (titleCtrl.text.trim().isEmpty) return;
                                try {
                                  if (docId == null) {
                                    await _firestoreService.addNote(
                                      title: titleCtrl.text.trim(),
                                      content: contentCtrl.text.trim(),
                                      tgl: selectedDate,
                                      label: labelCtrl.text
                                          .trim()
                                          .toUpperCase(),
                                    );
                                  } else if (docRef != null) {
                                    await _firestoreService
                                        .updateNoteByReference(
                                          reference: docRef,
                                          title: titleCtrl.text.trim(),
                                          content: contentCtrl.text.trim(),
                                          tgl: selectedDate,
                                          label: labelCtrl.text
                                              .trim()
                                              .toUpperCase(),
                                        );
                                  } else {
                                    await _firestoreService.updateNote(
                                      id: docId,
                                      title: titleCtrl.text.trim(),
                                      content: contentCtrl.text.trim(),
                                      tgl: selectedDate,
                                      label: labelCtrl.text
                                          .trim()
                                          .toUpperCase(),
                                    );
                                  }
                                  if (navigator.canPop()) navigator.pop();
                                } catch (e) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Gagal menyimpan catatan: $e',
                                      ),
                                      backgroundColor: ferrariRed,
                                    ),
                                  );
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ferrariRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              child: Text(
                                docId == null
                                    ? 'SIMPAN CATATAN'
                                    : 'PERBARUI CATATAN',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDelete(DocumentReference<Map<String, dynamic>> docRef) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 3, color: ferrariRed),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HAPUS CATATAN?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Catatan ini akan dihapus secara permanen dan tidak dapat dikembalikan.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: dividerCol),
                              foregroundColor: Colors.white54,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: const Text(
                              'BATAL',
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () async {
                              final navigator = Navigator.of(context);
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                await _firestoreService.deleteNoteByReference(
                                  docRef,
                                );
                                if (navigator.canPop()) navigator.pop();
                              } catch (e) {
                                if (navigator.canPop()) navigator.pop();
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Gagal menghapus catatan: $e',
                                    ),
                                    backgroundColor: ferrariRed,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ferrariRed,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            child: const Text(
                              'HAPUS',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _pickStringField(
    Map<String, dynamic> data,
    List<String> keys, {
    String fallback = '',
  }) {
    final normalizedKeys = keys.map((k) => k.toLowerCase()).toSet();

    String? fromMap(Map<String, dynamic> source) {
      // 1) Exact key lookup
      for (final key in keys) {
        final text = _valueToVisibleText(source[key]);
        if (text != null) return text;
      }

      // 2) Case-insensitive key lookup
      for (final entry in source.entries) {
        if (normalizedKeys.contains(entry.key.toLowerCase())) {
          final text = _valueToVisibleText(entry.value);
          if (text != null) return text;
        }
      }

      return null;
    }

    final direct = fromMap(data);
    if (direct != null) return direct;

    // 3) One-level nested map lookup for legacy schemas.
    for (final value in data.values) {
      if (value is Map<String, dynamic>) {
        final nested = fromMap(value);
        if (nested != null) return nested;
      } else if (value is Map) {
        final nested = fromMap(value.cast<String, dynamic>());
        if (nested != null) return nested;
      }
    }

    return fallback;
  }

  String? _valueToVisibleText(dynamic value) {
    if (value == null) return null;

    String text;
    if (value is String) {
      text = value;
    } else {
      text = value.toString();
    }

    text = text.replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '').trim();

    if (text.isEmpty || text.toLowerCase() == 'null') return null;
    return text;
  }

  DateTime _pickDateField(Map<String, dynamic> data) {
    dynamic value =
        data['tgl'] ?? data['tanggal'] ?? data['date'] ?? data['createdAt'];

    if (value == null) {
      for (final v in data.values) {
        if (v is Map<String, dynamic>) {
          value = v['tgl'] ?? v['tanggal'] ?? v['date'] ?? v['createdAt'];
          if (value != null) break;
        } else if (v is Map) {
          final nested = v.cast<String, dynamic>();
          value =
              nested['tgl'] ??
              nested['tanggal'] ??
              nested['date'] ??
              nested['createdAt'];
          if (value != null) break;
        }
      }
    }

    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is int) {
      final isSecondEpoch = value.abs() < 1000000000000;
      return DateTime.fromMillisecondsSinceEpoch(
        isSecondEpoch ? value * 1000 : value,
      );
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }

    return DateTime.now();
  }

  // ── Build ────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      backgroundColor: blackBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Top red stripe ──
            Container(height: 3, color: ferrariRed),

            // ── App Header ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: ferrariRed,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.directions_car_filled,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SCUDERIA NOTES',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                      if (user?.email != null)
                        Text(
                          user!.email!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.white38,
                      size: 20,
                    ),
                    onPressed: () async => await _authService.logout(),
                    tooltip: 'Keluar',
                  ),
                ],
              ),
            ),

            // ── Section label ──
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CATATAN SAYA',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(width: 32, height: 2, color: ferrariRed),
                    ],
                  ),
                  GestureDetector(
                    onTap: _openNoteDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: ferrariRed,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 16),
                          SizedBox(width: 4),
                          Text(
                            'TAMBAH',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Note Grid ──
            Expanded(
              child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _firestoreService.getNotes(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(color: ferrariRed),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: ferrariRed,
                        strokeWidth: 2,
                      ),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              border: Border.all(color: dividerCol),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(
                              Icons.note_alt_outlined,
                              color: Colors.white12,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'BELUM ADA CATATAN',
                            style: TextStyle(
                              color: Colors.white24,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tap TAMBAH untuk membuat catatan pertama',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.2),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = (constraints.maxWidth / 320)
                          .floor()
                          .clamp(1, 4)
                          .toInt();

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: docs.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 250,
                        ),
                        itemBuilder: (context, index) {
                          final doc = docs[index];
                          final data = doc.data();
                          final docId = doc.id;

                          final title = _pickStringField(data, [
                            'title',
                            'judul',
                            'noteTitle',
                            'nama',
                          ]);
                          final content = _pickStringField(data, [
                            'content',
                            'isi',
                            'catatan',
                            'note',
                            'deskripsi',
                          ]);
                          final label = _pickStringField(data, [
                            'label',
                            'kategori',
                            'category',
                          ], fallback: 'LAINNYA').toUpperCase();
                          final tgl = _pickDateField(data);
                          final color = labelColor(label);
                          final displayTitle = title.isEmpty
                              ? 'CATATAN ${docId.substring(0, docId.length < 6 ? docId.length : 6).toUpperCase()}'
                              : title;

                          return _NoteCard(
                            title: displayTitle,
                            content: content.isEmpty
                                ? 'Tap untuk edit isi catatan.'
                                : content,
                            label: label,
                            tgl: tgl,
                            color: color,
                            onTap: () => _openNoteDialog(
                              docId: docId,
                              docRef: doc.reference,
                              existingTitle: title,
                              existingContent: content,
                              existingTgl: tgl,
                              existingLabel: label,
                            ),
                            onDelete: () => _confirmDelete(doc.reference),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helper widgets ────────────────────────────────────────────────────────
  Widget _sheetLabel(String text) => Text(
    text,
    style: TextStyle(
      color: Colors.white.withValues(alpha: 0.4),
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 2,
    ),
  );

  Widget _sheetField({
    required TextEditingController ctrl,
    required String label,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sheetLabel(label),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: cardBgAlt,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: dividerCol),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: dividerCol),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(4),
              borderSide: const BorderSide(color: ferrariRed, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 13,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Note Card ────────────────────────────────────────────────────────────────
class _NoteCard extends StatelessWidget {
  final String title;
  final String content;
  final String label;
  final DateTime tgl;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _NoteCard({
    required this.title,
    required this.content,
    required this.label,
    required this.tgl,
    required this.color,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isWhiteLabel = color == Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          border: Border(
            left: BorderSide(color: color, width: 3),
            top: BorderSide(color: dividerCol, width: 0.5),
            right: BorderSide(color: dividerCol, width: 0.5),
            bottom: BorderSide(color: dividerCol, width: 0.5),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isWhiteLabel
                                ? Colors.white.withValues(alpha: 0.12)
                                : color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            label,
                            style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 26,
                          height: 26,
                          child: IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              size: 15,
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                            onPressed: onDelete,
                            padding: EdgeInsets.zero,
                            splashRadius: 16,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(height: 0.5, color: dividerCol),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Text(
                DateFormat('dd MMM yy', 'id').format(tgl),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 10,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
