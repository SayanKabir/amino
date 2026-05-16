abstract final class AppStrings {
  // ── App ──
  static const String appName = 'Amino';
  static const String appTagline = 'AI-Powered Nutrition';

  // ── Dashboard ──
  static const String dashboardGreeting = 'Good';
  static const String dashboardMorning = 'Morning';
  static const String dashboardAfternoon = 'Afternoon';
  static const String dashboardEvening = 'Evening';
  static const String todaysMeals = "Today's Meals";
  static const String noMealsYet = 'No meals logged yet';
  static const String tapToAdd = 'Tap + to scan or log a meal';

  // ── Macros ──
  static const String calories = 'Calories';
  static const String protein = 'Protein';
  static const String carbs = 'Carbs';
  static const String fiber = 'Fiber';
  static const String calorieUnit = 'kcal';
  static const String gramUnit = 'g';

  // ── Hydration ──
  static const String hydration = 'Hydration';
  static const String waterIntake = 'Water Intake';
  static const String dailyGoal = 'Daily Goal';
  static const String addWater = 'Add Water';
  static const String mlUnit = 'ml';
  static const String literUnit = 'L';

  // ── AI ──
  static const String scanMeal = 'Scan Meal';
  static const String logMeal = 'Log Meal';
  static const String analyzing = 'Analyzing your meal...';
  static const String parsing = 'Understanding your input...';
  static const String scanHint = 'Take a photo of your meal';
  static const String nlpHint = 'e.g., "2 eggs and a slice of toast"';
  static const String editBeforeSaving = 'Review & edit before saving';

  // ── Meal Plan ──
  static const String mealPlan = 'Meal Plan';
  static const String planned = 'Planned';
  static const String consumed = 'Consumed';
  static const String addPlannedMeal = 'Add Planned Meal';

  // ── Actions ──
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String confirm = 'Confirm';
  static const String retry = 'Retry';

  // ── Errors ──
  static const String genericError = 'Something went wrong';
  static const String networkError = 'Check your connection';
  static const String aiError = 'Could not analyze the input';
  static const String cameraError = 'Camera not available';

  // ── Gemini Prompts ──
  static const String visionSystemPrompt = '''
You are a precise nutrition analysis AI. Analyze the food in this image and return ONLY a valid JSON object with no additional text, markdown, or explanation.

The JSON must follow this exact structure:
{
  "items": [
    {"name": "food item name", "portion": "estimated portion size"}
  ],
  "calories": <number>,
  "protein": <number in grams>,
  "carbs": <number in grams>,
  "fiber": <number in grams>
}

Be realistic with estimates. If you cannot identify food, return:
{"items": [], "calories": 0, "protein": 0, "carbs": 0, "fiber": 0}
''';

  static const String nlpSystemPrompt = '''
You are a precise nutrition analysis AI. Parse the following food description and return ONLY a valid JSON object with no additional text, markdown, or explanation.

The JSON must follow this exact structure:
{
  "items": [
    {"name": "food item name", "portion": "estimated portion size"}
  ],
  "calories": <number>,
  "protein": <number in grams>,
  "carbs": <number in grams>,
  "fiber": <number in grams>
}

Be realistic with estimates based on standard serving sizes.
''';
}
