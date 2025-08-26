allprojects {
    repositories {
        google()
        mavenCentral()
    }

    afterEvaluate {
        if (project.extensions.findByName("android") is com.android.build.gradle.BaseExtension) {
            val androidExtension = project.extensions.getByName("android") as com.android.build.gradle.BaseExtension
            if (androidExtension.namespace == null) {
                androidExtension.namespace = "com.example.${project.name.replace('-', '_')}"
            }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
