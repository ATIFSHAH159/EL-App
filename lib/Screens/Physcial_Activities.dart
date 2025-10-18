import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../Theme/App_colors.dart';

class PhysicalActivities extends StatefulWidget {
  const PhysicalActivities({super.key});

  @override
  State<PhysicalActivities> createState() => _PhysicalActivitiesState();
}

class _PhysicalActivitiesState extends State<PhysicalActivities> {
  String selectedActivity = 'yoga';
  Map<String, YoutubePlayerController> controllers = {};

  final Map<String, ActivityData> activities = {
    'yoga': ActivityData(
      icon: Icons.favorite,
      title: 'Yoga & Stretching',
      description:
          'Gentle yoga poses and stretching exercises for flexibility and balance.',
      videos: [
        VideoData(
          title: 'Gentle Yoga for Seniors',
          duration: '20 min',
          instructor: 'Yoga Instructor',
          videoId: 'X3-gKPNyrTA',
        ),
        VideoData(
          title: 'Chair Yoga & Stretching',
          duration: '15 min',
          instructor: 'Wellness Expert',
          videoId: 'x6wiDew4sYU',
        ),
      ],
    ),
    'meditation': ActivityData(
      icon: Icons.psychology,
      title: 'Meditation & Mindfulness',
      description:
          'Calming meditation practices and mindfulness exercises for mental wellness.',
      videos: [
        VideoData(
          title: 'Guided Meditation for Beginners',
          duration: '10 min',
          instructor: 'Meditation Expert',
          videoId: 'x2wBS6sjpjM',
        ),
        VideoData(
          title: 'Relaxation & Breathing',
          duration: '15 min',
          instructor: 'Wellness Coach',
          videoId: '8ln4XfRi6uw',
        ),
      ],
    ),
    'walking': ActivityData(
      icon: Icons.wb_sunny,
      title: 'Walking & Mobility',
      description:
          'Gentle walking routines and mobility exercises for daily movement.',
      videos: [
        VideoData(
          title: 'Walking Exercise for Seniors',
          duration: '25 min',
          instructor: 'Fitness Coach',
          videoId: 'GT0mDPJULAE',
        ),
        VideoData(
          title: 'Mobility & Balance Training',
          duration: '18 min',
          instructor: 'Physical Therapist',
          videoId: 'EvjZMQJSY5I',
        ),
      ],
    ),
    'strength': ActivityData(
      icon: Icons.fitness_center,
      title: 'Strength Training',
      description:
          'Light strength exercises using body weight and gentle resistance.',
      videos: [
        VideoData(
          title: 'Strength Training for Seniors',
          duration: '22 min',
          instructor: 'Fitness Expert',
          videoId: 'Wa8Fk8TaXPk',
        ),
        VideoData(
          title: 'Chair Exercises & Strength',
          duration: '20 min',
          instructor: 'Exercise Specialist',
          videoId: '66kfC7qEJTQ',
        ),
      ],
    ),
  };

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    activities.forEach((activityKey, activity) {
      for (var video in activity.videos) {
        final key = '${activityKey}_${video.videoId}';
        controllers[key] = YoutubePlayerController.fromVideoId(
          videoId: video.videoId,
          autoPlay: false,
          params: const YoutubePlayerParams(
            showFullscreenButton: true,
            showControls: true,
            strictRelatedVideos: true,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    controllers.forEach((key, controller) {
      controller.close(); // ✅ iframe version uses close()
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentActivity = activities[selectedActivity]!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Section
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary600,
                    AppColors.primary600.withOpacity(0.8),
                  ],
                ),
              ),
              padding: const EdgeInsets.all(32.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Physical Activities & Wellness',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Choose an activity to get started with guided videos',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Activity Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: activities.entries.map((entry) {
                  final key = entry.key;
                  final activity = entry.value;
                  final isActive = selectedActivity == key;

                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: _buildActivityTab(
                      icon: activity.icon,
                      title: activity.title,
                      isActive: isActive,
                      onTap: () {
                        setState(() {
                          selectedActivity = key;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 24),

            // Activity Content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Activity Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary600.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            currentActivity.icon,
                            color: AppColors.primary600,
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentActivity.title,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey[900],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                currentActivity.description,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Videos Showcase
                  ...currentActivity.videos.map((video) {
                    final controllerKey =
                        '${selectedActivity}_${video.videoId}';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildVideoCard(
                        video,
                        controllers[controllerKey]!,
                      ),
                    );
                  }),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityTab({
    required IconData icon,
    required String title,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary600 : Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: isActive ? AppColors.primary600 : Colors.grey[300]!,
            width: 2,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.primary600.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : AppColors.primary600,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isActive ? Colors.white : Colors.grey[800],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCard(VideoData video, YoutubePlayerController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Iframe-based YouTube Player
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: YoutubePlayer(controller: controller, aspectRatio: 16 / 9),
          ),

          // Video Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[900],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      video.duration,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.person, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        video.instructor,
                        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Data Models - These classes help organize your data in a structured way
// Instead of using Map<String, dynamic> everywhere, we define clear types

// ActivityData holds information about each activity category (yoga, meditation, etc.)
class ActivityData {
  final IconData icon; // The icon to display
  final String title; // Activity name
  final String description; // What the activity is about
  final List<VideoData> videos; // List of videos for this activity

  ActivityData({
    required this.icon,
    required this.title,
    required this.description,
    required this.videos,
  });
}

// VideoData holds information about individual videos
class VideoData {
  final String title; // Video title
  final String duration; // How long the video is
  final String instructor; // Who teaches it
  final String videoId; // YouTube video ID

  VideoData({
    required this.title,
    required this.duration,
    required this.instructor,
    required this.videoId,
  });
}
