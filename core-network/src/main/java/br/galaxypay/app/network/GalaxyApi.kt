package br.galaxypay.app.network

import retrofit2.http.GET

/** SDUI: o servidor manda o conteúdo da home, o app só desenha. */
data class SduiHomeDto(
    val bannerTitle: String = "Novidades da tua órbita",
    val bannerText: String = "Teu dinheiro, tua órbita.",
    val updatedAt: String = ""
)

interface GalaxyApi {
    @GET("sdui/home")
    suspend fun sduiHome(): SduiHomeDto

    @GET("health")
    suspend fun health(): Map<String, String>
}
