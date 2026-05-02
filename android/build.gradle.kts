allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    
    if (project.name != "app") {
        project.evaluationDependsOn(":app")
    }

    plugins.whenPluginAdded {
        if (this.javaClass.name.contains("AppPlugin") || this.javaClass.name.contains("LibraryPlugin")) {
            val android = project.extensions.findByName("android") as? com.android.build.gradle.BaseExtension
            android?.apply {
                // Handle Namespace
                if (namespace == null) {
                    val sanitizedName = project.name
                        .replace("-", ".")
                        .replace("_", ".")
                        .split(".")
                        .joinToString(".") { part ->
                            if (listOf("package", "class", "interface", "fun", "val", "var", "object", "typealias").contains(part)) {
                                "${part}pkg"
                            } else {
                                part
                            }
                        }
                    namespace = "com.nova.player.$sanitizedName"
                }
                
                // Use Java 17 as standard
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_17
                    targetCompatibility = JavaVersion.VERSION_17
                }
            }
        }
    }
    
    // Force Java 17 where possible
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }

    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    // Manifest Patcher
    tasks.matching { it.name.contains("process") && it.name.contains("Manifest") }.all {
        doFirst {
            val manifestFile = file("src/main/AndroidManifest.xml")
            if (manifestFile.exists()) {
                try {
                    var content = manifestFile.readText()
                    if (content.contains("package=")) {
                        content = content.replace(Regex("package=\"[^\"]*\""), "")
                        manifestFile.writeText(content)
                        println("NovaPlayer: Patched manifest for ${project.name}")
                    }
                } catch (e: Exception) {
                    println("NovaPlayer: Failed to patch manifest for ${project.name}: ${e.message}")
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
