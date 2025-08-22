import '../modals/exercise.dart';

class Workout {
  String? imageLink;
  String? workoutName;
  int? workoutNumber;
  List<Exercise>? exercises;
  String? id;
  bool watched;
  bool watching;
  int? unlockingDays;
  bool newest;
  String unlock;

  Workout({
    this.imageLink,
    this.workoutName,
    this.workoutNumber,
    this.exercises,
    this.id,
    this.watched = false,
    this.watching = false,
    this.unlockingDays,
    this.newest = false,
    this.unlock = "true",
  });
}
