plugins {
  id("org.gradle.toolchains.foojay-resolver-convention") version "1.0.0"
}

rootProject.name = "demo"

dependencyResolutionManagement {
  repositories {
    // Prefer the local publication while this release is rolling out to Maven Central.
    if (providers.gradleProperty("nakshaUseMavenLocal").orNull != "false") {
      mavenLocal {
        content { includeGroup("io.github.naksha-oss") }
      }
    }
    mavenCentral()
    maven("https://repo.osgeo.org/repository/release/")
  }
}
