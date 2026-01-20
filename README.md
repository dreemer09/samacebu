# SamaCebu

SamaCebu is an application used to translate some words and phrases of Cebuano to Sinama, and Sinama to Cebuano. It uses text-to-text and speech-to-text for translation between language.

> ***Sinama*** *(also known as Sama or Sama-Bajaw) is the collective name for the languages and dialects spoken by the Sama-Bajau people, an ethnolinguistic group found primarily in the Sulu Archipelago of the Philippines, as well as parts of Malaysia (Sabah) and Indonesia.*

> ***Cebuano*** *(also known as Binisaya or Sugbuanon) is the language spoken in the southern Philippines and serves as the lingua franca for much of the Central Visayas and Mindanao.*

## Showcase

<div align="center">
  <video src="https://github.com/user-attachments/assets/2a5e6539-caec-4b8c-acdb-60bb1cbf1bb2" 
    width="600" 
    autoplay 
    loop 
    muted 
    playsinline
    style="max-width: 100%; border-radius: 10px;">
  </video>
</div>

## Build and Installation

> **Important Note:** 
>
> This application is specifically optimized and built for the **Android** platform. Attempting to build or run this application on iOS, Web, or Desktop (Windows/ macOS/ Linux) is not supported and may result in build errors or runtime crashes.

### Prerequisites

Before you begin, ensure you have the following installed on your machine:

* [Flutter SDK](https://docs.flutter.dev/get-started/install) (Latest stable version recommended)
* [Android Studio](https://developer.android.com/studio) or VS Code with the Flutter/Dart extensions.

### Steps

1.  **Clone the repository**
    ```bash
    git clone https://github.com/dreemer09/samacebu.git
    cd your-repo-name
    ```

2.  **Install dependencies**
    
    Download the required packages listed in the `pubspec.yaml` file:
    
    ```bash
    flutter pub get
    ```


3.  **Build the APK**
    
    Build and [manually install](https://www.wikihow.com/Install-APK-Files-from-a-PC-on-Android) into your Android device:
    
    ```bash
    flutter build apk --release
    ```

    The output file can be found at: 
    ```bash
    build/app/outputs/flutter-apk/app-release.apk.

    ```
