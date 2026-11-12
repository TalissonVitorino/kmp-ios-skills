plugins {
    alias(libs.plugins.kotlinMultiplatform)
    alias(libs.plugins.kotlinSerialization)
    alias(libs.plugins.androidLibrary)
    alias(libs.plugins.sqldelight)
}

kotlin {
    compilerOptions { freeCompilerArgs.add("-Xexpect-actual-classes") }

    // Pin bytecode to 17 (matching compileOptions below) instead of the launching JDK's version,
    // so :androidApp's Robolectric tests can load it on JDK 21.
    androidTarget { compilerOptions { jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17) } }
    // Static `Shared` framework: Swift does `import Shared`. Xcode builds it through the
    // embedAndSignAppleFrameworkForXcode run-script phase of iosApp.
    listOf(iosX64(), iosArm64(), iosSimulatorArm64()).forEach { target ->
        target.binaries.framework {
            baseName = "Shared"
            isStatic = true
        }
    }

    sourceSets {
        commonMain.dependencies {
            implementation(libs.kotlinx.coroutines.core)
            implementation(libs.kotlinx.serialization.json)
            implementation(libs.ktor.client.core)
            implementation(libs.ktor.client.content.negotiation)
            implementation(libs.ktor.serialization.kotlinx.json)
            implementation(libs.sqldelight.runtime)
            implementation(libs.sqldelight.coroutines)
            implementation(project.dependencies.platform(libs.koin.bom))
            implementation(libs.koin.core)
        }
        androidMain.dependencies {
            implementation(libs.ktor.client.okhttp)
            implementation(libs.sqldelight.android.driver)
        }
        iosMain.dependencies {
            implementation(libs.ktor.client.darwin)
            implementation(libs.sqldelight.native.driver)
        }
        commonTest.dependencies {
            implementation(libs.kotlin.test)
            implementation(libs.kotlinx.coroutines.test)
            implementation(libs.turbine)
        }
        // MockK is JVM-only, so it lives in the Android unit-test source set.
        // Common tests use hand-written fakes.
        getByName("androidUnitTest").dependencies {
            implementation(libs.mockk)
            implementation(libs.sqldelight.sqlite.driver)
        }
    }
}

android {
    namespace = "dev.kmpskills.sample.shared"
    compileSdk = libs.versions.android.compileSdk.get().toInt()
    defaultConfig {
        minSdk = libs.versions.android.minSdk.get().toInt()
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

sqldelight {
    databases {
        create("SampleDatabase") {
            packageName.set("dev.kmpskills.sample")
        }
    }
}

// Only run real test classes; commonTest helpers (fakes, driver factory) are compiled into the
// same output and the JUnit4 runner would otherwise try to run them as test classes.
tasks.withType<Test>().configureEach {
    include("**/*Test.class")
}
