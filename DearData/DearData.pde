
ArrayList<PhoneUsage> observations;

String highestDate;
int highestDailyUsage;

String mostUsedCategoryName;
int mostUsedCategoryCount;
String mostUsedAppName;

int[] timeCounts;

String[] categories = {
  "Social Media",
  "Communication",
  "Entertainment",
  "Music",
  "Education"
};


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
    
    // check for unrecognised time of day
    if (timeRow(timeOfDay) == -1) {
      
      println("Invalid time of day found.");
      println("App: " + app);
      println("Date: " + date);
      println("Time value: [" + timeOfDay + "]");
    }
    
    // check for unrecognised category 
    if (!isValidCategory(category)) {
      println("Invalid Category: [" + category + "]");
      println("App: " + app + " | Date: " + date);
    }
      

    // create PhoneUsage object
    PhoneUsage usage = new PhoneUsage(
      date, app, category, duration, timeOfDay
    );

    // add the object to list
    observations.add(usage);
  }
  
  highestDate = highestUsageDate();

  highestDailyUsage = totalDurationByDate(highestDate);
  
  mostUsedCategoryName = mostUsedCategory();
  mostUsedCategoryCount = countByCategory(mostUsedCategoryName);
  mostUsedAppName = mostUsedApp();
  
  // calculate observations for each time of day
  timeCounts = new int[] {
    countByTime("Morning"),
    countByTime("Afternoon"),
    countByTime("Evening"),
    countByTime("Night")
  };
  
  println("Highest usage date: " + highestDate);

  println("Highest daily usage: "
    + highestDailyUsage + " minutes");
  
  println("Total observations: " + observations.size());
}

void draw() {

  background(250, 247, 240);

  // main heading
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
       
  // display the most-used app category
  textSize(13);
  fill(100);

  text("Most used category: " + mostUsedCategoryName
       + " (" + mostUsedCategoryCount
       + " sessions)", width / 2, 150);
  text("Highest total usage: " + mostUsedAppName,
       width / 2,
       170);
       
  text("Highest daily usage: " + highestDate
       + " (" + highestDailyUsage + " minutes)",
       width / 2,
       190);

  // time of day labels
  fill(50);
  textAlign(LEFT, CENTER);
  textSize(15);

  text("MORNING (" + timeCounts[0] + ")", 40, 235);
  text("AFTERNOON (" + timeCounts[1] + ")", 40, 355);
  text("EVENING (" + timeCounts[2] + ")", 40, 475);
  text("NIGHT (" + timeCounts[3] + ")", 40, 595);

  textAlign(CENTER);

  // track position of each observation
  int[] positions = {0, 0, 0, 0};

  // maximum number of shapes on each line
  int columns = 14;

  // store observation currently under the mouse
  PhoneUsage hoveredUsage = null;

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
    int rowCount = timeCounts[row];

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
    float baseY = 265 + row * 120;
    float verticalSpacing = 42;

    float y = baseY
      + (subRow - (numberOfLines - 1) / 2.0)
      * verticalSpacing;
    
    // vary horizontal position slightly
    float horizontalVariation = map(
    noise(i * 0.35, 100),
      0,
      1,
      -5,
      5
    );
    
    x += horizontalVariation;
    
    // vary vertival position slightly
    float verticalVariation = map(
      noise(i * 0.35,0),
      0,
      1,
      -12,
      12
     );
     
     y += verticalVariation;

    positions[row]++;

    // get the category colour
    color dotColour = categoryColour(usage.category);

    // display the observation
    usage.display(x, y, dotColour);

    // check whether the mouse is hovering over it
    if (usage.isMouseOver(x, y)) {
      hoveredUsage = usage;
    }
  }

  // display the category legend once
  drawLegend();

  // display information about the hovered observation
  if (hoveredUsage != null) {
    drawTooltip(hoveredUsage);
  }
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

//check if category is recognised
boolean isValidCategory(String category) {
  for (int i = 0; i < categories.length; i++) {
    if (categories[i].equals(category)) {
      return true;
    }
  }
  return false;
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


// Count the number of observations in each category
int countByCategory(String category) {

  int count = 0;

  for (int i = 0; i < observations.size(); i++) {

    PhoneUsage usage = observations.get(i);

    if (category.equals(usage.category)) {
      count++;
    }
  }

  return count;
}

// calculate average session duration for a category
float averageDurationByCategory(String category) {
  
  int totalDuration = 0;
  
  int count = 0;
  
  for (int i = 0; i < observations.size(); i++) {
    
    PhoneUsage usage = observations.get(i);
    
    if (category.equals(usage.category)) {
      
      totalDuration += usage.duration;
      count++;
    }
  }
  
  // avoid division by 0
  if (count == 0) {
    return 0;
  }
  
  return (float) totalDuration / count;
}

// calculate total phone usage for a specific date
int totalDurationByDate(String date) {
  
  int totalDuration = 0;
  
  for (int i = 0; i < observations.size(); i++) {
    
    PhoneUsage usage = observations.get(i);
    if (date.equals(usage.date)) {
      
      totalDuration += usage.duration;
    }
  }
  
  return totalDuration;
}

ArrayList<String> getUniqueDates() {
  ArrayList<String> dates = new ArrayList<String>();
  
  for (int i = 0; i < observations.size(); i++) {
    String date = observations.get(i).date;
    
    if (!dates.contains(date)) {
      dates.add(date);
    }
  }
  return dates;
}

// calculate total usage for a specifc app
int totalDurationByApp(String app) {
  int totalDuration = 0; 
  
  for (int i = 0; i < observations.size(); i++) {
    PhoneUsage usage = observations.get(i);
    
    if (app.equals(usage.app)) {
      totalDuration += usage.duration;
    }
  }
  
  return totalDuration;
}

// find the date with the highest total phone usage
String highestUsageDate() {
  ArrayList<String> dates = getUniqueDates();
  
  String highestDate = "";
  int highestDuration = -1;
  
  for (int i = 0; i < dates.size(); i++) {
    
    String date = dates.get(i);
    int totalDuration = totalDurationByDate(date);
    
    if (totalDuration > highestDuration) {
      
      highestDuration = totalDuration;
      highestDate = date;
    }
  }
  return highestDate;
}

// find the app with highest total usage duration 
String mostUsedApp() {
  String mostUsed = "";
  int highestDuration = 0;
  
  // keep track of app that have already been checked
  ArrayList<String> checkedApps = new ArrayList<String>();
  
  for (int i = 0; i < observations.size(); i++) {
    PhoneUsage usage = observations.get(i);
        
    // only calculate each app once
    if (!checkedApps.contains(usage.app)) {
      
      checkedApps.add(usage.app);
      
      int totalDuration = totalDurationByApp(usage.app);
      
      if (totalDuration > highestDuration) {
        highestDuration = totalDuration;
        mostUsed = usage.app;
      }
    }
  }
  return mostUsed;
}

// Find the category with the most observations
String mostUsedCategory() {

  String mostUsed = categories[0];
  int highestCount = 0;

  for (int i = 0; i < categories.length; i++) {

    int count = countByCategory(categories[i]);

    if (count > highestCount) {
      highestCount = count;
      mostUsed = categories[i];
    }
  }

  return mostUsed;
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
      constrain(durations[i], 1, 180),
      1, 180,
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
    text(categories[i] + " (" + countByCategory(categories[i]) + ") | avg " +
    nf(averageDurationByCategory(categories[i]),0,1) + "m", x + 12,764);  
  }
}


// display information about the selected observation
void drawTooltip(PhoneUsage usage) {

  float boxWidth = 230;
  float boxHeight = 125;

  // keep the information panel inside the window
  float tooltipX = constrain(
    mouseX + 15, 10, width - boxWidth - 10
  );

  float tooltipY = constrain(
    mouseY + 15, 10, height - boxHeight - 10
  );

  // draw the information panel
  rectMode(CORNER);

  fill(255, 252, 246);
  stroke(categoryColour(usage.category));
  strokeWeight(2);

  rect(tooltipX, tooltipY, boxWidth, boxHeight, 8);

  // display the app name
  fill(40);
  textAlign(LEFT, TOP);
  textSize(15);
  text(usage.app, tooltipX + 12, tooltipY + 10);

  // display the observation details
  textSize(12);
  fill(80);

  text("Category: " + usage.category,
       tooltipX + 12, tooltipY + 35);

  text("Duration: " + usage.duration + " minutes",
       tooltipX + 12, tooltipY + 55);

  text("Time: " + usage.timeOfDay,
       tooltipX + 12, tooltipY + 75);

  text("Date: " + usage.date,
       tooltipX + 12, tooltipY + 95);

  // Reset drawing settings
  noStroke();
  rectMode(CORNER);
  textAlign(CENTER);
}
