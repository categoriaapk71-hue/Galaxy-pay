package br.galaxypay.app.network

import kotlinx.coroutines.delay
import javax.inject.Inject
import javax.inject.Singleton

/**
 * SDUI da home com pull-to-refresh.
 * Na simulação (remoteEnabled=false) devolve conteúdo local de
 * exemplo, sem rede. Com servidor do parceiro, busca via Retrofit
 * e traduz erro (incl. conexão insegura) via safeApiCall.
 */
@Singleton
class SduiRepository @Inject constructor(
    private val config: NetworkConfig,
    private val api: GalaxyApi
) {
    private var refreshCount = 0

    suspend fun refreshHome(): NetworkResult<SduiHomeDto> {
        if (!config.remoteEnabled) {
            delay(600) // simula a ida ao servidor
            refreshCount++
            val banners = listOf(
                "Teu dinheiro, tua órbita." to
                    "Pix, cartão pré-pago e cofrinho num lugar só.",
                "Órbita Segura" to
                    "Nunca passa senha ou código pra ninguém, nem pra gente.",
                "Galaxy Coin" to
                    "1 coin por real gasto na proposta Galaxy Pay."
            )
            val (title, text) = banners[refreshCount % banners.size]
            return NetworkResult.Success(
                SduiHomeDto(
                    bannerTitle = title,
                    bannerText = text,
                    updatedAt = "agora (simulação)"
                )
            )
        }
        return safeApiCall { api.sduiHome() }
    }
}
