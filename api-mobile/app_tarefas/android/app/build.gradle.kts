plugins {
    id("com.android.application")
    id("kotlin-android")
    
    // Plugin do Google Services
    id("com.google.gms.google-services")
}

android {
    namespace = "com.api_mobile.app_tarefas" // coloque seu package
    compileSdk = flutter.compileSdkVersion

    defaultConfig {
        applicationId = "com.api_mobile.app_tarefas" // seu package
        minSdk = 21
        targetSdk = 33
        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }
}

dependencies {
    // Firebase BoM para compatibilidade automática
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))

    // SDKs Firebase que você vai usar
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-analytics") // opcional
}
