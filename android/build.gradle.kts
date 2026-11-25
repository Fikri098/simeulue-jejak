allprojects {
    repositories {
        google()
        mavenCentral()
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

// Paksa compileSdk di afterEvaluate yang didaftarkan sebelum evaluasi
// subproject. `plugins.withId` saja tidak cukup: skrip library (mis. ObjectBox
// 31) berjalan setelah callback plugin dan menimpa nilai tersebut.
allprojects {
    // Beberapa project (mis. includeBuild Flutter) sudah dievaluasi saat root
    // dikonfigurasi; untuk itu afterEvaluate tidak bisa didaftarkan lagi.
    if (!state.executed) {
        afterEvaluate {
            if (pluginManager.hasPlugin("com.android.library") ||
                pluginManager.hasPlugin("com.android.application")
            ) {
                extensions.configure<com.android.build.gradle.BaseExtension> {
                    compileSdkVersion(37)
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
