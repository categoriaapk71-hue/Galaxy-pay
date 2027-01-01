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
    }
}
rootProject.name = "GalaxyPayKotlin"
include(":app", ":core-ui", ":core-database", ":core-network", ":feature-pix", ":feature-cards", ":feature-home")
