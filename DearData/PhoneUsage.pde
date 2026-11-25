
class PhoneUsage {

  // info about each apps session
  String date;
  String app;
  String category;
  int duration;
  String timeOfDay;

  // develop a new phone usage object
  PhoneUsage(String date, String app, String category,
             int duration, String timeOfDay) {

    this.date = date;
    this.app = app;
    this.category = category;
    this.duration = duration;
    this.timeOfDay = timeOfDay;
  }

  // display a session using category shape and duration
  void display(float x, float y, color dotColour) {

    float shapeSize = map(
      constrain(duration, 1, 180),
      1, 180,
      12, 40
    );

    fill(dotColour);
    noStroke();

    drawCategoryShape(x, y, shapeSize, category);
  }
  
// Check whether the mouse is hovering over this observation
boolean isMouseOver(float x, float y) {

  float shapeSize = map(
    constrain(duration, 1, 180),
    1, 180,
    12, 40
  );

  float distance = dist(mouseX, mouseY, x, y);

  return distance <= shapeSize / 2 + 5;
  }
}
