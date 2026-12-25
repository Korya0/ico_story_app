import 'package:ico_story_app/core/constants/app_assets.dart';
import 'package:ico_story_app/core/constants/app_keys.dart';
import 'package:ico_story_app/features/home/data/models/story_category_model.dart';
import 'package:ico_story_app/features/home/data/models/story_model.dart';
import 'package:ico_story_app/features/home/data/repositories/home_repository.dart';

/// Demo repository returning a single lightweight sample story per category
/// (1 cover image, 1 PDF, and 1 audio file) so the web preview stays small.
class DemoHomeRepository extends HomeRepository {
  static const StoryModel sampleTarbawiaStory = StoryModel(
    id: '11',
    title: 'النادل الأمين',
    pdfPath: 'assets/pdf/tarbawia/11-el_nadeel_el_ameen.pdf',
    audioPath: 'audio/tarbawia/11-el_nadeel_el_ameen.mp3',
    coverImage: 'assets/images/covers/tarbawia/11-el_nadeel_el_ameen.webp',
  );

  static const StoryModel sampleCharStory = StoryModel(
    id: '11',
    title: 'النادل الأمين (عينة)',
    pdfPath: 'assets/pdf/tarbawia/11-el_nadeel_el_ameen.pdf',
    audioPath: 'audio/tarbawia/11-el_nadeel_el_ameen.mp3',
    coverImage: 'assets/images/covers/tarbawia/11-el_nadeel_el_ameen.webp',
  );

  static const StoryModel sampleSiraStory = StoryModel(
    id: '11',
    title: 'النادل الأمين (عينة)',
    pdfPath: 'assets/pdf/tarbawia/11-el_nadeel_el_ameen.pdf',
    coverImage: 'assets/images/covers/tarbawia/11-el_nadeel_el_ameen.webp',
  );

  @override
  List<StoryCategoryModel> getCategories() {
    return [
      StoryCategoryModel(
        id: AppKeys.char,
        title: 'قصص الحروف',
        imagePath: AppAssets.charsStories,
      ),
      StoryCategoryModel(
        id: AppKeys.tarbawia,
        title: 'كنوز القيم',
        imagePath: AppAssets.knoozStories,
      ),
      StoryCategoryModel(
        id: AppKeys.sira,
        title: 'قصص السيرة النبوية',
        imagePath: AppAssets.serahStories,
      ),
    ];
  }

  @override
  List<StoryModel> getStoriesForCategory(String categoryId) {
    switch (categoryId) {
      case AppKeys.char:
        return const [sampleCharStory];
      case AppKeys.sira:
        return const [sampleSiraStory];
      case AppKeys.tarbawia:
      default:
        return const [sampleTarbawiaStory];
    }
  }
}
