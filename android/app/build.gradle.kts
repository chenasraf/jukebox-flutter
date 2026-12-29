plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import com.android.build.gradle.internal.api.ApkVariantOutputImpl
import java.io.FileInputStream
import java.util.Properties

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "dev.casraf.jukebox"
    // permission_handler_android, which the Cast plugin brings, compiles
    // against API 37; targetSdk stays as is.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    // The wear flavor sets its swipe-to-dismiss through resValue, which AGP 9
    // leaves off unless asked.
    buildFeatures {
        resValues = true
    }

    defaultConfig {
        applicationId = "dev.casraf.jukebox"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystoreProperties.containsKey("storeFile")) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    dependenciesInfo {
        includeInApk = false
        includeInBundle = false
    }

    flavorDimensions += "form"

    productFlavors {
        create("phone") {
            dimension = "form"
            isDefault = true
        }
        // Wear OS 3 is the floor where standalone distribution, the modern
        // watch Play Store and Tiles all settled.
        create("wear") {
            dimension = "form"
            minSdk = 30
            // Whether the window keeps its own left-edge swipe-to-dismiss. A
            // horizontal pager needs it off; -PwearSwipeToDismiss=true puts it
            // back for the comparison.
            resValue(
                "bool",
                "wear_swipe_to_dismiss",
                ((project.findProperty("wearSwipeToDismiss") as String?)?.toBoolean() == true).toString(),
            )
            // Impeller is what a Wear device gets by default — API 33+, no
            // denylisted GPU — and the Skia opt-out is on its way out. The
            // switch exists so the cost of that default can be quantified
            // rather than estimated: -PwearImpeller=false.
            manifestPlaceholders["wearEnableImpeller"] =
                ((project.findProperty("wearImpeller") as String?)?.toBoolean() != false).toString()
            // A watch build is delivered by its own Play track rather than by
            // version code, but a version code must still be unique across the
            // form factors sharing one package name. Mirrors
            // MACOS_BUILD_NUMBER in the Makefile.
            versionCode = flutter.versionCode + 20000
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
            versionNameSuffix = "-dev"
        }
        release {
            signingConfig = if (signingConfigs.names.contains("release"))
                signingConfigs.getByName("release")
            else
                signingConfigs.getByName("debug")
        }
    }
}

val abiCodes = mapOf("armeabi-v7a" to 1, "arm64-v8a" to 2, "x86_64" to 3)
android.applicationVariants.configureEach {
    val variant = this
    variant.outputs.forEach { output ->
        val abiVersionCode = abiCodes[output.filters.find { it.filterType == "ABI" }?.identifier]
        if (abiVersionCode != null) {
            (output as ApkVariantOutputImpl).versionCodeOverride = variant.versionCode * 10 + abiVersionCode
        }
    }
}

// The flutter_avif wasm is a web-only artifact the Android build has no reason
// to carry. Assets are outside the packaging DSL's reach, so it is deleted from
// the merged asset dir instead.
//
// `libflutter_avif.so` itself stays. Android's platform decoder handles AVIF from
// API 31, but that guarantee follows the handheld CDD and Wear OS takes the
// exemption: a watch can ship no AV1 decoder at all, so the plugin is the only
// thing that can read an AVIF there.
val wearExcludedAssets = listOf(
    "flutter_assets/packages/flutter_avif_web",
)

androidComponents {
    onVariants(selector().withFlavor("form" to "wear")) { variant ->
        // Flutter's own copy task writes into the same merged directory *after*
        // AGP's merge, so the flutter_assets entries only stay deleted if the
        // sweep also runs on the later task.
        val variantName = variant.name.replaceFirstChar { it.uppercase() }
        val assetTasks = setOf("merge${variantName}Assets", "copyFlutterAssets$variantName")
        tasks.matching { it.name in assetTasks }.configureEach {
            val roots = outputs.files
            doLast {
                roots.forEach { root ->
                    wearExcludedAssets.forEach { root.resolve(it).deleteRecursively() }
                }
            }
        }
    }
}

// Disable AGP baseline profile compilation so assets/dexopt/baseline.prof(m)
// are not produced. The merged .profm is non-deterministic across build hosts,
// which breaks F-Droid reproducible builds. Remove once AGP fixes
// https://issuetracker.google.com/issues/231837768.
tasks.withType<com.android.build.gradle.internal.tasks.CompileArtProfileTask>().configureEach {
    enabled = false
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// The UnifiedPush connector brings the JVM build of Tink and
// flutter_secure_storage the Android one, which ship the same classes. Keep the
// Android build, at the newer version the connector asks for.
configurations.all {
    exclude(group = "com.google.crypto.tink", module = "tink")
    resolutionStrategy.force("com.google.crypto.tink:tink-android:1.23.0")
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.core:core-ktx:1.13.1")
    // Both flavors: the Data Layer is two-sided and the phone is the half that
    // sends the credential. Proprietary, so tool/fdroid/apply.sh strips this
    // line and swaps DataLayerChannel.kt for a stub that reports unavailable.
    implementation("com.google.android.gms:play-services-wearable:20.0.1")
    // RemoteActivityHelper, for opening a link on the paired phone. Named as a
    // string because flavor configurations have no generated Kotlin accessor.
    add("wearImplementation", "androidx.wear:wear-remote-interactions:1.1.0")
    // The launch screen. Wear-only and pure AndroidX — unlike
    // wear-remote-interactions, nothing here reaches play-services, so
    // tool/fdroid/apply.sh leaves it alone.
    add("wearImplementation", "androidx.core:core-splashscreen:1.0.1")
    // AmbientLifecycleObserver, which is what puts the watch's dimmed state
    // under the app's control. The artifact is `androidx.wear:wear` — Google's
    // Maven has no `androidx.wear:wear-ambient` at any version. Pure AndroidX
    // like the splash screen, so tool/fdroid/apply.sh leaves it alone.
    add("wearImplementation", "androidx.wear:wear:1.4.0")
}
