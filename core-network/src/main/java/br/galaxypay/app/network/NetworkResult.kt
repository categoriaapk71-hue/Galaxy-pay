package br.galaxypay.app.network

import java.io.IOException
import javax.net.ssl.SSLPeerUnverifiedException

sealed interface NetworkResult<out T> {
    data class Success<T>(val data: T) : NetworkResult<T>
    data class Error(val message: String, val insecureConnection: Boolean = false) :
        NetworkResult<Nothing>
}

/**
 * Executa chamada de rede traduzindo erro pra linguagem simples.
 * Certificado inválido/pinning falhou = alerta de conexão insegura:
 * nunca seguir, nunca pedir senha/CPF nessa tela.
 */
suspend fun <T> safeApiCall(block: suspend () -> T): NetworkResult<T> =
    try {
        NetworkResult.Success(block())
    } catch (e: SSLPeerUnverifiedException) {
        NetworkResult.Error(
            message = "Conexão insegura: o certificado do servidor não " +
                "confere. Não digita senha nem CPF. Tenta de novo numa " +
                "rede confiável ou fala com a gente pelo app.",
            insecureConnection = true
        )
    } catch (e: IOException) {
        NetworkResult.Error("Sem conexão com o servidor. Confere a internet e tenta de novo.")
    } catch (e: Exception) {
        NetworkResult.Error("Algo deu errado na conexão. Tenta de novo daqui a pouco.")
    }
