plugins {
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// tflite_flutter's own android/build.gradle hardcodes Java 1.8 compileOptions
// but doesn't set a matching Kotlin jvmTarget, which fails under newer Kotlin
// Gradle plugin versions that default compileDebugKotlin to a higher JVM
// target ("Inconsistent JVM-target compatibility detected for tasks
// 'compileDebugJavaWithJavac' (1.8) and 'compileDebugKotlin' (17)"). Pin that
// one plugin's Kotlin target back down to 1.8 to match its own Java target,
// without touching :app or any other module's build configuration.
subprojects {
    if (name == "tflite_flutter") {
        afterEvaluate {
            tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                kotlinOptions.jvmTarget = "1.8"
            }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
