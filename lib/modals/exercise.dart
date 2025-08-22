class Exercise {
  int? healthyLSReps;
  int? weightLossReps;
  int? muscleBuildingReps;
  String? exerciseName;
  int? exerciseNumber;
  String? id;
  String? imageLink;
  List<String>? programList;
  String? videoLength;
  String? videoLink;
  bool watched;

  Exercise({
    this.exerciseName,
    this.exerciseNumber,
    this.healthyLSReps,
    this.muscleBuildingReps,
    this.weightLossReps,
    this.id,
    this.imageLink,
    this.programList,
    this.videoLength,
    this.videoLink,
    this.watched = false,
  });
}
