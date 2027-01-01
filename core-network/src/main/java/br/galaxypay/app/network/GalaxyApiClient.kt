package br.galaxypay.app.network

import okhttp3.CertificatePinner
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import java.util.concurrent.TimeUnit

object GalaxyApiClient {

    fun okHttp(config: NetworkConfig): OkHttpClient {
        val builder = OkHttpClient.Builder()
            .connectTimeout(15, TimeUnit.SECONDS)
            .readTimeout(20, TimeUnit.SECONDS)
            .writeTimeout(20, TimeUnit.SECONDS)
            // Certificado inválido é recusado pelo Android/OkHttp:
            // nada de TrustManager permissivo aqui.

        if (config.pinningEnabled) {
            val pinner = CertificatePinner.Builder()
            config.certificatePins.forEach { pin ->
                pinner.add(config.pinHost, pin)
            }
            builder.certificatePinner(pinner.build())
        }

        if (config.debugLogging) {
            // Log só em debug e sem token/senha: headers sensíveis
            // são mascarados e corpo não é logado.
            val logging = HttpLoggingInterceptor().apply {
                level = HttpLoggingInterceptor.Level.HEADERS
                redactHeader("Authorization")
                redactHeader("Cookie")
            }
            builder.addInterceptor(logging)
        }
        return builder.build()
    }

    fun retrofit(config: NetworkConfig): Retrofit =
        Retrofit.Builder()
            .baseUrl(config.baseUrl)
            .client(okHttp(config))
            .addConverterFactory(GsonConverterFactory.create())
            .build()

    fun api(config: NetworkConfig): GalaxyApi =
        retrofit(config).create(GalaxyApi::class.java)
}
