// Versions follow Godot 4.6.3's Android build template (native/android/build/config.gradle).
plugins {
    id("com.android.library") version "8.6.1"
    id("org.jetbrains.kotlin.android") version "2.1.21"
}

android {
    namespace = "com.doodleshooter.apklis"
    compileSdk = 36

    defaultConfig {
        minSdk = 24
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    // An AAR carries no dependencies: native/addons/apklis_support/export_plugin.gd adds the
    // license library to the game's Gradle build. Keep both versions in step.
    // `make apklis-plugin` takes Godot's classes from the installed export templates, which saves
    // a 100 MB download; Maven is the fallback.
    val godotClasses = file("libs/godot-classes.jar")
    if (godotClasses.exists()) {
        compileOnly(files(godotClasses))
    } else {
        compileOnly("org.godotengine:godot:4.6.3.stable")
    }
    compileOnly("com.github.z17-cuba:ApklisLicenseValidator:v.1.0.7")
    compileOnly("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.6.4")

    testImplementation("junit:junit:4.13.2")
}

tasks.register<Copy>("installPlugin") {
    description = "Copies the release AAR into the Godot addon."
    dependsOn("assembleRelease")
    from(layout.buildDirectory.file("outputs/aar/ApklisSupport-release.aar"))
    into("../native/addons/apklis_support")
    rename { "ApklisSupport.aar" }
}
