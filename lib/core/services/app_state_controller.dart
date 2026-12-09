import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../models/chapter_model.dart';
import '../models/community_model.dart';
import '../models/user_model.dart';
import '../scrapers/manga_source.dart';

class AppStateController extends ChangeNotifier {
  AppThemePresetId _themePreset = AppThemePresetId.defaultDark;
  UserModel _user = UserModel.localReader;
  bool _dataSaverEnabled = false;
  bool _verticalReaderMode = true;
  double _readerBrightness = 1.0;

  final List<MangaSourceInfo> _sources = List.of(MangaSourcesCatalog.defaultSources);
  final Set<String> _readChapterIds = {};
  final Map<String, ChapterModel> _downloadedChapters = {};
  final List<UserListModel> _userLists = [
    const UserListModel(
      id: 'list_fav',
      title: 'المكتبة المفضلة',
      description: 'الأعمال المحفوظة محلياً بدون حساب',
      workIds: ['azora_demo_1', 'murim_demo_4'],
    ),
    const UserListModel(
      id: 'list_later',
      title: 'للقراءة لاحقاً',
      description: 'قائمة متابعة سريعة',
      workIds: ['teamx_demo_2'],
    ),
  ];

  AppThemePresetId get themePreset => _themePreset;
  UserModel get user => _user;
  bool get dataSaverEnabled => _dataSaverEnabled;
  bool get verticalReaderMode => _verticalReaderMode;
  double get readerBrightness => _readerBrightness;
  List<MangaSourceInfo> get sources => List.unmodifiable(_sources);
  Set<String> get readChapterIds => _readChapterIds;
  List<ChapterModel> get downloadedChapters => _downloadedChapters.values.toList();
  List<UserListModel> get userLists => List.unmodifiable(_userLists);

  void setThemePreset(AppThemePresetId preset) {
    _themePreset = preset;
    notifyListeners();
  }

  void toggleDataSaver(bool value) {
    _dataSaverEnabled = value;
    notifyListeners();
  }

  void setReaderMode({required bool vertical}) {
    _verticalReaderMode = vertical;
    notifyListeners();
  }

  void setReaderBrightness(double value) {
    _readerBrightness = value.clamp(0.3, 1.0);
    notifyListeners();
  }

  void updateSourceBaseUrl(String sourceId, String newUrl) {
    final idx = _sources.indexWhere((s) => s.id == sourceId);
    if (idx == -1) return;
    final cleaned = newUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (cleaned.isEmpty) return;
    _sources[idx] = _sources[idx].copyWith(baseUrl: cleaned);
    notifyListeners();
  }

  void togglePinSource(String sourceId) {
    final idx = _sources.indexWhere((s) => s.id == sourceId);
    if (idx == -1) return;
    _sources[idx] = _sources[idx].copyWith(isPinned: !_sources[idx].isPinned);
    notifyListeners();
  }

  void markChapterRead(String chapterId) {
    if (_readChapterIds.add(chapterId)) {
      notifyListeners();
    }
  }

  bool isChapterDownloaded(String chapterId) =>
      _downloadedChapters.containsKey(chapterId);

  void toggleDownloadChapter(ChapterModel chapter) {
    if (_downloadedChapters.containsKey(chapter.id)) {
      _downloadedChapters.remove(chapter.id);
    } else {
      _downloadedChapters[chapter.id] = chapter.copyWith(isDownloaded: true);
    }
    notifyListeners();
  }

  void addWorkToList(String listId, String workId) {
    final idx = _userLists.indexWhere((l) => l.id == listId);
    if (idx == -1) return;
    final list = _userLists[idx];
    if (!list.workIds.contains(workId)) {
      _userLists[idx] = UserListModel(
        id: list.id,
        title: list.title,
        description: list.description,
        workIds: [...list.workIds, workId],
        isPublic: list.isPublic,
      );
      notifyListeners();
    }
  }

  void createUserList(String title, String description) {
    _userLists.add(
      UserListModel(
        id: 'list_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        description: description,
        workIds: const [],
      ),
    );
    notifyListeners();
  }

  void updateProfileName(String name) {
    if (name.trim().isEmpty) return;
    _user = _user.copyWith(displayName: name.trim());
    notifyListeners();
  }
}
