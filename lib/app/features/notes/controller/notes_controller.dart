import 'package:get/get.dart';
import '../model/note_model.dart';
import '../service/notes_db.dart';
import '../service/notes_home_widget_service.dart';
import '../service/notes_reminder_service.dart';

enum NoteFilter {
  all('الكل'),
  reminders('التذكيرات'),
  pinned('المثبتة'),
  completed('المكتملة');

  final String label;
  const NoteFilter(this.label);
}

class NotesController extends GetxController {
  final RxList<NoteModel> notes = <NoteModel>[].obs;
  final RxBool isLoading = true.obs;
  final RxString searchQuery = ''.obs;
  final Rx<NoteFilter> selectedFilter = NoteFilter.all.obs;
  final Rxn<NoteCategory> selectedCategory = Rxn<NoteCategory>();

  @override
  void onInit() {
    super.onInit();
    loadNotes();
  }

  Future<void> loadNotes() async {
    try {
      isLoading.value = true;
      final loaded = await NotesDatabase.getAllNotes();
      notes.assignAll(loaded);
      await NotesHomeWidgetService.updateWidget(loaded);
    } finally {
      isLoading.value = false;
    }
  }

  int get totalCount => notes.length;

  int get activeRemindersCount =>
      notes.where((n) => n.isReminderActive).length;

  int get completedCount => notes.where((n) => n.isCompleted).length;

  List<NoteModel> get filteredNotes {
    final query = searchQuery.value.trim().toLowerCase();
    final filter = selectedFilter.value;
    final category = selectedCategory.value;

    return notes.where((note) {
      if (category != null && note.category != category) {
        return false;
      }

      switch (filter) {
        case NoteFilter.all:
          break;
        case NoteFilter.reminders:
          if (!note.hasReminder) return false;
          break;
        case NoteFilter.pinned:
          if (!note.isPinned) return false;
          break;
        case NoteFilter.completed:
          if (!note.isCompleted) return false;
          break;
      }

      if (query.isNotEmpty) {
        final inTitle = note.title.toLowerCase().contains(query);
        final inContent = note.content.toLowerCase().contains(query);
        final inCategory = note.category.label.toLowerCase().contains(query);
        if (!inTitle && !inContent && !inCategory) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  int _generateNotificationId() {
    return 100000 + (DateTime.now().microsecondsSinceEpoch % 900000000);
  }

  Future<void> saveNote({
    NoteModel? existing,
    required String title,
    required String content,
    required NoteCategory category,
    required int colorIndex,
    required bool isPinned,
    required bool hasReminder,
    DateTime? reminderAt,
    required NoteRepeat repeat,
  }) async {
    final now = DateTime.now();
    final effectiveReminder = hasReminder ? reminderAt : null;
    final effectiveRepeat = hasReminder ? repeat : NoteRepeat.none;

    if (existing == null) {
      final note = NoteModel(
        title: title.trim(),
        content: content.trim(),
        category: category,
        colorIndex: colorIndex,
        isPinned: isPinned,
        isCompleted: false,
        hasReminder: hasReminder && effectiveReminder != null,
        reminderAt: effectiveReminder,
        repeat: effectiveRepeat,
        notificationId: _generateNotificationId(),
        createdAt: now,
        updatedAt: now,
      );
      final newId = await NotesDatabase.insertNote(note);
      final saved = note.copyWith(id: newId);
      await NotesReminderService.scheduleNoteReminder(saved);
    } else {
      final updated = existing.copyWith(
        title: title.trim(),
        content: content.trim(),
        category: category,
        colorIndex: colorIndex,
        isPinned: isPinned,
        hasReminder: hasReminder && effectiveReminder != null,
        reminderAt: effectiveReminder,
        clearReminderAt: !hasReminder || effectiveReminder == null,
        repeat: effectiveRepeat,
        updatedAt: now,
      );
      await NotesDatabase.updateNote(updated);
      await NotesReminderService.scheduleNoteReminder(updated);
    }

    await loadNotes();
  }

  Future<void> togglePin(NoteModel note) async {
    final updated = note.copyWith(
      isPinned: !note.isPinned,
      updatedAt: DateTime.now(),
    );
    await NotesDatabase.updateNote(updated);
    await loadNotes();
  }

  Future<void> toggleCompleted(NoteModel note) async {
    final nextCompleted = !note.isCompleted;
    final updated = note.copyWith(
      isCompleted: nextCompleted,
      updatedAt: DateTime.now(),
    );
    await NotesDatabase.updateNote(updated);
    if (nextCompleted) {
      await NotesReminderService.cancelNoteReminder(updated.notificationId);
    } else {
      await NotesReminderService.scheduleNoteReminder(updated);
    }
    await loadNotes();
  }

  Future<void> deleteNote(NoteModel note) async {
    if (note.id == null) return;
    await NotesReminderService.cancelNoteReminder(note.notificationId);
    await NotesDatabase.deleteNote(note.id!);
    await loadNotes();
  }
}
