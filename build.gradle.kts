// Plugins na raiz; cada módulo aplica o que usa.
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("com.android.library") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "2.0.20" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.0.20" apply false
    id("com.google.devtools.ksp") version "2.0.20-1.0.24" apply false
    id("com.google.dagger.hilt.android") version "2.52" apply false
}


// Diagnostico CI temporario.
gradle.buildFinished {
    failure?.let {
        var e: Throwable? = it
        val msgs = mutableListOf<String>()
        while (e != null) { msgs += e.toString(); e = e.cause }
        println("::error::BUILDFAIL " + msgs.joinToString(" | ").replace("\n", " ").take(3000))
        rootDir.walkTopDown().maxDepth(8).filter { it.isFile && (it.name.endsWith(".log") || it.name == "errors.txt") && it.path.contains("/build/") }.take(20).forEach { f ->
            runCatching { f.readLines().filter { it.startsWith("e: ") || it.contains("error:") }.take(10).forEach { println("::error::KOTLIN " + it.take(500)) } }
        }
    }
}
