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

// file_picker 10.2.4 is old: it compiles Java for 11 but asks Kotlin for 1.8 ("Inconsistent JVM
// Target Compatibility"), and it builds against Android 34 while the lifecycle plugin needs 36.
// Its Kotlin follows its Java and it builds against the app's SDK.
subprojects {
    if (project.name == "file_picker") {
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
        }
        val raiseSdk: Project.() -> Unit = {
            extensions.configure<com.android.build.gradle.LibraryExtension> { compileSdk = 36 }
        }
        if (state.executed) raiseSdk() else afterEvaluate { raiseSdk() }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
