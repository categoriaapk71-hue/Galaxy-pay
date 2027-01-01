package br.galaxypay.app.model

/**
 * Estado da home (MVVM): a tela só observa este estado via StateFlow
 * do HomeViewModel. Olho oculta saldo, cartão e valores.
 */
data class HomeUiState(
    val holderName: String = "Kleyson",
    val balanceCents: Long = 125_000L,
    val isBalanceVisible: Boolean = true,
    val cardBlocked: Boolean = false,
    val cardStyle: String = "Órbita",
    val dailyLimitCents: Long = 1_000_000L, // R$ 10.000/dia
    val virtualCardActive: Boolean = false,
    val cardSpentTodayCents: Long = 0L,
    val transactions: List<Transaction> = emptyList(),
    val sduiBannerTitle: String = "Teu dinheiro, tua órbita.",
    val sduiBannerText: String = "Pix, cartão pré-pago e cofrinho num lugar só.",
    val sduiRefreshing: Boolean = false,
    val sduiAlert: String? = null
)

