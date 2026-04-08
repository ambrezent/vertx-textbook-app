class TextbookModel {
  int id;
  String title;
  String price;
  int subjectId;
  int standardId;
  String standardName;
  String description;
  String imageCover;
  String thumbnail;
  int? chaptersCount;
  int? completedChapters;
  double? progressPercentage;
  String? subjectName;

  TextbookModel({
    required this.id,
    required this.title,
    required this.price,
    required this.subjectId,
    required this.standardId,
    required this.standardName,
    required this.description,
    required this.imageCover,
    required this.thumbnail,
    this.chaptersCount,
    this.completedChapters,
    this.progressPercentage,
    this.subjectName,
  });

  factory TextbookModel.fromJson(Map<String, dynamic> json) {
    // Handle nested subject and standard objects from top-textbooks endpoint
    int subjectId = json['subject_id'] ?? 0;
    int standardId = json['standard_id'] ?? 0;
    String standardName = json['standard_name'] ?? '';
    String? subjectName = json['subject_name'];

    if (json['subject'] != null && json['subject'] is Map) {
      subjectId = json['subject']['id'] ?? subjectId;
      subjectName = json['subject']['name'];
    }

    if (json['standard'] != null && json['standard'] is Map) {
      standardId = json['standard']['id'] ?? standardId;
      standardName = json['standard']['name'] ?? standardName;
    }

    return TextbookModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      price: json['price'] ?? '0.00',
      subjectId: subjectId,
      standardId: standardId,
      standardName: standardName,
      description: json['description'] ?? '',
      imageCover: json['image_cover'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      chaptersCount: json['chapters_count'],
      completedChapters: json['completed_chapters'],
      progressPercentage: json['progress_percentage']?.toDouble(),
      subjectName: subjectName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'subject_id': subjectId,
      'standard_id': standardId,
      'standard_name': standardName,
      'description': description,
      'image_cover': imageCover,
      'thumbnail': thumbnail,
    };
  }
}

class ChapterModel {
  int id;
  String title;
  String description;
  int mediaCount;
  List<ChapterMediaModel> chapterMedia;

  ChapterModel({
    required this.id,
    required this.title,
    required this.description,
    required this.mediaCount,
    required this.chapterMedia,
  });

  factory ChapterModel.fromJson(Map<String, dynamic> json) {
    var mediaList = <ChapterMediaModel>[];
    if (json['chapter_media'] != null) {
      json['chapter_media'].forEach((v) {
        mediaList.add(ChapterMediaModel.fromJson(v));
      });
    }

    return ChapterModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      mediaCount: json['media_count'] ?? 0,
      chapterMedia: mediaList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'media_count': mediaCount,
      'chapter_media': chapterMedia.map((v) => v.toJson()).toList(),
    };
  }
}

class ExternalVideo {
  String url;
  String source;
  String durationLabel;

  ExternalVideo({required this.url, required this.source, required this.durationLabel});

  factory ExternalVideo.fromJson(Map<String, dynamic> json) {
    return ExternalVideo(
      url: json['url'] ?? '',
      source: json['source'] ?? 'external_link',
      durationLabel: json['duration_label'] ?? '',
    );
  }

  bool get isYoutube => source == 'youtube' || url.contains('youtube.com') || url.contains('youtu.be');
  bool get isVimeo => source == 'vimeo' || url.contains('vimeo.com');
  bool get isDirectVideo => !isYoutube && !isVimeo;
}

class ChapterMediaModel {
  int id;
  bool downloadAllowed;
  String thumbnail;
  String description;
  List<String> images;
  List<String> pdfs;
  List<String> videos;
  List<String> videoDurations;
  List<ExternalVideo> externalVideos;
  bool hasImages;
  bool hasPdfs;
  bool hasVideos;

  ChapterMediaModel({
    required this.id,
    required this.downloadAllowed,
    required this.thumbnail,
    required this.description,
    required this.images,
    required this.pdfs,
    required this.videos,
    required this.videoDurations,
    required this.externalVideos,
    required this.hasImages,
    required this.hasPdfs,
    required this.hasVideos,
  });

  factory ChapterMediaModel.fromJson(Map<String, dynamic> json) {
    return ChapterMediaModel(
      id: json['id'] ?? 0,
      downloadAllowed: json['download_allowed'] ?? false,
      thumbnail: json['thumbnail'] ?? '',
      description: json['description'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      pdfs: List<String>.from(json['pdfs'] ?? []),
      videos: List<String>.from(json['videos'] ?? []),
      videoDurations: List<String>.from(json['video_durations'] ?? []),
      externalVideos: (json['external_videos'] as List?)
          ?.map((v) => ExternalVideo.fromJson(v as Map<String, dynamic>))
          .toList() ?? [],
      hasImages: json['has_images'] ?? false,
      hasPdfs: json['has_pdfs'] ?? false,
      hasVideos: json['has_videos'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'download_allowed': downloadAllowed,
      'thumbnail': thumbnail,
      'description': description,
      'images': images,
      'pdfs': pdfs,
      'videos': videos,
      'video_durations': videoDurations,
      'external_videos': externalVideos.map((v) => {'url': v.url, 'source': v.source, 'duration_label': v.durationLabel}).toList(),
      'has_images': hasImages,
      'has_pdfs': hasPdfs,
      'has_videos': hasVideos,
    };
  }
}

class TextbookDetailModel {
  int textbookId;
  String textbookTitle;
  String textbookDescription;
  String imageCover;
  String thumbnail;
  List<ChapterModel> chapters;

  TextbookDetailModel({
    required this.textbookId,
    required this.textbookTitle,
    required this.textbookDescription,
    required this.imageCover,
    required this.thumbnail,
    required this.chapters,
  });

  factory TextbookDetailModel.fromJson(Map<String, dynamic> json) {
    var chapterList = <ChapterModel>[];
    if (json['chapters'] != null) {
      json['chapters'].forEach((v) {
        chapterList.add(ChapterModel.fromJson(v));
      });
    }

    return TextbookDetailModel(
      textbookId: json['textbook_id'] ?? 0,
      textbookTitle: json['textbook_title'] ?? '',
      textbookDescription: json['textbook_description'] ?? '',
      imageCover: json['image_cover'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      chapters: chapterList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'textbook_id': textbookId,
      'textbook_title': textbookTitle,
      'textbook_description': textbookDescription,
      'image_cover': imageCover,
      'thumbnail': thumbnail,
      'chapters': chapters.map((v) => v.toJson()).toList(),
    };
  }
}

class SubjectModel {
  int id;
  String title;

  SubjectModel({
    required this.id,
    required this.title,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) {
    return SubjectModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
    };
  }
}

// Progress tracking models
class ChapterProgressModel {
  String status; // in-progress, completed
  double percentage;
  String? lastViewedAt;

  ChapterProgressModel({
    required this.status,
    required this.percentage,
    this.lastViewedAt,
  });

  factory ChapterProgressModel.fromJson(Map<String, dynamic> json) {
    return ChapterProgressModel(
      status: json['status'] ?? 'not-started',
      percentage: (json['percentage'] ?? 0).toDouble(),
      lastViewedAt: json['last_viewed_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'percentage': percentage,
      'last_viewed_at': lastViewedAt,
    };
  }
}

// Extended Chapter Model with progress, quizzes, and assignments
class ChapterWithProgressModel {
  int id;
  String title;
  String description;
  int order;
  int mediaCount;
  int quizzesCount;
  int assignmentsCount;
  bool isAvailable;
  String? dripReleaseAt;
  ChapterProgressModel? progress;

  ChapterWithProgressModel({
    required this.id,
    required this.title,
    required this.description,
    required this.order,
    required this.mediaCount,
    required this.quizzesCount,
    required this.assignmentsCount,
    required this.isAvailable,
    this.dripReleaseAt,
    this.progress,
  });

  factory ChapterWithProgressModel.fromJson(Map<String, dynamic> json) {
    return ChapterWithProgressModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      order: json['order'] ?? 0,
      mediaCount: json['media_count'] ?? 0,
      quizzesCount: json['quizzes_count'] ?? 0,
      assignmentsCount: json['assignments_count'] ?? 0,
      isAvailable: json['is_available'] ?? true,
      dripReleaseAt: json['drip_release_at'],
      progress: json['progress'] != null 
          ? ChapterProgressModel.fromJson(json['progress']) 
          : null,
    );
  }
}

// Quiz models
class TextbookQuizModel {
  int id;
  String title;
  int totalQuestions;
  int totalMarks;
  int timeLimit;

  TextbookQuizModel({
    required this.id,
    required this.title,
    required this.totalQuestions,
    required this.totalMarks,
    required this.timeLimit,
  });

  factory TextbookQuizModel.fromJson(Map<String, dynamic> json) {
    return TextbookQuizModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      totalQuestions: json['total_questions'] ?? 0,
      totalMarks: json['total_marks'] ?? 0,
      timeLimit: json['time_limit'] ?? 0,
    );
  }
}

// Assignment models
class TextbookAssignmentModel {
  int id;
  String title;
  String? deadline;
  int maxGrade;

  TextbookAssignmentModel({
    required this.id,
    required this.title,
    this.deadline,
    required this.maxGrade,
  });

  factory TextbookAssignmentModel.fromJson(Map<String, dynamic> json) {
    return TextbookAssignmentModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      deadline: json['deadline'],
      maxGrade: json['max_grade'] ?? 0,
    );
  }
}

// Chapter content model (with media, quizzes, assignments)
class ChapterContentModel {
  int id;
  String title;
  String description;
  int textbookId;
  String textbookTitle;
  int order;
  List<ChapterMediaModel> media;
  List<TextbookQuizModel> quizzes;
  List<TextbookAssignmentModel> assignments;
  ChapterProgressModel? progress;

  ChapterContentModel({
    required this.id,
    required this.title,
    required this.description,
    required this.textbookId,
    required this.textbookTitle,
    required this.order,
    required this.media,
    required this.quizzes,
    required this.assignments,
    this.progress,
  });

  factory ChapterContentModel.fromJson(Map<String, dynamic> json) {
    return ChapterContentModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      textbookId: json['textbook_id'] ?? 0,
      textbookTitle: json['textbook_title'] ?? '',
      order: json['order'] ?? 0,
      media: (json['media'] as List?)
              ?.map((m) => ChapterMediaModel.fromJson(m))
              .toList() ??
          [],
      quizzes: (json['quizzes'] as List?)
              ?.map((q) => TextbookQuizModel.fromJson(q))
              .toList() ??
          [],
      assignments: (json['assignments'] as List?)
              ?.map((a) => TextbookAssignmentModel.fromJson(a))
              .toList() ??
          [],
      progress: json['progress'] != null
          ? ChapterProgressModel.fromJson(json['progress'])
          : null,
    );
  }
}