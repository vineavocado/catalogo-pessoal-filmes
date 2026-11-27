import java.io.FileInputStream
import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()

val keystorePropertiesFile = file(
    "${System.getProperty("user.home")}/.android/catalogo-pessoal-key.properties"
)

if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use {
        keystoreProperties.load(it)
    }
}

val isReleaseTaskRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}

if (isReleaseTaskRequested) {
    if (!keystorePropertiesFile.exists()) {
        throw GradleException(
            "Arquivo de assinatura Release não encontrado em: ${keystorePropertiesFile.path}"
        )
    }

    val requiredProperties = listOf(
        "storePassword",
        "keyPassword",
        "keyAlias",
        "storeFile"
    )

    val missingProperties = requiredProperties.filter {
        keystoreProperties.getProperty(it).isNullOrBlank()
    }

    if (missingProperties.isNotEmpty()) {
        throw GradleException(
            "Propriedades ausentes no arquivo de assinatura: ${missingProperties.joinToString()}"
        )
    }

    val keystoreName = keystoreProperties.getProperty("storeFile")
    val keystoreFile = keystorePropertiesFile.parentFile.resolve(keystoreName)

    if (!keystoreFile.exists()) {
        throw GradleException(
            "Arquivo da chave não encontrado: ${keystoreFile.path}"
        )
    }
}

android {
    namespace = "com.example.catalogo_pessoal"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.example.catalogo_pessoal"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storePassword = keystoreProperties.getProperty("storePassword")

            storeFile = keystoreProperties.getProperty("storeFile")?.let {
                keystorePropertiesFile.parentFile.resolve(it)
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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