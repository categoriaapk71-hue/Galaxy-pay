package br.galaxypay.app.di

import android.content.Context
import br.galaxypay.app.data.GalaxyDatabase
import br.galaxypay.app.data.LocalStore
import br.galaxypay.app.data.SduiCacheDao
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import javax.inject.Singleton

/** Injeção de dependência (Hilt): banco Room e preferências locais. */
@Module
@InstallIn(SingletonComponent::class)
object AppModule {

    @Provides
    @Singleton
    fun provideDatabase(@ApplicationContext context: Context): GalaxyDatabase =
        GalaxyDatabase.get(context)

    @Provides
    @Singleton
    fun provideSduiCacheDao(database: GalaxyDatabase): SduiCacheDao =
        database.sduiCacheDao()

    @Provides
    @Singleton
    fun provideLocalStore(@ApplicationContext context: Context): LocalStore =
        LocalStore(context)
}
