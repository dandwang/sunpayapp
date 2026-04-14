import 'package:carousel_slider/carousel_slider.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marquee/marquee.dart';

import '../../extensions/date_time.dart';
import '../../i18n/strings.g.dart';
import '../../utils/colors.dart';
import '../../utils/routes.dart';
import '../../widgets/images.dart';
import '../../widgets/wrappers.dart';
import 'models.dart';
import 'providers.dart';

class CarouselNotes extends ConsumerStatefulWidget {
  const CarouselNotes({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CarouselNotesState();
}

class _CarouselNotesState extends ConsumerState<CarouselNotes> {
  final _controller = CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(unreadNoteListProvider).value;
    return notes?.isNotEmpty ?? false
        ? _notes(notes!)
        : const SizedBox.shrink();
  }

  Widget _notes(List<Note> notes) {
    final carousel = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.greyF5,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.hardEdge,
      child: CarouselSlider(
        carouselController: _controller,
        options: CarouselOptions(
          scrollDirection: Axis.vertical,
          height: 36,
          viewportFraction: 1,
        ),
        items: notes.map((item) => _note(item, notes.length)).toList(),
      ),
    );
    return carousel;
  }

  Widget _note(Note note, int numberOfNotes) {
    return InkWell(
      onTap: () {
        if (note.hasDetail) {
          ref.read(unreadNoteListProvider.notifier).remove(note);
          context.pushNamed(AppRoute.noteDetail.name, extra: note);
        }
      },
      child: Row(
        children: [
          Image.asset('assets/note_speaker.png'),
          const SizedBox(width: 6),
          Text(
            note.titleText,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Marquee(
              text: note.scrollText,
              style: const TextStyle(
                color: AppColors.grey77,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              blankSpace: 20,
              startAfter: const Duration(seconds: 2),
              pauseAfterRound: const Duration(seconds: 1),
              numberOfRounds: numberOfNotes > 1 ? 1 : null,
              onDone: () async {
                if (mounted && numberOfNotes > 1) {
                  await _controller.nextPage();
                }
              },
            ),
          ),
          const SizedBox(width: 4),
          Text(
            note.timeAgo,
            style: const TextStyle(
              color: AppColors.greyBB,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: () {
              ref.read(unreadNoteListProvider.notifier).remove(note);
            },
            child: SizedBox(
              width: 24,
              height: 24,
              child: Image.asset(
                'assets/note_checked.png',
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TransactionNoteTile extends ConsumerWidget {
  final Note note;

  const TransactionNoteTile(this.note, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: InkWell(
        onTap: () {},
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 8,
                  height: 20,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: note.unread
                        ? const CircleAvatar(
                            radius: 3,
                            backgroundColor: Colors.red,
                          )
                        : null,
                  ),
                ),
                Image.asset('assets/note_speaker.png'),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.summary ?? '',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: note.transactionBackgroundColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    note.transactionText,
                    style: TextStyle(
                      color: note.transactionTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const DottedLine(dashColor: AppColors.dashline),
            const SizedBox(height: 12),
            Text(
              note.content ?? '',
              style: const TextStyle(
                color: AppColors.grey77,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note.createdDate.ymdhm,
              style: const TextStyle(
                color: AppColors.greyBB,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SystemNoteTile extends ConsumerWidget {
  final Note note;

  const SystemNoteTile(this.note, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: InkWell(
        onTap: () {
          if (note.hasDetail) {
            context.pushNamed(AppRoute.noteDetail.name, extra: note);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 8,
                  height: 20,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: note.unread
                        ? const CircleAvatar(
                            radius: 3,
                            backgroundColor: Colors.red,
                          )
                        : null,
                  ),
                ),
                Image.asset('assets/note_speaker.png'),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.title,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (note.hasDetail) ...[
                  const SizedBox(width: 4),
                  Text(
                    t.common.detail,
                    style: const TextStyle(
                      color: AppColors.grey77,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_right,
                    color: AppColors.grey77,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            const DottedLine(dashColor: AppColors.dashline),
            const SizedBox(height: 12),
            if (note.coverImg case final imageUrl?) ...[
              UriImage(imageUrl),
              const SizedBox(height: 10),
            ],
            Text(
              note.hasDetail ? note.summary ?? '' : note.content ?? '',
              style: const TextStyle(
                color: AppColors.grey77,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note.createdDate.ymdhm,
              style: const TextStyle(
                color: AppColors.greyBB,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NoteIconButton extends ConsumerWidget {
  const NoteIconButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(unreadNoteListProvider).value;
    final hasUnreadNotes = notes != null && notes.isNotEmpty;
    final child = Image.asset('assets/home_bell.png');

    return IconButton(
      onPressed: () async {
        context.goNamed(AppRoute.notes.name);
      },
      // icon: Stack(
      //   children: [
      //     Image.asset('assets/home_bell.png'),
      //     if (hasUnreadNotes)
      //       const Positioned(
      //         top: 0,
      //         right: 0,
      //         child: CircleAvatar(radius: 3, backgroundColor: Colors.red),
      //       ),
      //   ],
      // ),
      icon: hasUnreadNotes
          ? Badge(backgroundColor: AppColors.red, child: child)
          : child,
    );
  }
}
