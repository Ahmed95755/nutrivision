# NutriVision

## AI-Powered Nutrition Tracking Application

NutriVision is a Flutter-based nutrition tracking application designed to help users understand their meals, monitor daily nutritional intake, and discover healthier recipe alternatives.

The application combines Flutter, Firebase, Python Flask, and Google Gemini AI to provide an integrated nutrition tracking experience.

---

## 1. Project Objectives

- Simplify daily calorie tracking.
- Analyze meals using artificial intelligence.
- Identify food ingredients from images and text.
- Estimate calories and macronutrients.
- Allow users to review and correct nutritional estimates.
- Recommend healthy recipes based on detected ingredients.
- Store meal records and nutritional goals in a cloud database.

---

## 2. Application Features

### Authentication and Profile

- User registration and login.
- Firebase Authentication.
- Profile setup.
- Daily nutritional goals.
- Logout functionality.

### Home Dashboard

- Daily calorie consumption.
- Daily calorie goal.
- Protein, carbohydrates, and fat tracking.
- Today's logged meals.
- Nutrition progress visualization.

### AI Meal Analysis

- Meal image selection.
- Camera and gallery support where available.
- Text-based meal descriptions.
- Combined image and text analysis.
- AI-powered food recognition.
- Ingredient weight estimation.
- Calorie and macronutrient estimation.
- Nutritional insights.
- Explanation of estimation uncertainty.
- Loading and error handling.

### Editable Nutrition Results

Users can:

- Edit ingredient weights.
- Add ingredients manually.
- Remove incorrect ingredients.
- Restore the original AI result.
- Recalculate nutritional totals without another AI request.

### Healthy Recipes

- Recipe recommendations based on AI-detected ingredients.
- Ingredient matching algorithm.
- Recipe matching percentages.
- Available and missing ingredients.
- Possible ingredient substitutions.
- Nutritional information.
- Recipe preparation instructions.
- Recipe logging in Firestore.

The current recipe system matches existing local recipes. It does not generate new recipes using Gemini.

### Navigation

The application provides four main sections:

- Home
- Scan
- Recipes
- Profile

---

## 3. Technology Stack

| Component | Technology |
|---|---|
| Frontend | Flutter |
| Programming Language | Dart |
| Backend | Python |
| REST API | Flask |
| Artificial Intelligence | Google Gemini API |
| Authentication | Firebase Authentication |
| Cloud Database | Cloud Firestore |
| State Management | StatefulWidget, Bloc and Cubit |
| HTTP Communication | Dart http package |
| Image Selection | Image Picker |
| Image Processing | Pillow |
| Recipe Database | Local JSON assets |
| Remote Backend Access | Ngrok |
| Version Control | Git and GitHub |

---

## 4. How to Run the Application

### Important

The AI backend is currently running on the project maintainer's computer and is accessible remotely through Ngrok.

For the instructor and team demonstration, you do not need to install Python, configure Gemini, create a Firebase project, or run Ngrok yourself.

You only need to run the Flutter application.

### Requirements

- Flutter SDK
- Dart SDK (included with Flutter)
- Git
- Google Chrome
- Internet connection
- Access to the GitHub repository

Check your Flutter installation:

```powershell
flutter doctor
```

### First-Time Setup

Open PowerShell and execute:

```powershell
git clone -b integration/full-project https://github.com/Ahmed95755/nutrivision.git

cd nutrivision

flutter pub get

flutter run -d chrome --web-port=8080
```

### Updating an Existing Project

Make sure your local changes are committed or backed up before updating.

```powershell
git status

git fetch origin

git switch integration/full-project

git pull --ff-only origin integration/full-project

flutter pub get

flutter run -d chrome --web-port=8080
```

If Git reports conflicting or divergent changes, contact the project maintainer rather than resetting your work.

### Online Backend

Current demonstration API URL:

```text
https://capitol-vitamins-routing.ngrok-free.dev
```

The backend URL is configurable through API_BASE_URL.

If necessary, explicitly specify the backend URL:

```powershell
flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=https://capitol-vitamins-routing.ngrok-free.dev
```

Use port 8080 because it is included in the backend's allowed CORS origins.

Chrome is the recommended demonstration platform.

### Backend Health Check

```powershell
Invoke-RestMethod -Uri "https://capitol-vitamins-routing.ngrok-free.dev/api/health" -Headers @{"ngrok-skip-browser-warning"="1"}
```

Expected status:

```text
online
```

A successful health check confirms backend connectivity, but does not guarantee Gemini quota availability.

---

## 5. Application Demonstration

1. Create an account or log in using a test account.
2. Complete the profile setup.
3. Open the Home dashboard.
4. Navigate to the Scan section.
5. Upload a meal image or enter a meal description.
6. Select Analyze Meal.
7. Review the AI-generated nutrition results.
8. Edit ingredient quantities if necessary.
9. Save the meal to Firestore.
10. Open healthy recipe alternatives.
11. Review the suggested recipes and ingredients.
12. Save a selected recipe.
13. Return to Home and review the updated daily nutrition.

### Example Meal Description

```text
150g grilled chicken breast, 150g cooked white rice,
100g tomato and 5g olive oil.
```

This example can also be used to demonstrate local recipe matching.

---

## 6. System Architecture

```mermaid
flowchart TD
    U[User] --> F[Flutter Application]
    F --> A[Firebase Authentication]
    F --> D[(Cloud Firestore)]
    F --> N[Ngrok HTTPS Tunnel]
    N --> B[Python Flask Backend]
    B --> G[Google Gemini AI]
    G --> B
    B --> N
    N --> F
    F --> R[Recipe Matching Algorithm]
    R --> J[(Local JSON Database)]
```

### Frontend

Flutter is responsible for user interaction, application navigation, state management, data presentation, and communication with Firebase and the Python backend.

### Backend

The Python Flask backend receives meal images and descriptions, validates inputs, processes images, communicates with Gemini, and returns structured nutritional results.

### Artificial Intelligence

The application integrates Google's pretrained Gemini model through its API.

No custom AI model training was performed.

Prompt engineering and structured responses are used to obtain meal names, ingredients, estimated weights, nutritional values, and insights.

### Database

Firebase Authentication identifies users.

Cloud Firestore stores user profiles, nutritional goals, and logged meals.

The application communicates directly with Firebase through Flutter SDKs.

### Remote Access

Ngrok provides a temporary HTTPS tunnel to the locally running Python backend.

The backend remains available while the host computer, internet connection, Python server, and Ngrok tunnel are running.

---

## 7. Project Architecture

The project follows a feature-based architecture with separation of concerns.

```text
nutrivision/
|
|-- android/
|-- web/
|-- assets/
|   |-- data/
|       |-- ingredients_db.json
|       |-- healthy_recipes.json
|
|-- backend/
|   |-- app.py
|   |-- analyze_meal.py
|   |-- image_utils.py
|   |-- requirements.txt
|
|-- lib/
|   |-- core/
|   |-- feature/
|   |   |-- recipe_substitutes/
|   |
|   |-- features/
|   |   |-- auth/
|   |   |-- home/
|   |   |-- meal_analysis/
|   |
|   |-- app.dart
|   |-- main.dart
|   |-- firebase_options.dart
|
|-- test/
|-- firebase.json
|-- firestore.rules
|-- firestore.indexes.json
|-- pubspec.yaml
|-- README.md
```

This structure shows the main project components rather than every individual file.

---

## 8. Meal Analysis Module

The meal analysis feature is organized into models, services, screens, and reusable widgets.

| File | Responsibility |
|---|---|
| food_item_model.dart | Represents an individual food ingredient |
| meal_analysis_model.dart | Represents complete meal analysis results |
| meal_record_model.dart | Converts meal results into database records |
| meal_analysis_service.dart | Communicates with the Python REST API |
| meal_save_service.dart | Saves meal records in Firestore |
| meal_analysis_screen.dart | Controls the meal analysis screen |
| meal_image_picker.dart | Image input interface |
| meal_input.dart | Meal description input |
| nutrition_result_card.dart | Displays and edits nutrition results |
| food_item_card.dart | Displays individual ingredient information |

### Meal Analysis Workflow

```mermaid
flowchart TD
    A[Image or Text Input] --> B[Input Validation]
    B --> C[HTTP Multipart Request]
    C --> D[Python Flask Backend]
    D --> E[Gemini AI Analysis]
    E --> F[Structured JSON Response]
    F --> G[Dart Models]
    G --> H[Editable Nutrition Results]
    H --> I[Save to Firestore]
    H --> J[Recipe Recommendations]
```

### Nutrition Recalculation

When an ingredient weight changes, nutritional values are recalculated locally using proportional scaling:

```text
New Nutritional Value =
Old Nutritional Value * New Weight / Old Weight
```

This avoids unnecessary additional AI requests.

The calculation assumes that the ingredient's nutritional composition remains unchanged.

---

## 9. Database Design

NutriVision uses Cloud Firestore, a NoSQL document-oriented database.

The implemented database structure contains two primary collections:

- users
- meals

### Entity Relationship Diagram

```mermaid
erDiagram
    USERS ||--o{ MEALS : logs

    USERS {
        string uid PK
        string name
        string email
        number dailyCalorieGoal
        number proteinGoal
        number carbsGoal
        number fatGoal
        timestamp createdAt
    }

    MEALS {
        string mealId PK
        string userId FK
        string foodName
        number quantity
        string unit
        number calories
        number protein
        number carbs
        number fat
        string mealType
        string source
        timestamp createdAt
    }
```

The diagram represents the agreed logical schema. Profile implementation may include additional fields.

Primary and foreign key labels represent logical relationships rather than relational SQL constraints.

### Users Collection

Document path:

```text
users/{uid}
```

| Field | Type | Description |
|---|---|---|
| name | String | User name |
| email | String | User email |
| dailyCalorieGoal | Number | Daily calorie target |
| proteinGoal | Number | Daily protein target |
| carbsGoal | Number | Daily carbohydrate target |
| fatGoal | Number | Daily fat target |
| createdAt | Timestamp | Account creation time |

The document identifier corresponds to the Firebase Authentication UID.

### Meals Collection

Document path:

```text
meals/{mealId}
```

| Field | Type | Description |
|---|---|---|
| userId | String | Meal owner's Firebase UID |
| foodName | String | Meal or recipe name |
| quantity | Number | Logged food quantity |
| unit | String | Grams or serving |
| calories | Number | Total estimated calories |
| protein | Number | Total protein in grams |
| carbs | Number | Total carbohydrates in grams |
| fat | Number | Total fat in grams |
| mealType | String | Breakfast, lunch, dinner or snack |
| source | String | Scanner or recipe |
| createdAt | Timestamp | Meal logging time |

The original proposed schema also allows a manual source for future manual-entry functionality.

Nutritional values represent the complete logged portion, not values per 100 grams.

### Database Relationship

One user can have multiple logged meals.

Every meal is associated with its owner through userId.

### Composite Index

The Home dashboard queries meal documents using:

- userId
- createdAt

A composite Firestore index supports this query.

### Firestore Security Rules

The project includes ownership-based Firestore rules designed to restrict access to authenticated users and their own data.

The rules passed 15 local emulator tests.

Local rules testing and cloud deployment are separate verification steps.

### Proposed Future Collections

The original database proposal also includes:

- food_items
- chatbot_conversations
- messages subcollection
- scan_history

These are not claimed as implemented features in the current integrated version.

---

## 10. Healthy Recipe Recommendation System

The recipe system uses a local JSON database.

The integration initially included:

- 20 ingredients.
- 12 healthy recipes.

Team updates may expand these datasets.

### Local Database Files

```text
assets/data/ingredients_db.json
assets/data/healthy_recipes.json
```

The ingredient database contains identifiers, names, aliases, and substitution information.

The recipe database contains recipe information, required ingredients, estimated nutrition, and preparation instructions.

### Recommendation Algorithm

The ingredients identified by Gemini are mapped to local ingredient identifiers.

The matching service compares these identifiers with the ingredients required by each recipe.

```text
Match Percentage =
Available Ingredients / Required Ingredients * 100
```

The implemented matching algorithm originally used a minimum matching threshold of 30 percent and sorted recipes by matching percentage.

### Example

A recipe requires:

- Chicken
- Rice
- Tomato
- Olive oil

If three ingredients are available, the matching percentage is 75 percent.

The missing ingredient is displayed with substitution information when available.

### Relationship

Recipes and ingredients have a logical many-to-many relationship through ingredient identifiers.

The recipe matcher does not generate new recipes dynamically.

---

## 11. Backend API Documentation

### GET /api/health

Checks whether the backend is available.

Example response:

```json
{
  "status": "online",
  "service": "NutriVision AI Backend"
}
```

### POST /api/analyze-meal

Analyzes meal images, descriptions, or both.

Content type:

```text
multipart/form-data
```

| Parameter | Type | Description |
|---|---|---|
| description | String | Optional meal description |
| image | File | Optional meal image |

At least one input must be provided.

### Analysis Response

Successful responses contain a success flag and structured nutritional data.

Failure responses contain an error message.

The backend supports:

- Image-only analysis.
- Text-only analysis.
- Combined image and text analysis.
- Image normalization.
- Input validation.
- Structured JSON responses.
- Error handling.

The demonstration backend previously reported the Gemini model:

```text
gemini-3.1-flash-lite
```

### Input Limits

- Maximum description length: 500 characters.
- Maximum image size: 10 MB.
- Flutter analysis timeout: 90 seconds.

---

## 12. Optional Local Backend Setup

This section is for developers who want to run their own backend.

It is NOT required for the instructor's demonstration while the shared online backend is running.

From the project directory:

```powershell
cd backend

python -m venv .venv

.\.venv\Scripts\python.exe -m pip install -r requirements.txt

.\.venv\Scripts\python.exe app.py
```

Enter your own Gemini API key when prompted.

Keep the backend terminal running.

In another terminal, from the Flutter project directory:

```powershell
flutter pub get

flutter run -d chrome --web-port=8080 --dart-define=API_BASE_URL=http://127.0.0.1:5000
```

Never commit Gemini API keys or Ngrok authentication tokens to GitHub.

---

## 13. Testing and Quality Assurance

The project includes automated tests for:

- Meal analysis models.
- Nutritional calculations.
- Ingredient mapping.
- Recipe matching.
- Recipe state management.
- Meal logging.
- Duplicate-save prevention.
- Navigation.
- Responsive layout.
- Database assets.

Run the Flutter analyzer:

```powershell
flutter analyze --no-fatal-infos
```

Run automated tests:

```powershell
flutter test
```

### Reported Test Results

| Verification | Result |
|---|---|
| Flutter Analyzer | No issues found |
| Original Integration Tests | 38/38 passed |
| Tests After Latest Reported Team Update | 36/38 passed |
| Local Firestore Security Tests | 15/15 passed |

The two latest reported Flutter test failures concern expected Arabic text that was not found in the updated recipe interface.

These tests require review against the updated UI. They do not independently establish a functional failure.

Firestore security tests were executed using a separate temporary emulator test environment.

---

## 14. Troubleshooting

### Backend Offline

- Confirm that the Python backend and Ngrok are running on the host computer.
- Check the backend health endpoint.
- Confirm that the latest integration branch is being used.
- Restart Flutter using Chrome on port 8080.

### AI Analysis Failed

- Check internet connectivity.
- Check Gemini API availability and quota.
- Try a different image or meal description.
- Contact the backend maintainer if the problem persists.

### Firebase Errors

- Confirm that the user is logged in.
- Confirm that the shared Firebase configuration is available.
- Contact the project maintainer if permission errors persist.

### Port 8080 Already in Use

Stop the existing Flutter application and run the application again.

### Flutter Terminal Shortcuts

- r: Hot reload
- R: Hot restart
- q: Stop the application

---

## 15. Current Limitations

- AI-generated nutritional values are estimates.
- Image analysis cannot accurately measure physical food weight.
- Recipe recommendations depend on available local recipes.
- The current system does not generate new recipes dynamically.
- The temporary Ngrok backend depends on the host computer remaining online.
- AI requests are subject to Gemini availability and usage limits.
- The demonstration API is temporarily exposed without application-level authentication.

Use test accounts and sample meal data during evaluation.

NutriVision is an educational nutrition tracking application and is not a substitute for professional medical or dietary advice.

---

## 16. Future Improvements

- Permanent cloud backend deployment.
- Authenticated API access and rate limiting.
- AI-generated healthy recipe alternatives.
- Expanded food and recipe datasets.
- Improved nutritional accuracy.
- Personalized nutrition recommendations.
- Meal history analytics.
- Additional language support.
- Improved mobile platform verification.

---

## 17. GitHub Repository

Repository:

https://github.com/Ahmed95755/nutrivision

Integrated project branch:

integration/full-project

Direct branch link:

https://github.com/Ahmed95755/nutrivision/tree/integration/full-project

The integration branch contains the combined application modules and is the recommended branch for demonstration and evaluation.

---

## 18. Project Team

NutriVision was developed as a collaborative academic project.

The project combines authentication, profile management, home dashboard, AI meal analysis, recipe recommendations, database integration, backend development, testing, and application integration.


---

## NutriVision

Understand your meals. Track your nutrition. Build healthier habits.

## Project Roadmap

![NutriVision Project Roadmap](roadmap.png)
