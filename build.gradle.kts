plugins {
  application
  alias(libs.plugins.kotlin.jvm)
}

kotlin {
  jvmToolchain(23)
}

dependencies {
  implementation(libs.bundles.naksha.libs)
  implementation(libs.bundles.naksha.impl)
}

application {
  mainClass.set("MainKt")
}

tasks.withType<JavaCompile> {
  options.encoding = "UTF-8"
}
