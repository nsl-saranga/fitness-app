import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../modals/exercise.dart';
import '../modals/workout.dart';
import '../modals/user.dart';
import '../service/userServices.dart';

class UserController extends GetxController {
  var user = User().obs;
  var workouts = <Workout>[].obs;
  var watchingWorkout = Workout().obs;
  var watchingExercise = Exercise().obs;

  /// Add new user
  Future<void> addNewUser(String name, String email, String password) async {
    await UserServices().addNewUser(name, email, password);
  }

  /// Load user data from database
  Future<void> loadUserData() async {
    Map<String, dynamic>? userData;
    try {
      userData = await UserServices().getUser();
    } catch (e) {
      debugPrint('Error fetching user: ${e.toString()}');
      return;
    }

    user.update((val) {
      if (val == null || userData == null) return;
      val.bookmarks = List<String>.from(userData["bookmarks"] ?? []);
      val.completedWorkouts = List<String>.from(userData["completedWorkouts"] ?? []);
      val.email = userData["email"] ?? '';
      val.level = userData["level"] ?? 0;
      val.name = userData["name"] ?? '';
      val.points = double.tryParse(userData["points"]?.toString() ?? '0') ?? 0.0;

      final registered = userData["registeredDate"];
      if (registered != null && registered is DateTime) {
        val.registeredDate = registered;
      }

      val.subscription = userData["subscription"] ?? 0;
      val.userId = userData["userId"] ?? '';
      val.watchedVideos = List<String>.from(userData["watchedVideos"] ?? []);
    });

    workouts.value = await UserServices().getWorkouts() ?? [];
    for (var workout in workouts) {
      workout.watched = false;
      final exercises = workout.exercises ?? [];

      if (user.value.completedWorkouts?.contains(workout.id) ?? false) {
        workout.watched = true;
        for (var e in exercises) {
          e.watched = true;
        }
      } else {
        for (var e in exercises) {
          e.watched = false;
          if (user.value.watchedVideos?.contains(e.id) ?? false) {
            e.watched = true;
            workout.watching = true;
          }
        }
      }
    }

    watchingWorkout.value = Workout();
    watchingExercise.value = Exercise();
  }

  /// Update user subscription
  Future<void> updateSubscription(int subscription) async {
    await UserServices().updateData(subscription);
    user.update((val) {
      if (val != null) val.subscription = subscription;
    });
  }

  /// Update level & points after watching exercise
  Future<void> updateLevel() async {
    // Ensure non-null values
    int level = user.value.level ?? 0;
    double points = user.value.points ?? 0.0;

    // Points per video
    final levelPointsPerVideo = 100 / (level + 1);
    points += levelPointsPerVideo;

    // Update level if enough points earned
    int newLevel = level;
    if (((newLevel + 1) * 100 - points) <= 0.01) {
      newLevel += 1;
      points = points.roundToDouble();
    }

    // Safe copies of watchedVideos and completedWorkouts
    final watchedVideos = List<String>.from(user.value.watchedVideos ?? []);
    watchedVideos.add(watchingExercise.value.id ?? '');

    final completedWorkouts = List<String>.from(user.value.completedWorkouts ?? []);
    bool workoutComplete = false;

    // Find current workout
    final workout = workouts.firstWhere(
          (w) => w.id == watchingWorkout.value.id,
      orElse: () => Workout(),
    );

    final exercises = workout.exercises ?? [];
    final numOfExercises = exercises.length;
    int watchedExercises = exercises.where((e) => watchedVideos.contains(e.id)).length;

    // Check if workout completed
    if (numOfExercises > 0 && numOfExercises == watchedExercises) {
      for (var e in exercises) {
        watchedVideos.remove(e.id);
      }
      completedWorkouts.add(workout.id ?? '');
      workoutComplete = true;
    }

    // Update database
    await UserServices().updateLevel(
      newLevel,
      points,
      watchedVideos,
      completedWorkouts,
    );

    // Update local state
    user.update((val) {
      if (val == null) return;
      val.level = newLevel;
      val.points = points;
      val.watchedVideos = watchedVideos;
      if (workoutComplete) {
        val.completedWorkouts = completedWorkouts;
        watchingWorkout.value.watched = true;
      }
    });

    watchingExercise.value.watched = true;
  }

  /// Add/remove bookmark
  Future<void> addBookMark() async {
    final bookmarks = [...?user.value.bookmarks];
    final id = watchingExercise.value.id ?? '';

    if (bookmarks.contains(id)) {
      bookmarks.remove(id);
    } else {
      bookmarks.add(id);
    }

    await UserServices().addBookmark(bookmarks);
    user.update((val) {
      if (val == null) return;
      val.bookmarks = bookmarks;
    });
  }

  /// Load video link (if needed)
  Future<String> loadIntoVideo() async {
    return await UserServices().loadIntoVideo();
  }
}
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../modals/exercise.dart';
// import '../modals/workout.dart';
// import '../modals/user.dart';
// import '../service/userServices.dart';
//
// class UserController extends GetxController {
//   var user = User().obs;
//   var workouts = <Workout>[].obs;
//   var watchingWorkout = Workout().obs;
//   var watchingExercise = Exercise().obs;
//   var isLoading = false.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     debugPrint("UserController onInit called");
//   }
//
//   @override
//   void onClose() {
//     debugPrint("UserController onClose called");
//     super.onClose();
//   }
//
//   /// Add new user
//   Future<void> addNewUser(String name, String email, String password) async {
//     try {
//       await UserServices().addNewUser(name, email, password).timeout(
//         Duration(seconds: 30),
//         onTimeout: () {
//           throw Exception('Registration timeout');
//         },
//       );
//     } catch (e) {
//       debugPrint('Error adding user: ${e.toString()}');
//       rethrow;
//     }
//   }
//
//   /// Load user data from database with timeout protection
//   Future<void> loadUserData() async {
//     if (isLoading.value) {
//       debugPrint('loadUserData already in progress, skipping');
//       return;
//     }
//
//     isLoading.value = true;
//     Map<String, dynamic>? userData;
//
//     try {
//       // Add timeout to prevent hanging
//       userData = await UserServices().getUser().timeout(
//         Duration(seconds: 30),
//         onTimeout: () {
//           debugPrint('loadUserData timeout');
//           return <String, dynamic>{};
//         },
//       );
//     } catch (e) {
//       debugPrint('Error fetching user: ${e.toString()}');
//       isLoading.value = false;
//       return;
//     }
//
//     if (userData != null && userData.isNotEmpty) {
//       user.update((val) {
//         if (val == null) return;
//         val.bookmarks = List<String>.from(userData!["bookmarks"] ?? []);
//         val.completedWorkouts = List<String>.from(userData["completedWorkouts"] ?? []);
//         val.email = userData["email"] ?? '';
//         val.level = userData["level"] ?? 0;
//         val.name = userData["name"] ?? '';
//         val.points = double.tryParse(userData["points"]?.toString() ?? '0') ?? 0.0;
//
//         final registered = userData["registeredDate"];
//         if (registered != null && registered is DateTime) {
//           val.registeredDate = registered;
//         }
//
//         val.subscription = userData["subscription"] ?? 0;
//         val.userId = userData["userId"] ?? '';
//         val.watchedVideos = List<String>.from(userData["watchedVideos"] ?? []);
//       });
//
//       try {
//         workouts.value = await UserServices().getWorkouts().timeout(
//           Duration(seconds: 30),
//           onTimeout: () {
//             debugPrint('getWorkouts timeout');
//             return <Workout>[];
//           },
//         ) ?? [];
//
//         for (var workout in workouts) {
//           workout.watched = false;
//           final exercises = workout.exercises ?? [];
//
//           if (user.value.completedWorkouts?.contains(workout.id) ?? false) {
//             workout.watched = true;
//             for (var e in exercises) {
//               e.watched = true;
//             }
//           } else {
//             for (var e in exercises) {
//               e.watched = false;
//               if (user.value.watchedVideos?.contains(e.id) ?? false) {
//                 e.watched = true;
//                 workout.watching = true;
//               }
//             }
//           }
//         }
//       } catch (e) {
//         debugPrint('Error loading workouts: ${e.toString()}');
//         workouts.value = [];
//       }
//     }
//
//     watchingWorkout.value = Workout();
//     watchingExercise.value = Exercise();
//     isLoading.value = false;
//   }
//
//   /// Update user subscription
//   Future<void> updateSubscription(int subscription) async {
//     try {
//       await UserServices().updateData(subscription).timeout(
//         Duration(seconds: 30),
//         onTimeout: () {
//           throw Exception('Update subscription timeout');
//         },
//       );
//       user.update((val) {
//         if (val != null) val.subscription = subscription;
//       });
//     } catch (e) {
//       debugPrint('Error updating subscription: ${e.toString()}');
//       rethrow;
//     }
//   }
//
//   /// Update level & points after watching exercise
//   Future<void> updateLevel() async {
//     try {
//       // Ensure non-null values
//       int level = user.value.level ?? 0;
//       double points = user.value.points ?? 0.0;
//
//       // Points per video
//       final levelPointsPerVideo = 100 / (level + 1);
//       points += levelPointsPerVideo;
//
//       // Update level if enough points earned
//       int newLevel = level;
//       if (((newLevel + 1) * 100 - points) <= 0.01) {
//         newLevel += 1;
//         points = points.roundToDouble();
//       }
//
//       // Safe copies of watchedVideos and completedWorkouts
//       final watchedVideos = List<String>.from(user.value.watchedVideos ?? []);
//       watchedVideos.add(watchingExercise.value.id ?? '');
//
//       final completedWorkouts = List<String>.from(user.value.completedWorkouts ?? []);
//       bool workoutComplete = false;
//
//       // Find current workout
//       final workout = workouts.firstWhere(
//             (w) => w.id == watchingWorkout.value.id,
//         orElse: () => Workout(),
//       );
//
//       final exercises = workout.exercises ?? [];
//       final numOfExercises = exercises.length;
//       int watchedExercises = exercises.where((e) => watchedVideos.contains(e.id)).length;
//
//       // Check if workout completed
//       if (numOfExercises > 0 && numOfExercises == watchedExercises) {
//         for (var e in exercises) {
//           watchedVideos.remove(e.id);
//         }
//         completedWorkouts.add(workout.id ?? '');
//         workoutComplete = true;
//       }
//
//       // Update database with timeout
//       await UserServices().updateLevel(
//         newLevel,
//         points,
//         watchedVideos,
//         completedWorkouts,
//       ).timeout(
//         Duration(seconds: 30),
//         onTimeout: () {
//           throw Exception('Update level timeout');
//         },
//       );
//
//       // Update local state
//       user.update((val) {
//         if (val == null) return;
//         val.level = newLevel;
//         val.points = points;
//         val.watchedVideos = watchedVideos;
//         if (workoutComplete) {
//           val.completedWorkouts = completedWorkouts;
//           watchingWorkout.value.watched = true;
//         }
//       });
//
//       watchingExercise.value.watched = true;
//     } catch (e) {
//       debugPrint('Error updating level: ${e.toString()}');
//       rethrow;
//     }
//   }
//
//   /// Add/remove bookmark
//   Future<void> addBookMark() async {
//     try {
//       final bookmarks = [...?user.value.bookmarks];
//       final id = watchingExercise.value.id ?? '';
//
//       if (bookmarks.contains(id)) {
//         bookmarks.remove(id);
//       } else {
//         bookmarks.add(id);
//       }
//
//       await UserServices().addBookmark(bookmarks).timeout(
//         Duration(seconds: 30),
//         onTimeout: () {
//           throw Exception('Add bookmark timeout');
//         },
//       );
//
//       user.update((val) {
//         if (val == null) return;
//         val.bookmarks = bookmarks;
//       });
//     } catch (e) {
//       debugPrint('Error updating bookmark: ${e.toString()}');
//       rethrow;
//     }
//   }
//
//   /// Load video link (if needed)
//   Future<String> loadIntoVideo() async {
//     try {
//       return await UserServices().loadIntoVideo().timeout(
//         Duration(seconds: 30),
//         onTimeout: () {
//           debugPrint('loadIntoVideo timeout');
//           return '';
//         },
//       );
//     } catch (e) {
//       debugPrint('Error loading video: ${e.toString()}');
//       return '';
//     }
//   }
// }