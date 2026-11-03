
ArrayList<PhoneUsage> observations;


void setup() {

  size(1000, 800);

  // create list to store phone usage objects
  observations = new ArrayList<PhoneUsage>();

  // load csv file
  Table data = loadTable("observations.csv", "header");

  // check whether csv file was found
  if (data == null) {
    println("ERROR: Could not find observations.csv");
    exit();
  }

  // read every row in the csv file
  for (TableRow row : data.rows()) {

    String date = row.getString("date");
    String app = row.getString("app");
    String category = row.getString("category");
    int duration = row.getInt("duration");
    String timeOfDay = row.getString("timeOfDay");

    // create PhoneUsage object
    PhoneUsage usage = new PhoneUsage(
      date, app, category, duration, timeOfDay
    );

    // add the object to list
    observations.add(usage);
  }

  println("Total observations: " + observations.size());
}


void draw() {

  background(250, 247, 240);

  // Main heading
  fill(40);
  textAlign(CENTER);
  textSize(28);
  text("My Digital Footprint", width / 2, 45);

  textSize(14);
  fill(100);
  text("A visual record of my phone usage", width / 2, 75);

  // display total number of observations
  textSize(16);
  fill(40);
  text("Total observations: " + observations.size(),
       width / 2, 115);

  // time of day labels
  fill(50);
  textAlign(LEFT, CENTER);
  textSize(15);

  text("MORNING (" + countByTime("Morning") + ")", 40, 190);
  text("AFTERNOON (" + countByTime("Afternoon") + ")", 40, 310);
  text("EVENING (" + countByTime("Evening") + ")", 40, 430);
  text("NIGHT (" + countByTime("Night") + ")", 40, 550);

  textAlign(CENTER);

  // count observations in each time-of-day section
  int[] rowCounts = {
    countByTime("Morning"),
    countByTime("Afternoon"),
    countByTime("Evening"),
    countByTime("Night")
  };

  // track the position of each observation
  int[] positions = {0, 0, 0, 0};

  // maximum number of shapes on each line
  int columns = 14;

  // display every phone usage object
  for (int i = 0; i < observations.size(); i++) {

    PhoneUsage usage = observations.get(i);

    int row = timeRow(usage.timeOfDay);

    // skip observations with an unrecognised time
    if (row == -1) {
      continue;
    }

    // calculate position within the section
    int position = positions[row];

    int rowCount = rowCounts[row];

    int subRow = position / columns;
    int column = position % columns;

    // calculate how many lines are needed
    int numberOfLines = (rowCount + columns - 1) / columns;

    // calculate the number of shapes on this line
    int shapesOnLine = min(
      columns,
      rowCount - subRow * columns
    );

    // distribute shapes horizontally
    float x;

    if (shapesOnLine == 1) {
      x = 600;
    }
    else {
      x = map(
        column,
        0,
        shapesOnLine - 1,
        220,
        950
      );
    }

    // position shapes within each time section
    float baseY = 190 + row * 120;

    float verticalSpacing = 42;

    float y = baseY
             + (subRow - (numberOfLines - 1) / 2.0)
             * verticalSpacing;

    // add subtle organic variation using noise
    float variation = map(
      noise(i * 0.35),
      0,
      1,
      -12,
      12
    );

    y += variation;

    positions[row]++;

    // get the category colour
    color dotColour = categoryColour(usage.category);

    // display the observation
    usage.display(x, y, dotColour);
  }

  // display the category legend
  drawLegend();
}


// find the row for each time of day
int timeRow(String time) {

  if (time == null) {
    return -1;
  }

  if (time.equals("Morning")) {
    return 0;
  }
  else if (time.equals("Afternoon")) {
    return 1;
  }
  else if (time.equals("Evening")) {
    return 2;
  }
  else if (time.equals("Night")) {
    return 3;
  }

  return -1;
}


// count the number of observations for a time of day
int countByTime(String time) {

  int count = 0;

  for (int i = 0; i < observations.size(); i++) {

    PhoneUsage usage = observations.get(i);

    if (time.equals(usage.timeOfDay)) {
      count++;
    }
  }

  return count;
}


// assign colour to each app category
color categoryColour(String category) {

  if (category == null) {
    return color(150);
  }

  if (category.equals("Social Media")) {
    return color(230, 120, 140);
  }
  else if (category.equals("Communication")) {
    return color(100, 160, 220);
  }
  else if (category.equals("Entertainment")) {
    return color(170, 130, 210);
  }
  else if (category.equals("Music")) {
    return color(240, 190, 90);
  }
  else if (category.equals("Education")) {
    return color(110, 180, 140);
  }

  return color(150);
}


// draw different shape for each app category
void drawCategoryShape(float x, float y,
                       float shapeSize, String category) {

  float halfSize = shapeSize / 2;

  if (category == null) {
    ellipse(x, y, shapeSize, shapeSize);
  }

  else if (category.equals("Social Media")) {

    // circle
    ellipse(x, y, shapeSize, shapeSize);
  }

  else if (category.equals("Entertainment")) {

    // triangle
    triangle(
      x, y - halfSize,
      x - halfSize, y + halfSize,
      x + halfSize, y + halfSize
    );
  }

  else if (category.equals("Communication")) {

    // square
    rectMode(CENTER);
    rect(x, y, shapeSize, shapeSize);
    rectMode(CORNER);
  }

  else if (category.equals("Music")) {

    // star
    beginShape();

    for (int i = 0; i < 10; i++) {

      float angle = -HALF_PI + i * TWO_PI / 10;

      float radius;

      if (i % 2 == 0) {
        radius = halfSize;
      }
      else {
        radius = halfSize * 0.45;
      }

      float pointX = x + cos(angle) * radius;
      float pointY = y + sin(angle) * radius;

      vertex(pointX, pointY);
    }

    endShape(CLOSE);
  }

  else if (category.equals("Education")) {

    // diamond
    quad(
      x, y - halfSize,
      x + halfSize, y,
      x, y + halfSize,
      x - halfSize, y
    );
  }

  else {

    // default shape for an unknown category
    ellipse(x, y, shapeSize, shapeSize);
  }
}


// draw the category legend
void drawLegend() {

  // display duration guide
  fill(50);
  textAlign(LEFT, CENTER);
  textSize(12);
  text("SESSION DURATION", 100, 720);

  // example durations in minutes
  int[] durations = {10, 60, 120};

  float[] positions = {370, 510, 660};

  for (int i = 0; i < durations.length; i++) {

    // calculate shape size using the same formula
    // as the PhoneUsage display method
    float shapeSize = map(
      constrain(durations[i], 1, 128),
      1, 128,
      12, 40
    );

    fill(230, 120, 140);
    noStroke();

    // draw example circles
    ellipse(positions[i], 720, shapeSize, shapeSize);

    // display duration label
    fill(50);
    textAlign(CENTER);
    text(durations[i] + " min",
         positions[i], 695);
  }

  String[] categories = {
    "Social Media",
    "Communication",
    "Entertainment",
    "Music",
    "Education"
  };

  float startX = 100;

  for (int i = 0; i < categories.length; i++) {

    float x = startX + i * 165;

    fill(categoryColour(categories[i]));
    noStroke();

    // use same shape system as the observations
    drawCategoryShape(x, 760, 13, categories[i]);

    fill(50);
    textAlign(LEFT);
    textSize(11);
    text(categories[i], x + 12, 764);
  }
}
