import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../extensions/date_time.dart';
import '../../../i18n/strings.g.dart';
import '../../../models/web.dart';
import '../../../utils/colors.dart';
import '../../../widgets/views.dart';
import '../models.dart';
import '/widgets/scaffolds.dart';

class NoteDetailPage extends ConsumerStatefulWidget {
  final Note note;

  const NoteDetailPage(this.note, {super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends ConsumerState<NoteDetailPage> {
  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    return AppScaffold(
      appBar: ScaffoldAppBar(scrolledUnderElevation: 0, title: Text(t.common.detail)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                note.title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                note.createdDate.ymdhm,
                style: const TextStyle(
                  color: AppColors.greyBB,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: WebView(WebInfo(html: note.content)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
