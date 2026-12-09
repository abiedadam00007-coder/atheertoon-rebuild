import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../models/chapter_model.dart';
import '../models/community_model.dart';
import '../models/user_model.dart';

class AppStateController extends ChangeNotifier {
  AppThemePresetId _themePreset = AppThemePresetId.defaultDark;
  UserModel _user = UserModel.guest;
  bool _dataSaverEnabled = false;
  bool _verticalReaderMode = true;
  double _readerBrightness = 1.0;

  final Set<String> _readChapterIds = {'w1_ch_1', 'w1_ch_2', 'w4_ch_1'};
  final Map<String, ChapterModel> _downloadedChapters = {};
  final List<UserListModel> _userLists = [
    const UserListModel(
      id: 'list_fav',
      title: 'المفضلة',
      description: 'الأعمال التي أتابعها باستمرار',
      workIds: ['w1', 'w4'],
    ),
    const UserListModel(
      id: 'list_later',
      title: 'للقراءة لاحقاً',
      description: 'أعمال مقترحة لعطلة نهاية الأسبوع',
      workIds: ['w2', 'w3'],
    ),
  ];

  // Wameed companion state
  int _companionBond = 78;
  int _companionStreak = 7;
  String _companionMood = 'متحمس';

  AppThemePresetId get themePreset => _themePreset;
  UserModel get user => _user;
  bool get dataSaverEnabled => _dataSaverEnabled;
  bool get verticalReaderMode => _verticalReaderMode;
  double get readerBrightness => _readerBrightness;
  Set<String> get readChapterIds => _readChapterIds;
  List<ChapterModel> get downloadedChapters => _downloadedChapters.values.toList();
  List<UserListModel> get userLists => List.unmodifiable(_userLists);
  int get companionBond => _companionBond;
  int get companionStreak => _companionStreak;
  String get companionMood => _companionMood;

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

  void equipFrame(String frameName) {
    _user = _user.copyWith(activeFrame: frameName);
    notifyListeners();
  }

  void equipNameStyle(String styleName) {
    _user = _user.copyWith(activeNameStyle: styleName);
    notifyListeners();
  }

  void interactWithCompanion() {
    _companionBond = (_companionBond + 2).clamp(0, 100);
    const moods = ['سعيد', 'متحمس', 'مستعد للقراءة', 'فخور بك'];
    _companionMood = moods[_companionBond % moods.length];
    notifyListeners();
  }
}
