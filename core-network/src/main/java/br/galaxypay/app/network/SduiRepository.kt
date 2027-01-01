package br.galaxypay.app.network

import br.galaxypay.app.data.SduiCacheDao
import br.galaxypay.app.data.SduiCacheEntity
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import javax.inject.Inject
import javax.inject.Singleton

/**
 * Offline-first SDUI:
 * 1) a home lê o cache do Room na hora (sem esperar rede);
 * 2) pull-to-refresh sincroniza: busca remoto, grava no cache;
 * 3) sem rede/servidor, mantém o cache e avisa — nunca tela vazia.
 * Na simulação (remoteEnabled=false) o "remoto" é conteúdo local.
 */
@Singleton
class SduiRepository @Inject constructor(
    private val config: NetworkConfig,
    private val api: GalaxyApi,
    private val cacheDao: SduiCacheDao
) {
    private var refreshCount = 0

    /** Cache local reativo: home mostra isso antes de qualquer rede. */
    fun observeCachedHome(): Flow<SduiHomeDto?> =
        cacheDao.observe().map { entity ->
            entity?.let {
                SduiHomeDto(it.bannerTitle, it.bannerText, it.updatedAt)
            }
        }

    /** Sincroniza remoto -> cache. Erro com cache = usa cache + alerta. */
    suspend fun syncHome(): NetworkResult<SduiHomeDto> {
        val remote = fetchRemote()
        return when (remote) {
            is NetworkResult.Success -> {
                cacheDao.put(
                    SduiCacheEntity(
                        bannerTitle = remote.data.bannerTitle,
                        bannerText = remote.data.bannerText,
                        updatedAt = remote.data.updatedAt,
                        fetchedAtMillis = System.currentTimeMillis()
                    )
                )
                remote
            }
            is NetworkResult.Error -> {
                val cached = cacheDao.get()
                if (cached != null && !remote.insecureConnection) {
                    // Offline com cache: segue com o que tem, sem travar.
                    NetworkResult.Success(
                        SduiHomeDto(
                            cached.bannerTitle,
                            cached.bannerText,
                            cached.updatedAt
                        )
                    )
                } else {
                    // Conexão insegura sempre alerta, mesmo com cache.
                    remote
                }
            }
        }
    }

    private suspend fun fetchRemote(): NetworkResult<SduiHomeDto> {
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
                SduiHomeDto(title, text, "agora (simulação)")
            )
        }
        return safeApiCall { api.sduiHome() }
    }
}
