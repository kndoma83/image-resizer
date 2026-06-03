import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db/database_helper.dart';
import '../models/page_entry.dart';
import '../theme/app_theme.dart';
import 'daily_page_screen.dart';

class TocScreen extends StatefulWidget {
  const TocScreen({super.key});

  @override
  State<TocScreen> createState() => _TocScreenState();
}

class _TocScreenState extends State<TocScreen> {
  final _db = DatabaseHelper();
  List<PageEntry> _pages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pages = await _db.getAllPages();
    setState(() {
      _pages = pages;
      _loading = false;
    });
  }

  String _dots(String left, String right, int totalWidth) {
    final spaces = totalWidth - left.length - right.length - 2;
    if (spaces <= 0) return ' $right';
    return ' ${'.' * spaces} $right';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('목  차'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: GalpiColors.accent))
          : _pages.isEmpty
              ? Center(
                  child: Text('아직 기록이 없습니다.',
                      style: GalpiTextStyles.body.copyWith(color: GalpiColors.inkLight)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(32, 24, 32, 24),
                  itemCount: _pages.length,
                  itemBuilder: (_, i) {
                    final p = _pages[i];
                    final dateLabel =
                        DateFormat('MMM d').format(p.date).toUpperCase();
                    final pageLabel = 'p.${p.pageNumber}';
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => DailyPageScreen(date: p.date)),
                      ).then((_) => _load()),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(dateLabel, style: GalpiTextStyles.tocEntry),
                            Expanded(
                              child: Text(
                                _dots(dateLabel, pageLabel, 40),
                                style: GalpiTextStyles.tocEntry.copyWith(
                                  color: GalpiColors.inkLight,
                                  letterSpacing: 1.0,
                                ),
                                overflow: TextOverflow.clip,
                              ),
                            ),
                            Text(pageLabel, style: GalpiTextStyles.tocEntry),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
