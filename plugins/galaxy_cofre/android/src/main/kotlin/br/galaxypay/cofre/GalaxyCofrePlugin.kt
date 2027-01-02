package br.galaxypay.cofre

import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.hardware.biometrics.BiometricManager
import android.nfc.NfcAdapter
import android.os.Build
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.view.WindowManager
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/// Plugin local Galaxy Pay: banco local seguro (Passo 5) + FLAG_SECURE.
/// Fica em plugin pra sobreviver ao `flutter create` do CI, que regenera
/// a MainActivity. Chave AES-256 gerada no aparelho, guardada no Android
/// Keystore, nunca no código e nunca vista pelo Dart.
class GalaxyCofrePlugin : FlutterPlugin, ActivityAware {
    private lateinit var contexto: Context
    private var canal: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        contexto = binding.applicationContext
        canal = MethodChannel(binding.binaryMessenger, CANAL_COFRE)
        canal?.setMethodCallHandler { chamada, resultado ->
            try {
                when (chamada.method) {
                    "salvar" -> {
                        val texto = chamada.argument<String>("texto")
                        if (texto == null) resultado.error("argumento", "texto ausente", null)
                        else { salvarCifrado(texto); resultado.success(true) }
                    }
                    "ler" -> resultado.success(lerCifrado())
                    "apagar" -> { arquivoCofre().delete(); resultado.success(true) }
                    // Detecção real de biometria/NFC do aparelho.
                    // Só informa; prompt de desbloqueio e Pix por
                    // aproximação entram com conta/parceiro de verdade.
                    "capacidades" -> resultado.success(capacidades())
                    else -> resultado.notImplemented()
                }
            } catch (e: Exception) {
                // Só mexe no cache se o erro foi do cofre mesmo;
                // erro de detecção nunca apaga dado guardado.
                if (chamada.method in listOf("salvar", "ler", "apagar")) {
                    arquivoCofre().delete()
                }
                if (chamada.method == "ler") resultado.success(null)
                else resultado.error("cofre", e.message, null)
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        canal?.setMethodCallHandler(null); canal = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) = protegerTela(binding.activity)
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = protegerTela(binding.activity)
    override fun onDetachedFromActivityForConfigChanges() {}
    override fun onDetachedFromActivity() {}

    private fun protegerTela(activity: Activity) {
        // FLAG_SECURE: sem print/gravação, escondido nos recentes.
        activity.window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }

    /// Biometria e NFC reais deste aparelho, lidos do sistema.
    private fun capacidades(): Map<String, Boolean> {
        val pm = contexto.packageManager
        val hardwareBio = pm.hasSystemFeature(PackageManager.FEATURE_FINGERPRINT) ||
            (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                (pm.hasSystemFeature(PackageManager.FEATURE_FACE) ||
                    pm.hasSystemFeature(PackageManager.FEATURE_IRIS)))
        var cadastrada = false
        // canAuthenticate(int) existe do Android 11 (API 30) pra cima.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val gerente = contexto.getSystemService(BiometricManager::class.java)
            cadastrada = gerente?.canAuthenticate(
                BiometricManager.Authenticators.BIOMETRIC_WEAK
            ) == BiometricManager.BIOMETRIC_SUCCESS
        }
        val nfc = NfcAdapter.getDefaultAdapter(contexto)
        return mapOf(
            "biometriaHardware" to hardwareBio,
            "biometriaCadastrada" to cadastrada,
            "nfcHardware" to (nfc != null),
            "nfcLigado" to (nfc?.isEnabled == true)
        )
    }

    private fun arquivoCofre(): File = File(contexto.filesDir, "galaxy_cache.enc")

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
        val temporario = File(contexto.filesDir, "galaxy_cache.enc.tmp")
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
        private const val CANAL_COFRE = "br.galaxypay/cofre"
        private const val ALIAS_CHAVE = "galaxy_cache_key"
    }
}
