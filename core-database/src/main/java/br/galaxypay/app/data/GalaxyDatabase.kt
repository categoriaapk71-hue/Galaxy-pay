package br.galaxypay.app.data

import android.content.Context
import androidx.room.Dao
import androidx.room.Database
import androidx.room.Entity
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Room
import androidx.room.RoomDatabase
import br.galaxypay.app.model.Transaction
import kotlinx.coroutines.flow.Flow

/**
 * Room local: histórico de transações simuladas no aparelho.
 * Só dados fictícios/mascarados. No produto real, extrato vive
 * no servidor do parceiro autorizado.
 */
@Entity(tableName = "transactions")
data class TransactionEntity(
    @PrimaryKey val id: String,
    val title: String,
    val amountCents: Long,
    val dateMillis: Long,
    val type: String,
    val destName: String,
    val destDocMasked: String,
    val destInstitution: String,
    val keyMasked: String,
    val originName: String,
    val originDocMasked: String,
    val originInstitution: String,
    val status: String
) {
    fun toModel(): Transaction = Transaction(
        id = id,
        title = title,
        amountCents = amountCents,
        dateMillis = dateMillis,
        type = type,
        destName = destName,
        destDocMasked = destDocMasked,
        destInstitution = destInstitution,
        keyMasked = keyMasked,
        originName = originName,
        originDocMasked = originDocMasked,
        originInstitution = originInstitution,
        status = status
    )

    companion object {
        fun fromModel(tx: Transaction): TransactionEntity = TransactionEntity(
            id = tx.id,
            title = tx.title,
            amountCents = tx.amountCents,
            dateMillis = tx.dateMillis,
            type = tx.type,
            destName = tx.destName,
            destDocMasked = tx.destDocMasked,
            destInstitution = tx.destInstitution,
            keyMasked = tx.keyMasked,
            originName = tx.originName,
            originDocMasked = tx.originDocMasked,
            originInstitution = tx.originInstitution,
            status = tx.status
        )
    }
}

@Dao
interface TransactionDao {
    @Query("SELECT * FROM transactions ORDER BY dateMillis DESC")
    fun observeAll(): Flow<List<TransactionEntity>>

    @Query("SELECT COUNT(*) FROM transactions")
    suspend fun count(): Int

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insert(tx: TransactionEntity)

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(txs: List<TransactionEntity>)
}

/** Cache offline do SDUI da home (offline-first). */
@Entity(tableName = "sdui_cache")
data class SduiCacheEntity(
    @PrimaryKey val id: Int = 1,
    val bannerTitle: String,
    val bannerText: String,
    val updatedAt: String,
    val fetchedAtMillis: Long
)

@Dao
interface SduiCacheDao {
    @Query("SELECT * FROM sdui_cache WHERE id = 1")
    fun observe(): Flow<SduiCacheEntity?>

    @Query("SELECT * FROM sdui_cache WHERE id = 1")
    suspend fun get(): SduiCacheEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun put(cache: SduiCacheEntity)
}

/** Configurações salvas no Room: limite do cartão e cartão virtual. */
@Entity(tableName = "settings")
data class SettingEntity(
    @PrimaryKey val key: String,
    val value: String
)

@Dao
interface SettingDao {
    @Query("SELECT * FROM settings")
    fun observeAll(): Flow<List<SettingEntity>>

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun put(setting: SettingEntity)
}

@Database(
    entities = [TransactionEntity::class, SettingEntity::class, SduiCacheEntity::class],
    version = 2,
    exportSchema = false
)
abstract class GalaxyDatabase : RoomDatabase() {
    abstract fun transactionDao(): TransactionDao
    abstract fun settingDao(): SettingDao
    abstract fun sduiCacheDao(): SduiCacheDao

    companion object {
        @Volatile
        private var instance: GalaxyDatabase? = null

        fun get(context: Context): GalaxyDatabase =
            instance ?: synchronized(this) {
                instance ?: Room.databaseBuilder(
                    context.applicationContext,
                    GalaxyDatabase::class.java,
                    "galaxy_pay_simulacao.db"
                )
                    // SQLCipher: banco cifrado, chave aleatória
                    // protegida pelo Android Keystore (sem senha fixa).
                    .openHelperFactory(
                        net.zetetic.database.sqlcipher.SupportOpenHelperFactory(
                            DatabaseKeyManager.passphrase(context)
                        )
                    )
                    // Simulação: troca de schema recria o banco local.
                    .fallbackToDestructiveMigration()
                    .build().also { instance = it }
            }
    }
}
