import org.jetbrains.compose.desktop.application.dsl.TargetFormat

plugins {
    kotlin("jvm") version "2.4.21"
    kotlin("plugin.compose") version "2.4.21"
    id("org.jetbrains.compose") version "1.12.2"
}

group = "it.luma.tapo.desktop"
version = "1.03"

dependencies {
    implementation(compose.desktop.currentOs)
    implementation(compose.material3)
    implementation(compose.materialIconsExtended)
    implementation(compose.components.resources)

    implementation("org.json:json:20240303")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.11.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-swing:1.11.0")

    testImplementation("junit:junit:4.13.2")
}

kotlin {
    jvmToolchain(21)
}

tasks.withType<Test> {
    useJUnit()
}

compose.desktop {
    application {
        mainClass = "it.luma.tapo.desktop.MainKt"

        nativeDistributions {
            // Exe/Msi -> Windows, Deb -> Linux. Compose Desktop non genera un vero
            // file `.AppImage`: l'AppImage per Linux viene assemblasto dallo script
            // `packaging/linux/build-appimage.sh` partendo dall'app-image di jpackage
            // (`createDistributable`), che è già autoconsistente (launcher + JRE).
            targetFormats(TargetFormat.Exe, TargetFormat.Deb)
            packageName = "LumaPerTapo"
            packageVersion = "1.0.3"
            description = "Luma per Tapo: controllo locale delle lampadine smart TP-Link Tapo"
            vendor = "Luma"
            copyright = "Copyright © 2026 Luma"

            linux {
                // Nome del pacchetto .deb (minuscolo, senza spazi, come da policy Debian).
                packageName = "luma-per-tapo"
                debMaintainer = "ValerioMassimo <122263545+ValerioMassimoDeCecco@users.noreply.github.com>"
                menuGroup = "Luma"
                appCategory = "Utility"
                shortcut = true
                iconFile.set(project.file("src/main/composeResources/drawable/ic_launcher.png"))
            }

            windows {
                menu = true
                shortcut = true
                dirChooser = true
                perUserInstall = true
                menuGroup = "Luma"
                upgradeUuid = "68c5b3b1-3837-4b5b-8671-8b02c89f5c40"
                iconFile.set(project.file("src/main/composeResources/files/luma.ico"))
            }
        }
    }
}
