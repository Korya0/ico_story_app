import 'package:ico_story_app/core/constants/app_assets.dart';
import 'package:ico_story_app/core/constants/app_keys.dart';
import 'package:ico_story_app/features/home/data/models/story_category_model.dart';
import 'package:ico_story_app/features/home/data/models/story_model.dart';
import 'package:ico_story_app/features/home/data/repositories/home_repository.dart';

/// Demo-only repository: limits content to a small sample for preview.
class DemoHomeRepository extends HomeRepository {
  @override
  List<StoryCategoryModel> getCategories() {
    return [
      StoryCategoryModel(
        id: AppKeys.tarbawia,
        title: 'قصص تعليمية (عينة)',
        imagePath: AppAssets.knoozStories,
      ),
    ];
  }

  @override
  List<StoryModel> getStoriesForCategory(String categoryId) {
    // Sample only: one story to keep preview light.
    return const [
      StoryModel(
        id: '1',
        title: 'قصة تجريبية (Sample)',
        pdfPath: 'assets/pdf/tarbawia/1-Aby_wal_internet.pdf',
        audioPath: 'audio/tarbawia/1-Aby_wal_internet.mp3',
        coverImage: 'assets/images/covers/tarbawia/1-Aby_wal_internet.webp',
      ),
    ];
  }
}
