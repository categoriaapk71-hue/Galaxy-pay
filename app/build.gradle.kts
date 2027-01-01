plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
    id("com.google.devtools.ksp")
    id("com.google.dagger.hilt.android")
}

android {
    namespace = "br.galaxypay.app"
    compileSdk = 34

    defaultConfig {
        applicationId = "br.galaxypay.app"
        minSdk = 24
        targetSdk = 34
        versionCode = 2
        versionName = "1.1.0-kotlin"
    }

    // Variants: simulacao (teste, dados fictícios) x producao
    // (só entra com parceiro autorizado; hoje também simulada).
    flavorDimensions += "ambiente"
    productFlavors {
        create("simulacao") {
            dimension = "ambiente"
            applicationIdSuffix = ".simulacao"
            versionNameSuffix = "-simulacao"
            buildConfigField("boolean", "SIMULACAO", "true")
        }
        create("producao") {
            dimension = "ambiente"
            buildConfigField("boolean", "SIMULACAO", "false")
        }
    }

    buildTypes {
        debug {
            isMinifyEnabled = false
        }
        release {
            // R8: ofusca e encolhe. Assinatura oficial fora do repo;
            // sem chave, release usa debug signing só pra teste interno.
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    // AAB: Play entrega só o split do aparelho (ABI/densidade/idioma).
    bundle {
        language { enableSplit = true }
        density { enableSplit = true }
        abi { enableSplit = true }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
    buildFeatures {
        compose = true
        buildConfig = true
    }
    packaging {
        resources {
            excludes += "/META-INF/{AL2.0,LGPL2.1}"
        }
    }
}

dependencies {
    implementation(project(":core-ui"))
    implementation(project(":core-database"))
    implementation(project(":core-network"))
    implementation(project(":feature-pix"))
    implementation(project(":feature-cards"))
    implementation(project(":feature-home"))

    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.fragment:fragment-ktx:1.8.5")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.8.4")
    implementation("androidx.activity:activity-compose:1.9.2")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.4")
    implementation("androidx.lifecycle:lifecycle-viewmodel-compose:2.8.4")
    implementation("androidx.navigation:navigation-compose:2.7.7")
    implementation("androidx.hilt:hilt-navigation-compose:1.2.0")
    implementation("com.google.dagger:hilt-android:2.52")
    ksp("com.google.dagger:hilt-compiler:2.52")

    val composeBom = platform("androidx.compose:compose-bom:2024.09.00")
    implementation(composeBom)
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.ui:ui-graphics")
    implementation("androidx.compose.ui:ui-tooling-preview")
    implementation("androidx.compose.material3:material3")
    implementation("androidx.compose.material:material-icons-extended")
    debugImplementation("androidx.compose.ui:ui-tooling")
}
