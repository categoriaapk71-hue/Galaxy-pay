package br.galaxypay.galaxy_pay

import android.os.Bundle
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // FLAG_SECURE: impede print/gravação da tela e esconde o
        // conteúdo do Galaxy Pay nos aplicativos recentes.
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Banco local seguro (Passo 5): o Dart manda o JSON do cache
        // (home/saldo/extrato recentes) e aqui ele é cifrado com
        // AES-256-GCM. A chave é gerada NESTE aparelho e mora no
        // Android Keystore (cofre seguro do sistema): nunca sai de
        // lá, nunca está escrita no código e o Dart nunca a vê.
        // Arquivo cifrado fica na pasta privada do app.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CANAL_COFRE)
            .setMethodCallHandler { chamada, resultado ->
                try {
                    when (chamada.method) {
                        "salvar", "gravar" -> {
                            val texto = chamada.argument<String>("texto")
                                ?: chamada.argument<String>("valor")
                            if (texto == null) {
                                resultado.error("argumento", "texto ausente", null)
                            } else {
                                salvarCifrado(texto)
                                resultado.success(true)
                            }
                        }
                        "ler" -> resultado.success(lerCifrado())
                        "apagar" -> {
                            arquivoCofre().delete()
                            resultado.success(true)
                        }
                        else -> resultado.notImplemented()
                    }
                } catch (e: Exception) {
                    // Chave invalidada (troca de bloqueio de tela etc.)
                    // ou arquivo corrompido: apaga e o app recomeça
                    // do cache vazio, sem travar a abertura.
                    arquivoCofre().delete()
                    if (chamada.method == "ler") {
                        resultado.success(null)
                    } else {
                        resultado.error("cofre", e.message, null)
                    }
                }
            }
    }

    private fun arquivoCofre(): File = File(filesDir, "galaxy_cache.enc")

    /// Chave AES-256 do cofre: cria na primeira vez, reusa depois.
    private fun chaveCofre(): SecretKey {
        val cofre = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }
        (cofre.getEntry(ALIAS_CHAVE, null) as? KeyStore.SecretKeyEntry)
            ?.let { return it.secretKey }
        val gerador = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore"
        )
        gerador.init(
            KeyGenParameterSpec.Builder(
                ALIAS_CHAVE,
                KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
            )
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .build()
        )
        return gerador.generateKey()
    }

    private fun salvarCifrado(texto: String) {
        val cifra = Cipher.getInstance("AES/GCM/NoPadding")
        cifra.init(Cipher.ENCRYPT_MODE, chaveCofre())
        val iv = cifra.iv // IV novo a cada gravação (nunca reusar)
        val cifrado = cifra.doFinal(texto.toByteArray(Charsets.UTF_8))
        // Formato: [1 byte tamanho do IV][IV][texto cifrado+tag GCM]
        val destino = arquivoCofre()
        val temporario = File(filesDir, "galaxy_cache.enc.tmp")
        temporario.outputStream().use { saida ->
            saida.write(iv.size)
            saida.write(iv)
            saida.write(cifrado)
        }
        // Troca atômica: queda no meio não corrompe o cache anterior.
        if (!temporario.renameTo(destino)) {
            temporario.copyTo(destino, overwrite = true)
            temporario.delete()
        }
    }

    private fun lerCifrado(): String? {
        val arquivo = arquivoCofre()
        if (!arquivo.exists()) return null
        val bytes = arquivo.readBytes()
        if (bytes.size < 2) return null
        val tamanhoIv = bytes[0].toInt()
        if (tamanhoIv <= 0 || bytes.size <= 1 + tamanhoIv) return null
        val iv = bytes.copyOfRange(1, 1 + tamanhoIv)
        val cifrado = bytes.copyOfRange(1 + tamanhoIv, bytes.size)
        val cifra = Cipher.getInstance("AES/GCM/NoPadding")
        cifra.init(
            Cipher.DECRYPT_MODE, chaveCofre(), GCMParameterSpec(128, iv)
        )
        return String(cifra.doFinal(cifrado), Charsets.UTF_8)
    }

    companion object {
        private const val CANAL_COFRE = "br.galaxypay.galaxy_pay/cofre"
        private const val ALIAS_CHAVE = "galaxy_cache_key"
    }
}
