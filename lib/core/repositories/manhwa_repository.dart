import 'package:flutter/material.dart';
import '../models/chapter_model.dart';
import '../models/community_model.dart';
import '../models/manhwa_model.dart';

class ManhwaRepository {
  final List<ManhwaModel> _catalog = const [
    ManhwaModel(
      id: 'w1',
      title: 'ظلال السيوف السماوية',
      synopsis:
          'في عالم تحكمه الفنون القتالية القديمة، يستيقظ محارب شاب على قوة منسية تعيد تشكيل موازين القوى بين العشائر.',
      coverUrl: '',
      bannerUrl: '',
      status: 'مستمر',
      type: 'مانهوا',
      rating: 4.9,
      views: 1250000,
      chaptersCount: 142,
      genres: ['أكشن', 'فانتازيا', 'فنون قتالية'],
      author: 'ستوديو أثير',
      isTrending: true,
      accentColor: Color(0xFF7C5CFF),
    ),
    ManhwaModel(
      id: 'w2',
      title: 'حارس البوابة الزمنية',
      synopsis:
          'بعد انفتاح بوابات غامضة في قلب المدينة، يكتشف طالب جامعي قدرته على قراءة مسارات الزمن وتغيير المصير.',
      coverUrl: '',
      bannerUrl: '',
      status: 'مستمر',
      type: 'ويب تون',
      rating: 4.8,
      views: 890000,
      chaptersCount: 86,
      genres: ['خيال علمي', 'إثارة', 'غموض'],
      author: 'كيم جاي',
      isTrending: true,
      accentColor: Color(0xFF0EA5E9),
    ),
    ManhwaModel(
      id: 'w3',
      title: 'تاج الإمبراطورة الصامتة',
      synopsis:
          'مكائد القصر الإمبراطوري تشتعل مع عودة الأميرة المنفية بخطة ذكية لاستعادة عرشها دون إراقة دماء.',
      coverUrl: '',
      bannerUrl: '',
      status: 'مكتمل',
      type: 'مانهوا',
      rating: 4.7,
      views: 640000,
      chaptersCount: 110,
      genres: ['دراما', 'تاريخي', 'نفسي'],
      author: 'سيرين لي',
      isTrending: false,
      accentColor: Color(0xFFE11D48),
    ),
    ManhwaModel(
      id: 'w4',
      title: 'وميض الهاوية',
      synopsis:
          'مغامرة ملحمية في أعماق الأبراج السحرية حيث يرافق البطل كائن ضوئي غامض يكشف أسرار النجوم.',
      coverUrl: '',
      bannerUrl: '',
      status: 'مستمر',
      type: 'مانجا',
      rating: 4.9,
      views: 1520000,
      chaptersCount: 204,
      genres: ['مغامرة', 'سحر', 'أكشن'],
      author: 'تارو ساكاموتو',
      isTrending: true,
      accentColor: Color(0xFF10B981),
    ),
    ManhwaModel(
      id: 'w5',
      title: 'سجلات الأكاديمية السرية',
      synopsis:
          'أكاديمية للنخبة تخفي تجارب محظورة، ومجموعة من الطلاب يحاولون كشف الحقيقة قبل الامتحان النهائي.',
      coverUrl: '',
      bannerUrl: '',
      status: 'مستمر',
      type: 'ويب تون',
      rating: 4.6,
      views: 410000,
      chaptersCount: 54,
      genres: ['مدرسي', 'غموض', 'دراما'],
      author: 'هان يوري',
      isTrending: false,
      accentColor: Color(0xFFF59E0B),
    ),
  ];

  List<ManhwaModel> getAllWorks() => _catalog;

  List<ManhwaModel> getTrendingWorks() =>
      _catalog.where((w) => w.isTrending).toList();

  ManhwaModel? getById(String id) {
    for (final w in _catalog) {
      if (w.id == id) return w;
    }
    return _catalog.first;
  }

  List<ManhwaModel> search(String query, {String? genre}) {
    final q = query.trim().toLowerCase();
    return _catalog.where((w) {
      final matchesQuery = q.isEmpty ||
          w.title.toLowerCase().contains(q) ||
          w.author.toLowerCase().contains(q) ||
          w.genres.any((g) => g.toLowerCase().contains(q));
      final matchesGenre = genre == null || genre == 'الكل' || w.genres.contains(genre);
      return matchesQuery && matchesGenre;
    }).toList();
  }

  List<ChapterModel> getChaptersForWork(String workId) {
    final work = getById(workId);
    final total = (work?.chaptersCount ?? 20).clamp(5, 25);
    return List.generate(total, (index) {
      final num = total - index;
      return ChapterModel(
        id: '${workId}_ch_$num',
        workId: workId,
        number: num.toDouble(),
        title: num == total ? 'بداية العاصفة' : (num % 5 == 0 ? 'نقطة التحول' : ''),
        publishedAt: DateTime.now().subtract(Duration(days: index * 3)),
        pagesCount: 12,
      );
    });
  }

  List<CommunityPostModel> getCommunityPosts() => const [
        CommunityPostModel(
          id: 'p1',
          authorName: 'فريق أثير تون',
          authorBadge: 'الإدارة',
          category: 'أخبار المجتمع',
          title: 'تحديث القارئ الذكي وتحسين سرعة التحميل المسبق',
          body:
              'تم تحسين محرك القراءة الطولية وإضافة وضع التوفير التلقائي للبيانات مع دعم التنقل السريع بين الفصول.',
          likesCount: 428,
          commentsCount: 64,
          timeAgo: 'منذ ساعتين',
        ),
        CommunityPostModel(
          id: 'p2',
          authorName: 'سيف_الظلام',
          authorBadge: 'قارئ VIP',
          category: 'نقاش أسبوعي',
          title: 'ما هو أفضل فصل قرأته هذا الأسبوع؟',
          body:
              'الفصل الأخير من ظلال السيوف السماوية كان مذهلاً من ناحية الرسم وتصاعد الأحداث!',
          likesCount: 189,
          commentsCount: 47,
          timeAgo: 'منذ 5 ساعات',
        ),
        CommunityPostModel(
          id: 'p3',
          authorName: 'نورا_مانهوا',
          authorBadge: 'ناقدة',
          category: 'اقتراح عمل',
          title: 'ترشيح: تاج الإمبراطورة الصامتة لمحبي الحبكات الذكية',
          body:
              'عمل مكتمل يستحق القراءة من البداية للنهاية بفضل بناء الشخصيات المتقن.',
          likesCount: 95,
          commentsCount: 19,
          timeAgo: 'منذ يوم',
        ),
      ];

  List<ChatConversationModel> getConversations() => const [
        ChatConversationModel(
          id: 'c1',
          peerName: 'أحمد_أوتاكو',
          lastMessage: 'هل قرأت الفصل الجديد من وميض الهاوية؟',
          timeAgo: '10:42 م',
          unreadCount: 2,
          isOnline: true,
        ),
        ChatConversationModel(
          id: 'c2',
          peerName: 'ليلى_تون',
          lastMessage: 'شاركت معك قائمة أفضل 10 أعمال مكتملة',
          timeAgo: 'أمس',
          unreadCount: 0,
          isOnline: false,
        ),
        ChatConversationModel(
          id: 'c3',
          peerName: 'نادي القراء',
          lastMessage: 'يبدأ النقاش الأسبوعي بعد ساعة!',
          timeAgo: 'منذ يومين',
          unreadCount: 5,
          isOnline: true,
        ),
      ];
}
