# MPX

A new Flutter project.

## ReelMatch

A an app that lets you "match with movies". Swipe right on a movie to add it to your likes or swipe left to dislike a movie. 

# Pitch

ReelMatch is for any movie lover who is indecisive. Personally, as someone who loves watching movies and has a hard time picking out something to watch, an app like ReelMatch is perfect. It provides you with a quick way to browse through movies, swiping right to like a movie and left to pass. The user can also tap any movie card to see the rating, synopsis, genre, and release year on the back. In the mood for a certain type of movie? Filter the deck by genre on the Discover page! Every movie the user swipes on land in their library, organized into Liked and Disliked. The way ReelMatch gamifies movie selection keeps the user experience exciting and playful while also introducing users to movies they might not have found otherwise!

# API 
I used the TMDB API for this project. 
- https://developer.themoviedb.org/docs/getting-started

## Screenshots

## Launch Page:
<img width="280" alt="Screenshot_1796584010" src="https://github.com/user-attachments/assets/5e44b4b4-2a42-4f3b-bfd6-0f08815c053e" />


## Discover Page:
<img width="280" alt="Screenshot_1796584036" src="https://github.com/user-attachments/assets/323804c3-fa02-421e-97c8-b22062dad159" />


## Movie Card Back:
- <img width="280" alt="Screen Recording 2026-12-06 141105" src="https://github.com/user-attachments/assets/458b4a49-926f-44ce-a005-b08a6df5c87e" />

## Swipe Feature:
- <img width="280" alt="Screen Recording 2026-12-06 140854" src="https://github.com/user-attachments/assets/db319049-4cc1-4967-ac5f-eff490907243" />
- <img width="280" alt="Screen Recording 2026-12-06 140854 (1)" src="https://github.com/user-attachments/assets/c7bcdf91-5e16-4214-898c-2caca24483bb" />

## Undo Feature:
- <img width="280" src="https://github.com/user-attachments/assets/4194c95f-0a2c-49d3-8a84-2971f6fd9d89" />


## Genre Filter:
- <img width="280" alt="Screen Recording 2026-12-06 141257 (1)" src="https://github.com/user-attachments/assets/22620de5-2688-4acb-af7b-3e07ddc443e3" />


# Library Tab:

## Empty States:
 - <img width="280" alt="Screenshot_1796584431" src="https://github.com/user-attachments/assets/990ef26b-a005-4896-bb36-d95c669b70b1" />
 - <img width="280" alt="Screenshot_1796584436" src="https://github.com/user-attachments/assets/301d184c-c455-4de3-a88d-53536bc160c3" />

## Liked/Disliked Tabs (non-empty):
- <img width="280" alt="Screenshot_1796584476" src="https://github.com/user-attachments/assets/00662250-0648-4ce1-926a-25c4c1737ed3" />
- <img width="280" alt="Screenshot_1796584480" src="https://github.com/user-attachments/assets/ad7e9b22-f216-401b-b5dd-0f4e8a40f365" />

## Movie Detail Screen:
- <img width="280" alt="Screenshot_1796584489" src="https://github.com/user-attachments/assets/40dc3bbd-b70e-4406-8b55-27250621b63a" />

# MVVM Diagram
- <img width="500" alt="mvvm_diagram_basic" src="https://github.com/user-attachments/assets/bbb32ebd-cfe7-4c3c-9869-8c12cc41a392" />
- Solid Arrow shows classes that call or use each other directly. The dashed arrows show classes that are connected indirectly. In this case DiscoverViewModel asks SwipesViewModel whether a movie has already been liked or disliked to keep it out of the movie card deck, and only a SwipesViewModel function (hasSeen) is passed in making the connection indirect.

# Build Instructions

## Requirements
- Flutter SDK with Dart 3.13.2
- Phone Emulator
- TMDB API key

## Setup

1. Clone the repository and CD into the project folder
   - git clone https://github.com/Allymk/1635MPXAllyKaufman
   - cd mpx
2. Add your API key into a config.json file at the root of the project.
   - {
     "TMDB_API_KEY": "your_api_key_here"
   }  
3. Install dependencies
   - flutter pub get
4. Generate the app icon and launch screens - only run this once
   - dart run flutter_launcher_icons
   - dart run flutter_native_splash:create
5. Run the app on an emulator
   - flutter run --dart-define-from-file=config.json
  
## Dependencies
- flutter - UI framework
- provider - state management
- http - calls the TMDB API
- cupertino icons - default icons
- flutter_launcher_icons - generates app icon
- flutter_native_splash - generates the launch screen









