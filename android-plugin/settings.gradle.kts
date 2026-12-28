pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
        // JitPack is used only for the Apklis license library.
        maven("https://jitpack.io") { content { includeGroup("com.github.z17-cuba") } }
    }
}

rootProject.name = "ApklisSupport"
