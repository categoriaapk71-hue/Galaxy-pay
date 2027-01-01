package br.galaxypay.app.security

import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import androidx.fragment.app.FragmentActivity

/**
 * Biometria preparada: digital/rosto antes de liberar a home no app real.
 * Na simulação ela é opcional (botão em Ajuda) pra não travar o teste
 * em aparelho sem digital cadastrada. Nunca pedir senha/CPF aqui.
 */
object BiometricGate {

    fun isAvailable(activity: FragmentActivity): Boolean {
        val result = BiometricManager.from(activity)
            .canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK)
        return result == BiometricManager.BIOMETRIC_SUCCESS
    }

    fun authenticate(
        activity: FragmentActivity,
        onSuccess: () -> Unit,
        onError: (String) -> Unit
    ) {
        if (!isAvailable(activity)) {
            onError("Biometria não disponível neste aparelho (simulação segue sem travar).")
            return
        }
        val executor = ContextCompat.getMainExecutor(activity)
        val prompt = BiometricPrompt(
            activity,
            executor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(
                    result: BiometricPrompt.AuthenticationResult
                ) {
                    onSuccess()
                }

                override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                    onError(errString.toString())
                }
            }
        )
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle("Galaxy Pay")
            .setSubtitle("Confirma que é tu pra continuar")
            .setNegativeButtonText("Cancelar")
            .build()
        prompt.authenticate(info)
    }
}
