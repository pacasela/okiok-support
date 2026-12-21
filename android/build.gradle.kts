allprojects {
    repositories {
        google()
        mavenCentral()
        // RuStore Push SDK (ru.rustore.sdk:pushclient).
        maven(url = "https://nexus-external.rustore.ru/repository/maven-rustore-exposed/")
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

// flutter_local_notifications pulls desugar_jdk_libs 2.1.4 for its lint model.
// The environment's offline Maven cache only has the complete 2.1.5 artifact
// set, so pin both the library and its configuration artifact.
subprojects {
    configurations.configureEach {
        resolutionStrategy.force(
            "com.android.tools:desugar_jdk_libs:2.1.5",
            "com.android.tools:desugar_jdk_libs_configuration:2.1.5",
        )
    }
}

// Plugin lint tasks crash on this AGP/lint combination (a lint bug in the
// CommentDetector when parsing JavaDoc). Lint is static analysis and is not
// required to assemble the APK; `flutter analyze` covers the Dart side.
subprojects {
    tasks.configureEach {
        if (name.startsWith("lintVital") ||
            name.startsWith("lintAnalyze") ||
            name.contains("LintModel")
        ) {
            enabled = false
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
