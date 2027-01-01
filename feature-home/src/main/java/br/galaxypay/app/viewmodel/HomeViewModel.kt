package br.galaxypay.app.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import br.galaxypay.app.data.GalaxyDatabase
import br.galaxypay.app.data.LocalStore
import br.galaxypay.app.data.TransactionEntity
import br.galaxypay.app.model.HomeUiState
import br.galaxypay.app.model.Transaction
import br.galaxypay.app.model.maskPixKey
import br.galaxypay.app.network.NetworkResult
import br.galaxypay.app.network.SduiRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch
import java.util.UUID

@dagger.hilt.android.lifecycle.HiltViewModel
class HomeViewModel @javax.inject.Inject constructor(
    private val store: LocalStore,
    database: GalaxyDatabase,
    private val sduiRepository: SduiRepository
) : ViewModel() {

    private val dao = database.transactionDao()
    private val settingDao = database.settingDao()

    private val _uiState = MutableStateFlow(loadSettings())
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    init {
        // Histórico reativo vindo do Room.
        viewModelScope.launch {
            if (dao.count() == 0) {
                dao.insertAll(seedTransactions().map { TransactionEntity.fromModel(it) })
            }
            launch {
                settingDao.observeAll().collect { settings ->
                    val map = settings.associate { it.key to it.value }
                    _uiState.update { state ->
                        state.copy(
                            dailyLimitCents = map["daily_limit_cents"]?.toLongOrNull()
                                ?: state.dailyLimitCents,
                            virtualCardActive = map["virtual_card_active"] == "true"
                        )
                    }
                }
            }
            launch {
                // Offline-first: banner do cache aparece na hora.
                sduiRepository.observeCachedHome().collect { cached ->
                    if (cached != null) {
                        _uiState.update {
                            it.copy(
                                sduiBannerTitle = cached.bannerTitle,
                                sduiBannerText = cached.bannerText
                            )
                        }
                    }
                }
            }
            dao.observeAll().collect { entities ->
                val txs = entities.map { it.toModel() }
                val startOfDay = java.util.Calendar.getInstance().apply {
                    set(java.util.Calendar.HOUR_OF_DAY, 0)
                    set(java.util.Calendar.MINUTE, 0)
                    set(java.util.Calendar.SECOND, 0)
                    set(java.util.Calendar.MILLISECOND, 0)
                }.timeInMillis
                val spentToday = txs
                    .filter {
                        it.type == "Compra no cartão pré-pago" &&
                            it.dateMillis >= startOfDay
                    }
                    .sumOf { -it.amountCents }
                _uiState.update { state ->
                    state.copy(
                        transactions = txs,
                        cardSpentTodayCents = spentToday
                    )
                }
            }
        }
    }

    private fun loadSettings(): HomeUiState {
        val s = store.loadSettings()
        return HomeUiState(
            balanceCents = s.balanceCents,
            isBalanceVisible = s.isBalanceVisible,
            cardBlocked = s.cardBlocked,
            cardStyle = s.cardStyle
        )
    }

    private fun persistSettings() {
        val s = _uiState.value
        store.saveSettings(
            LocalStore.Settings(
                balanceCents = s.balanceCents,
                isBalanceVisible = s.isBalanceVisible,
                cardBlocked = s.cardBlocked,
                cardStyle = s.cardStyle
            )
        )
    }

    private fun seedTransactions(): List<Transaction> {
        val now = System.currentTimeMillis()
        return listOf(
            Transaction(
                id = "GP-DEMO-0002",
                title = "Pix enviado",
                amountCents = -25_000L,
                dateMillis = now - 86_400_000L,
                type = "Transferência Pix",
                destName = "Maria Exemplo",
                destDocMasked = "***.444.777-**",
                destInstitution = "Banco Exemplo S.A. (fictício)",
                keyMasked = "ma***@teste.com"
            ),
            Transaction(
                id = "GP-DEMO-0001",
                title = "Depósito simulado",
                amountCents = 150_000L,
                dateMillis = now - 172_800_000L,
                type = "Depósito",
                destName = "Kleyson Silva Magalhães",
                destDocMasked = "***.***.***-**",
                destInstitution = "Galaxy Pay (parceiro autorizado em preparação)",
                keyMasked = "-"
            )
        )
    }

    fun toggleBalanceVisibility() {
        _uiState.update { it.copy(isBalanceVisible = !it.isBalanceVisible) }
        persistSettings()
    }

    fun setCardBlocked(blocked: Boolean) {
        _uiState.update { it.copy(cardBlocked = blocked) }
        persistSettings()
    }

    fun setCardStyle(style: String) {
        _uiState.update { it.copy(cardStyle = style) }
        persistSettings()
    }

    /**
     * Pix simulado: valida saldo, debita, grava no Room (histórico
     * atualiza sozinho) e devolve a movimentação pro comprovante.
     * Null se não tiver saldo.
     */
    fun sendPix(
        amountCents: Long,
        rawKey: String,
        destName: String,
        destDocMasked: String,
        destInstitution: String
    ): Transaction? {
        val current = _uiState.value
        if (amountCents <= 0 || amountCents > current.balanceCents) return null

        val tx = Transaction(
            id = "GP-" + UUID.randomUUID().toString().take(8).uppercase(),
            title = "Pix enviado",
            amountCents = -amountCents,
            dateMillis = System.currentTimeMillis(),
            type = "Transferência Pix",
            destName = destName,
            destDocMasked = destDocMasked,
            destInstitution = destInstitution,
            keyMasked = maskPixKey(rawKey)
        )
        _uiState.update { it.copy(balanceCents = it.balanceCents - amountCents) }
        persistSettings()
        viewModelScope.launch { dao.insert(TransactionEntity.fromModel(tx)) }
        return tx
    }

    /** Depositar/Receber Pix simulado: entra saldo fictício e grava no Room. */
    fun deposit(amountCents: Long, viaPix: Boolean): Transaction? {
        if (amountCents <= 0) return null
        val tx = Transaction(
            id = "GP-" + UUID.randomUUID().toString().take(8).uppercase(),
            title = if (viaPix) "Pix recebido" else "Depósito simulado",
            amountCents = amountCents,
            dateMillis = System.currentTimeMillis(),
            type = if (viaPix) "Pix recebido" else "Depósito",
            destName = "Kleyson Silva Magalhães",
            destDocMasked = "***.***.***-**",
            destInstitution = "Galaxy Pay (parceiro autorizado em preparação)",
            keyMasked = if (viaPix) "kleyson@galaxypay.teste" else "-",
            originName = if (viaPix) "Pagador Exemplo" else "Depósito de teste",
            originDocMasked = "***.111.222-**",
            originInstitution = "Banco Exemplo S.A. (fictício)"
        )
        _uiState.update { it.copy(balanceCents = it.balanceCents + amountCents) }
        persistSettings()
        viewModelScope.launch { dao.insert(TransactionEntity.fromModel(tx)) }
        return tx
    }

    /**
     * Compra no cartão pré-pago (simulação): debita do saldo na hora,
     * respeita bloqueio, saldo e limite diário, grava no Room e
     * devolve a movimentação pro comprovante. Sem fatura: pré-pago
     * só gasta o que já tem na conta. Null se recusada.
     */
    fun cardPurchase(amountCents: Long, merchant: String): Transaction? {
        val current = _uiState.value
        if (amountCents <= 0 || merchant.isBlank()) return null
        if (current.cardBlocked) return null
        if (amountCents > current.balanceCents) return null
        if (current.cardSpentTodayCents + amountCents > current.dailyLimitCents) {
            return null
        }
        val tx = Transaction(
            id = "GP-" + UUID.randomUUID().toString().take(8).uppercase(),
            title = "Compra no cartão",
            amountCents = -amountCents,
            dateMillis = System.currentTimeMillis(),
            type = "Compra no cartão pré-pago",
            destName = merchant.trim(),
            destDocMasked = "***.***.***-**",
            destInstitution = "Estabelecimento (simulação)",
            keyMasked = "-",
            originName = "Kleyson Silva Magalhães",
            originDocMasked = "***.***.***-**",
            originInstitution = "Galaxy Pay cartão pré-pago •••• 6180 (simulação)"
        )
        _uiState.update {
            it.copy(
                balanceCents = it.balanceCents - amountCents,
                cardSpentTodayCents = it.cardSpentTodayCents + amountCents
            )
        }
        persistSettings()
        viewModelScope.launch { dao.insert(TransactionEntity.fromModel(tx)) }
        return tx
    }

    /** Limite diário do cartão, salvo no Room. */
    fun setDailyLimitCents(cents: Long) {
        val clamped = cents.coerceIn(10_000L, 1_000_000L)
        _uiState.update { it.copy(dailyLimitCents = clamped) }
        viewModelScope.launch {
            settingDao.put(
                br.galaxypay.app.data.SettingEntity("daily_limit_cents", clamped.toString())
            )
        }
    }

    /** Cartão virtual liga/desliga, salvo no Room. */
    fun setVirtualCardActive(active: Boolean) {
        _uiState.update { it.copy(virtualCardActive = active) }
        viewModelScope.launch {
            settingDao.put(
                br.galaxypay.app.data.SettingEntity(
                    "virtual_card_active",
                    active.toString()
                )
            )
        }
    }

    /** Pull-to-refresh da home: busca o SDUI e atualiza o banner. */
    fun refreshSdui() {
        if (_uiState.value.sduiRefreshing) return
        _uiState.update { it.copy(sduiRefreshing = true, sduiAlert = null) }
        viewModelScope.launch {
            when (val result = sduiRepository.syncHome()) {
                is NetworkResult.Success -> _uiState.update {
                    it.copy(
                        sduiBannerTitle = result.data.bannerTitle,
                        sduiBannerText = result.data.bannerText,
                        sduiRefreshing = false,
                        sduiAlert = null
                    )
                }
                is NetworkResult.Error -> _uiState.update {
                    it.copy(
                        sduiRefreshing = false,
                        // Conexão insegura vira alerta visível na home.
                        sduiAlert = result.message
                    )
                }
            }
        }
    }
}
