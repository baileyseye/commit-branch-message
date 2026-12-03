plugins {
    id("java")
    id("org.jetbrains.intellij.platform") version "2.20.1"
}

group = "com.github.baileyseye"
version = "1.0.0"

repositories {
    mavenCentral()
    intellijPlatform {
        defaultRepositories()
    }
}

dependencies {
    intellijPlatform {
        // Compile against a published IntelliJ IDEA release, so the build is
        // reproducible on any machine. Developers can still point the build at
        // a local installation with -PlocalIdePath="C:/path/to/IntelliJ IDEA".
        val localIdePath = providers.gradleProperty("localIdePath").orNull
        if (localIdePath.isNullOrBlank()) {
            // IntelliJ IDEA Community is no longer published as a separate
            // distribution since 2025.3; the unified IDEA artifact is used.
            intellijIdea("2026.2.4")
        } else {
            local(localIdePath)
        }

        // Git API (git4idea) and the VCS module are required by the plugin.
        bundledPlugin("Git4Idea")
        bundledModule("com.intellij.modules.vcs")
    }

    testImplementation("org.junit.jupiter:junit-jupiter:5.11.4")
    testRuntimeOnly("org.junit.platform:junit-platform-launcher")
}

java {
    toolchain {
        languageVersion.set(JavaLanguageVersion.of(25))
    }
}

tasks.withType<JavaCompile>().configureEach {
    options.encoding = "UTF-8"
    options.release.set(21)
}

tasks.test {
    useJUnitPlatform()
}

intellijPlatform {
    buildSearchableOptions = false

    pluginConfiguration {
        name = "Branch Commit Message"
        version = project.version.toString()

        changeNotes = """
            <ul>
                <li>Initial release.</li>
                <li>Prefills the commit message with the current Git branch name.</li>
                <li>Adds the mandatory blank line and places the caret on the body line.</li>
                <li>Refreshes the subject when the branch changes until you start editing.</li>
            </ul>
        """.trimIndent()

        ideaVersion {
            // IntelliJ IDEA 2026.2 (build 262) and newer.
            sinceBuild = "262"
        }

        vendor {
            name = "baileyseye"
            url = "https://github.com/baileyseye/commit-branch-message"
        }
    }

    signing {
        certificateChain = providers.environmentVariable("CERTIFICATE_CHAIN")
        privateKey = providers.environmentVariable("PRIVATE_KEY")
        password = providers.environmentVariable("PRIVATE_KEY_PASSWORD")
    }

    publishing {
        token = providers.environmentVariable("PUBLISH_TOKEN")
        channels = listOf("default")
    }
}
