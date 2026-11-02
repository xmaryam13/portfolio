class PhoneUsage {
  
  // info about each apps session
  String date;
  String app;
  String category;
  int duration;
  String timeOfDay;
  
  // creating a new object
  PhoneUsage(String date, String app, String category, int duration, String timeOfDay) {
    this.date = date;
    this.app = app;
    this.category = category;
    this.duration = duration; 
    this.timeOfDay = timeOfDay;
  }
  
  // display app sessions as a circle 
  void display(float x, float y, color dotColour) {
    float circleSize = map(
      constrain(duration, 1, 128),
      1, 128,
      12, 40
    );

    fill(dotColour);
    noStroke();
    ellipse(x, y, circleSize, circleSize);
  }

}
