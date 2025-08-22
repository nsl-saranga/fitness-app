import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../controller/UserController.dart';
import '../modals/exercise.dart';
import '../modals/workout.dart';
import '../theme/themes.dart';

class UserServices {
  final CollectionReference userCollection =
  FirebaseFirestore.instance.collection('user');
  final CollectionReference workoutCollection =
  FirebaseFirestore.instance.collection('workout');
  final CollectionReference daysCollection =
  FirebaseFirestore.instance.collection('days');
  final CollectionReference otherDataCollection =
  FirebaseFirestore.instance.collection('otherData');
  UserController userController = Get.find<UserController>();

  Future<void> addNewUser(String name, String email, String password) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    try {
      await userCollection.doc(prefs.getString("userId")).set({
        'bookmarks': [],
        'completedWorkouts': [],
        'email': email,
        'level': 0,
        'name': name,
        'points': 0.0,
        'registeredDate': Timestamp.fromDate(DateTime.now()).toDate(),
        'subscription': 0,
        'userId': prefs.getString("userId"),
        'watchedVideos': [],
      });
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<Map<String, dynamic>> getUser() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map<String, dynamic> userData = {};

    try {
      DocumentSnapshot docSnap =
      await userCollection.doc(prefs.getString("userId")).get();
      userData = docSnap.data() as Map<String, dynamic>? ?? {};
    } on FirebaseException catch (e) {
      Get.snackbar("Loading failed!",
          e.code == 'network-request-failed'
              ? "Please check your network connection."
              : e.message ?? "Unknown error",
          colorText: Colors.white,
          backgroundColor: AppTheme.fitnessappTheme.colorScheme.secondary);
    } catch (e) {
      debugPrint(e.toString());
    }

    return userData;
  }

  Future<List<Workout>> getWorkouts() async {
    List<Workout> finalList = [];
    QuerySnapshot collectionSnapshot = await workoutCollection.get();

    for (DocumentSnapshot docSnapshot in collectionSnapshot.docs) {
      try {
        String imageLink = docSnapshot.get("imageLink") ?? '';
        String workoutName = docSnapshot.get("workoutName") ?? '';
        // Corrected line: Use a null-aware operator to provide a default value
        int workoutNumber = (docSnapshot.data() as Map<String, dynamic>?)?['workoutNumber'] as int? ?? 0;
        List<Exercise> exercises = await getExercises(docSnapshot.id);
        String id = docSnapshot.id;

        Workout workout = Workout(
          exercises: exercises,
          id: id,
          imageLink: imageLink,
          workoutName: workoutName,
          workoutNumber: workoutNumber,
        );
        finalList.add(workout);
      } on StateError catch (e) {
        // Log the error to help identify the problematic document
        debugPrint('Error processing workout document with ID ${docSnapshot.id}: $e');
        continue; // Skip the problematic document and continue with the next
      }
    }

    finalList.sort((a, b) => (a.workoutNumber ?? 0).compareTo(b.workoutNumber ?? 0));
    finalList = await getDays(finalList);

    return finalList;
  }

  // Future<void> debugAllFirestoreData() async {
  //   try {
  //     print('🔍 DEBUGGING ALL FIRESTORE DATA...');
  //
  //     // Get all workouts
  //     var workoutsSnapshot = await FirebaseFirestore.instance
  //         .collection('workout')
  //         .get();
  //
  //     print('📋 Total workouts: ${workoutsSnapshot.docs.length}');
  //
  //     for (var workoutDoc in workoutsSnapshot.docs) {
  //       print('\n🏋️ WORKOUT: ${workoutDoc.id}');
  //       print('   Data: ${workoutDoc.data()}');
  //
  //       // Check ALL possible subcollections
  //       List<String> possibleCollections = [
  //         'exercises', 'exercise', 'Exercises', 'Exercise',
  //         'workout_exercises', 'WorkoutExercises', 'items'
  //       ];
  //
  //       for (var collectionName in possibleCollections) {
  //         try {
  //           var exercisesSnapshot = await workoutDoc.reference
  //               .collection(collectionName)
  //               .get();
  //
  //           if (exercisesSnapshot.docs.isNotEmpty) {
  //             print('   ✅ FOUND COLLECTION: "$collectionName" with ${exercisesSnapshot.docs.length} documents');
  //
  //             for (var exDoc in exercisesSnapshot.docs) {
  //               print('      - ${exDoc.id}: ${exDoc.data()}');
  //             }
  //           } else {
  //             print('   ❌ Collection "$collectionName": EMPTY');
  //           }
  //         } catch (e) {
  //           print('   ❌ Collection "$collectionName": DOES NOT EXIST or access denied');
  //         }
  //       }
  //     }
  //
  //   } catch (e) {
  //     print('❌ Error debugging all data: $e');
  //   }
  // }
  // Future<void> checkAlternativeStructures() async {
  //   try {
  //     print('🔍 Checking for alternative Firestore structures...');
  //
  //     // Check if exercises are in a top-level collection
  //     var topLevelExercises = await FirebaseFirestore.instance
  //         .collection('exercises')
  //         .get();
  //     print('📊 Top-level exercises: ${topLevelExercises.docs.length}');
  //
  //     // Check if exercises are stored as arrays in workout documents
  //     var workout1 = await FirebaseFirestore.instance
  //         .collection('workout')
  //         .doc('workoutId_1')
  //         .get();
  //
  //     var data = workout1.data() as Map<String, dynamic>? ?? {};
  //     if (data.containsKey('exercises') || data.containsKey('exerciseList')) {
  //       print('✅ Exercises stored as array in workout document:');
  //       if (data.containsKey('exercises')) {
  //         print('   exercises array: ${data['exercises']}');
  //       }
  //       if (data.containsKey('exerciseList')) {
  //         print('   exerciseList array: ${data['exerciseList']}');
  //       }
  //     } else {
  //       print('❌ No exercise arrays in workout document');
  //     }
  //
  //   } catch (e) {
  //     print('❌ Error checking alternative structures: $e');
  //   }
  // }

  Future<void> addSampleExercises() async {
    try {
      print('➕ Adding sample exercises to Firestore...');

      // Sample exercises for Full Body workout (workoutId_1)
      final exercisesWorkout2 = [
        {
          'exerciseName': 'Push-ups',
          'exerciseNumber': 1,
          'healthyLSReps': 15,
          'weightLossReps': 20,
          'muscleBuildingReps': 12,
          'programList': ['healthyLS', 'weightLoss', 'muscleBuilding'],
          'imageLink': 'https://firebasestorage.googleapis.com/v0/b/fitnessapp-22b8d.firebasestorage.app/o/pushups-excercises.png?alt=media&token=f8759a02-80ca-4c57-821f-64eab297da55',
          'videoLink': 'https://firebasestorage.googleapis.com/v0/b/fitnessapp-22b8d.firebasestorage.app/o/pushups-excercises.mp4?alt=media&token=0b278c37-ba03-4be0-adb5-af79e4620c81',
          'videoLength': '00:00:05'
        },
        {
          'exerciseName': 'Squats',
          'exerciseNumber': 2,
          'healthyLSReps': 12,
          'weightLossReps': 15,
          'muscleBuildingReps': 10,
          'programList': ['healthyLS', 'weightLoss', 'muscleBuilding'],
          'imageLink': 'https://firebasestorage.googleapis.com/v0/b/fitnessapp-22b8d.firebasestorage.app/o/squats-excercises.jpg?alt=media&token=5142ae8f-82b6-4d36-b3ce-d269c0ae834a',
          'videoLink': 'https://firebasestorage.googleapis.com/v0/b/fitnessapp-22b8d.firebasestorage.app/o/squats-excercises.mp4?alt=media&token=5fb944a3-b8be-4988-93da-13c08d39df4a',
          'videoLength': '00:00:06'
        }
      ];

      for (var exerciseData in exercisesWorkout2) {
        await FirebaseFirestore.instance
            .collection('workout')
            .doc('workoutId_2')
            .collection('exercises')
            .add(exerciseData);
      }

      print('✅ Sample exercises added to workoutId_1');

    } catch (e) {
      print('❌ Error adding sample exercises: $e');
    }
  }

  Future<List<Exercise>> getExercises(String id) async {

    // Call these before your main app logic

    try {
      print('🔄 Fetching exercises for workout ID: $id');

      // First, verify the workout exists
      DocumentSnapshot workoutDoc = await workoutCollection.doc(id).get();
      print('📋 Workout document exists: ${workoutDoc.exists}');

      if (!workoutDoc.exists) {
        print('❌ Workout document $id does not exist!');
        return [];
      }
      print('✅ Workout document exists');

      CollectionReference exerciseCollection =
      workoutCollection.doc(id).collection("exercises");

      // Print the full path to help with debugging
      print('📁 Exercise collection path: ${exerciseCollection.path}');

      QuerySnapshot collectionSnapshot = await exerciseCollection.get();

      print('📊 Found ${collectionSnapshot.docs.length} exercise documents');

      if (collectionSnapshot.docs.isEmpty) {
        print('⚠️ No exercises found for workout ID: $id');
        print('🔍 Checking if collection is accessible...');

        // Try to see if we can even access the collection
        try {
          var testQuery = exerciseCollection.limit(1);
          var testSnapshot = await testQuery.get();
          print('✅ Collection is accessible, just empty');
        } catch (e) {
          print('❌ Collection access error: $e');
          if (e is FirebaseException) {
            print('Firebase error code: ${e.code}');
            print('Firebase error message: ${e.message}');
          }
        }

        return [];
      }

      List<Exercise> finalList = []; // DECLARE finalList HERE

      for (int i = 0; i < collectionSnapshot.docs.length; i++) {
        DocumentSnapshot docSnapshot = collectionSnapshot.docs[i];

        print('\n📄 Processing exercise ${i + 1}/${collectionSnapshot.docs.length}');
        print('   Document ID: ${docSnapshot.id}');
        print('   Document exists: ${docSnapshot.exists}');

        if (!docSnapshot.exists) {
          print('   ⚠️ Document does not exist, skipping...');
          continue;
        }

        try {
          // Extract data with validation
          Map<String, dynamic> data = docSnapshot.data() as Map<String, dynamic>? ?? {};

          if (data.isEmpty) {
            print('   ⚠️ Empty document data, skipping...');
            continue;
          }

          // Print available fields for debugging
          print('   Available fields: ${data.keys.join(', ')}');

          int healthyLSReps = data["healthyLSReps"] as int? ?? 0;
          int weightLossReps = data["weightLossReps"] as int? ?? 0;
          int muscleBuildingReps = data["muscleBuildingReps"] as int? ?? 0;
          String exerciseName = data["exerciseName"] as String? ?? '';
          int exerciseNumber = data["exerciseNumber"] as int? ?? 0;
          String docId = docSnapshot.id;

          List<String> programList = (data["programList"] as List<dynamic>? ?? [])
              .map((e) => e?.toString() ?? '')
              .where((e) => e.isNotEmpty)
              .toList();

          String imageLink = data["imageLink"] as String? ?? '';
          String videoLength = data["videoLength"] as String? ?? '';
          String videoLink = data["videoLink"] as String? ?? '';

          // Debug print extracted values
          print('   Extracted values:');
          print('     - exerciseName: "$exerciseName"');
          print('     - exerciseNumber: $exerciseNumber');
          print('     - healthyLSReps: $healthyLSReps');
          print('     - weightLossReps: $weightLossReps');
          print('     - muscleBuildingReps: $muscleBuildingReps');
          print('     - programList: $programList');
          print('     - imageLink: ${imageLink.isNotEmpty ? "✓" : "✗"}');
          print('     - videoLink: ${videoLink.isNotEmpty ? "✓" : "✗"}');
          print('     - videoLength: "$videoLength"');

          Exercise exercise = Exercise(
            healthyLSReps: healthyLSReps,
            id: docId,
            weightLossReps: weightLossReps,
            muscleBuildingReps: muscleBuildingReps,
            exerciseName: exerciseName,
            exerciseNumber: exerciseNumber,
            programList: programList,
            videoLength: videoLength,
            videoLink: videoLink,
            imageLink: imageLink,
          );

          finalList.add(exercise);
          print('   ✅ Exercise added successfully');

        } catch (e) {
          print('   ❌ Error processing document ${docSnapshot.id}: $e');
          print('   Stack trace: ${StackTrace.current}');
        }
      }

      // Sort and validate final list
      finalList.sort((a, b) => (a.exerciseNumber ?? 0).compareTo(b.exerciseNumber ?? 0));

      print('\n🎯 Final results:');
      print('   Total exercises processed: ${finalList.length}');

      for (int i = 0; i < finalList.length; i++) {
        Exercise ex = finalList[i];
        print('   ${i + 1}. ${ex.exerciseName} (#${ex.exerciseNumber}) - ID: ${ex.id}');
      }

      return finalList;

    } catch (e) {
      print('❌ CRITICAL ERROR in getExercises: $e');
      print('Stack trace: ${StackTrace.current}');
      if (e is FirebaseException) {
        print('Firebase error code: ${e.code}');
        print('Firebase error message: ${e.message}');
      }
      rethrow;
    }
  }
  Future<void> listAllWorkouts() async {
    try {
      print('📋 Listing all workout documents...');

      var workoutsSnapshot = await FirebaseFirestore.instance
          .collection('workouts')
          .get();

      print('Total workouts: ${workoutsSnapshot.docs.length}');

      for (var doc in workoutsSnapshot.docs) {
        print('\n🏋️ Workout ID: ${doc.id}');
        print('   Data: ${doc.data()}');

        // Check if exercises collection exists for this workout
        var exercisesSnapshot = await doc.reference.collection('exercises').get();
        print('   Exercises: ${exercisesSnapshot.docs.length}');
      }

    } catch (e) {
      print('❌ Error listing workouts: $e');
    }
  }


  Future<List<Workout>> getDays(List<Workout> finalList) async {
    int numOfWorkouts = finalList.length;
    List<int> newest = [];

    QuerySnapshot collectionSnapshot = await daysCollection.get();
    List<Map<String, dynamic>> days = collectionSnapshot.docs.map((doc) {
      return {
        "day": doc.get("day") ?? 0,
        "workouts": doc.get("workouts") ?? 0,
      };
    }).toList();

    days.sort((a, b) => a["day"]!.compareTo(b["day"]!));

    DateTime registeredDate = userController.user.value.registeredDate ?? DateTime.now();
    int difference = DateTime.now().difference(registeredDate).inDays + 1;

    int count = 0;
    for (var item in days) {
      for (var i = 0; i < item["workouts"]!; i++) {
        if (count < numOfWorkouts) {
          if (difference >= item["day"]!) {
            finalList[count].unlock = "true";
            newest.add(count);
          } else {
            finalList[count].unlock =
            "Locked for ${item["day"]! - difference} ${item["day"]! - difference == 1 ? 'day' : 'days'}";
          }
        }
        count++;
      }
    }

    for (var i in newest) {
      finalList[i].newest = true;
    }

    return finalList;
  }

  Future<void> updateData(int subscription) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      await userCollection
          .doc(prefs.getString("userId"))
          .update({"subscription": subscription});
    } catch (e) {
      debugPrint("Error updating subscription: ${e.toString()}");
    }
  }

  Future<void> updateLevel(int level, double points, List<dynamic> watchedVideos,
      List<dynamic> completedWorkouts) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await userCollection.doc(prefs.getString("userId")).update({
      "level": level,
      "points": points,
      "completedWorkouts": completedWorkouts,
      "watchedVideos": watchedVideos,
    });
  }

  Future<bool> addBookmark(List<dynamic> bookmarks) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await userCollection.doc(prefs.getString("userId")).update({
      "bookmarks": bookmarks,
    });
    return true;
  }

  Future<String> loadIntoVideo() async {
    DocumentSnapshot docSnap =
    await otherDataCollection.doc("IntroductionVideo").get();

    String url = docSnap.get("videoUrl") ?? '';
    debugPrint(url);
    print(url);
    return url;
  }
}
