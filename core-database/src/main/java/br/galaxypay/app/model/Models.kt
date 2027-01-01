package br.galaxypay.app.model

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Dinheiro sempre em centavos (Long), nunca em Double. */
data class UserAccount(
    val holderName: String = "Kleyson",
    val balanceCents: Long = 125_000L
)

data class Transaction(
    val id: String,
    val title: String,
    val amountCents: Long, // negativo = saiu, positivo = entrou
    val dateMillis: Long,
    val type: String,
    val destName: String,
    val destDocMasked: String,
    val destInstitution: String,
    val keyMasked: String,
    val originName: String = "Kleyson Silva Magalhães",
    val originDocMasked: String = "***.***.***-**",
    val originInstitution: String = "Galaxy Pay (parceiro autorizado em preparação)",
    val status: String = "Concluído (simulação)"
)

data class ShortcutAction(
    val title: String,
    val route: String
)

fun formatBRL(cents: Long): String {
    val negative = cents < 0
    val abs = kotlin.math.abs(cents)
    val reais = abs / 100
    val centavos = (abs % 100).toString().padStart(2, '0')
    val reaisFormatado = reais.toString()
        .reversed()
        .chunked(3)
        .joinToString(".")
        .reversed()
    val prefix = if (negative) "- R$ " else "R$ "
    return "$prefix$reaisFormatado,$centavos"
}

fun formatDateTime(millis: Long): String =
    SimpleDateFormat("dd/MM/yyyy 'às' HH:mm", Locale("pt", "BR")).format(Date(millis))

/** "20", "20,50", "1.234,56" -> centavos. Null se inválido. */
fun parseBRLToCents(raw: String): Long? {
    val clean = raw.trim()
        .replace("R$", "")
        .trim()
        .replace(".", "")
        .replace(",", ".")
    if (clean.isEmpty()) return null
    val value = clean.toDoubleOrNull() ?: return null
    if (value <= 0.0) return null
    return kotlin.math.round(value * 100).toLong()
}

/** Mascara a chave Pix pro comprovante: nunca mostrar completa. */
fun maskPixKey(raw: String): String {
    val key = raw.trim()
    return when {
        key.contains("@") -> {
            val parts = key.split("@", limit = 2)
            val user = parts[0]
            val shown = if (user.length <= 2) user else user.take(2) + "***"
            "$shown@${parts.getOrElse(1) { "" }}"
        }
        key.contains("-") && key.length > 20 ->
            key.take(8) + "-****-****-****-************"
        else -> {
            val digits = key.filter { it.isDigit() }
            if (digits.length >= 7) "***." + digits.takeLast(4) else "***"
        }
    }
}
