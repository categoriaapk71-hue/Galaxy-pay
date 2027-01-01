package br.galaxypay.app.network.di

import br.galaxypay.core.network.BuildConfig
import br.galaxypay.app.network.GalaxyApi
import br.galaxypay.app.network.GalaxyApiClient
import br.galaxypay.app.network.NetworkConfig
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

/** Hilt conecta :core-network com o resto do app. */
@Module
@InstallIn(SingletonComponent::class)
object NetworkModule {

    @Provides
    @Singleton
    fun provideNetworkConfig(): NetworkConfig = NetworkConfig(
        // Pins vazios até existir servidor real (nada inventado).
        certificatePins = emptyList(),
        // Logging de rede só em build debug, sem token.
        debugLogging = BuildConfig.DEBUG,
        remoteEnabled = false
    )

    @Provides
    @Singleton
    fun provideGalaxyApi(config: NetworkConfig): GalaxyApi =
        GalaxyApiClient.api(config)
}
