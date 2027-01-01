package br.galaxypay.app.data

import android.content.Context

/**
 * Preferências simples da simulação (saldo fictício, olho, cartão).
 * O histórico de transações fica no Room (GalaxyDatabase).
 * Nunca guardar CPF completo, senha ou dado bancário real aqui.
 */
class LocalStore(context: Context) {

    private val prefs = context.getSharedPreferences("galaxy_pay_simulacao", Context.MODE_PRIVATE)

    data class Settings(
        val balanceCents: Long = 125_000L,
        val isBalanceVisible: Boolean = true,
        val cardBlocked: Boolean = false,
        val cardStyle: String = "Órbita"
    )

    fun loadSettings(): Settings = Settings(
        balanceCents = prefs.getLong(KEY_BALANCE, 125_000L),
        isBalanceVisible = prefs.getBoolean(KEY_VISIBLE, true),
        cardBlocked = prefs.getBoolean(KEY_CARD_BLOCKED, false),
        cardStyle = prefs.getString(KEY_CARD_STYLE, "Órbita") ?: "Órbita"
    )

    fun saveSettings(settings: Settings) {
        prefs.edit()
            .putLong(KEY_BALANCE, settings.balanceCents)
            .putBoolean(KEY_VISIBLE, settings.isBalanceVisible)
            .putBoolean(KEY_CARD_BLOCKED, settings.cardBlocked)
            .putString(KEY_CARD_STYLE, settings.cardStyle)
            .apply()
    }

    companion object {
        private const val KEY_BALANCE = "balance_cents"
        private const val KEY_VISIBLE = "balance_visible"
        private const val KEY_CARD_BLOCKED = "card_blocked"
        private const val KEY_CARD_STYLE = "card_style"
    }
}
