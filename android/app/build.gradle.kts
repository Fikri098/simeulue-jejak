import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}
val releaseRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}

fun envSigningValue(name: String): String? =
    System.getenv(name)?.takeIf { it.isNotBlank() }

val signingEnvNames = listOf(
    "SIMEULUE_STORE_PASSWORD",
    "SIMEULUE_KEY_PASSWORD",
    "SIMEULUE_KEY_ALIAS",
    "SIMEULUE_KEYSTORE_FILE",
)
val hasEnvSigning = signingEnvNames.all { envSigningValue(it) != null }
val hasFileSigning = listOf("storePassword", "keyPassword").all { name ->
    val value = keystoreProperties.getProperty(name)?.trim()
    !value.isNullOrBlank() && !value.startsWith("env:", ignoreCase = true)
}
val canSignRelease = hasFileSigning || hasEnvSigning

if (releaseRequested && !canSignRelease) {
    throw GradleException(
        "Build release membutuhkan kredensial penandatanganan. " +
            "Sediakan SIMEULUE_STORE_PASSWORD, SIMEULUE_KEY_PASSWORD, " +
            "SIMEULUE_KEY_ALIAS, dan SIMEULUE_KEYSTORE_FILE sebagai environment " +
            "variable (atau GitHub Actions secret). Jangan menyimpan password " +
            "keystore plaintext di android/key.properties; fallback debug sudah dihapus.",
    )
}

/// Nilai diambil dari environment variable lebih dulu. File key.properties
/// hanya boleh memuat metadata non-sensitif (storeFile/keyAlias) atau penanda
/// `env:NAMA_VARIABEL`; password plaintext tidak didukung lagi.
fun signingValue(propertyName: String, envName: String): String {
    envSigningValue(envName)?.let { return it }
    val fromFile = keystoreProperties.getProperty(propertyName)?.trim()
    if (!fromFile.isNullOrBlank() && !fromFile.startsWith("env:", ignoreCase = true)) {
        return fromFile
    }
    throw GradleException(
        "Build release membutuhkan $envName. Simpan nilainya di secret manager " +
            "atau GitHub Actions secret; jangan ditulis plaintext di key.properties.",
    )
}

android {
    namespace = "com.simeuluejejak.simeulue_jejak"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.simeuluejejak.simeulue_jejak"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://flutter.dev/docs/development/android/apk-splits)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (canSignRelease) {
            create("release") {
                keyAlias = signingValue("keyAlias", "SIMEULUE_KEY_ALIAS")
                keyPassword = signingValue("keyPassword", "SIMEULUE_KEY_PASSWORD")
                storeFile = file(signingValue("storeFile", "SIMEULUE_KEYSTORE_FILE"))
                storePassword = signingValue("storePassword", "SIMEULUE_STORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Selalu memakai signingConfig release bila kredensial tersedia.
            // Guard di atas menjamin tidak ada fallback ke signing debug.
            if (canSignRelease) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
