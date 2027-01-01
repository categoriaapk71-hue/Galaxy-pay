package br.galaxypay.app.pix

enum class PixKeyType(val label: String) {
    CPF("CPF"),
    CNPJ("CNPJ"),
    EMAIL("E-mail"),
    TELEFONE("Telefone"),
    ALEATORIA("Chave aleatória"),
    DESCONHECIDO("Não reconhecida")
}

data class PixDetection(
    val type: PixKeyType,
    val valid: Boolean,
    val message: String,
    val recipientName: String? = null,
    val recipientDocMasked: String? = null,
    val recipientInstitution: String? = null
) {
    val foundInDirectory: Boolean get() = recipientName != null
}

/**
 * Autodetecção de chave Pix da simulação.
 * No produto real, quem recebe vem da consulta ao DICT pelo parceiro
 * autorizado. Aqui usamos só um diretório fictício de exemplos:
 * chave desconhecida NUNCA inventa destinatário.
 */
object PixDetector {

    private data class Example(val name: String, val docMasked: String)

    private val directory = mapOf(
        "11144477735" to Example("Maria Exemplo", "***.444.777-**"),
        "maria.exemplo@teste.com" to Example("Maria Exemplo", "***.444.777-**"),
        "21999990000" to Example("João Exemplo", "***.555.888-**"),
        "11222333000181" to Example("Loja Exemplo LTDA", "**.222.333/0001-**"),
        "123e4567-e89b-12d3-a456-426614174000" to Example("Ana Exemplo", "***.999.111-**")
    )

    private const val EXAMPLE_INSTITUTION = "Banco Exemplo S.A. (fictício)"

    fun detect(raw: String): PixDetection {
        val key = raw.trim()
        if (key.isEmpty()) {
            return PixDetection(PixKeyType.DESCONHECIDO, false, "Digite ou cole a chave Pix.")
        }

        // E-mail
        if (key.contains("@")) {
            val ok = Regex("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$").matches(key)
            if (!ok) return invalid(PixKeyType.EMAIL, "E-mail inválido. Confere o @ e o domínio.")
            return withDirectory(PixKeyType.EMAIL, key.lowercase())
        }

        // Chave aleatória (UUID)
        if (Regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$").matches(key)) {
            return withDirectory(PixKeyType.ALEATORIA, key.lowercase())
        }

        val digits = key.filter { it.isDigit() }
        val looksLikePhone = key.contains("(") || key.startsWith("+")

        return when {
            digits.length == 14 -> {
                if (!isValidCnpj(digits)) {
                    invalid(PixKeyType.CNPJ, "CNPJ inválido. Confere os 14 números.")
                } else {
                    withDirectory(PixKeyType.CNPJ, digits)
                }
            }
            digits.length == 13 && digits.startsWith("55") -> {
                withDirectory(PixKeyType.TELEFONE, digits.drop(2))
            }
            digits.length == 11 && !looksLikePhone && isValidCpf(digits) -> {
                withDirectory(PixKeyType.CPF, digits)
            }
            digits.length == 11 && digits[2] == '9' -> {
                withDirectory(PixKeyType.TELEFONE, digits)
            }
            digits.length == 11 -> {
                invalid(PixKeyType.CPF, "CPF inválido. Confere os 11 números.")
            }
            digits.length == 10 -> withDirectory(PixKeyType.TELEFONE, digits)
            else -> PixDetection(
                PixKeyType.DESCONHECIDO,
                false,
                "Chave não reconhecida. Confere se é CPF, CNPJ, e-mail, telefone ou aleatória."
            )
        }
    }

    private fun invalid(type: PixKeyType, message: String) =
        PixDetection(type, false, message)

    private fun withDirectory(type: PixKeyType, normalized: String): PixDetection {
        val example = directory[normalized]
        return if (example != null) {
            PixDetection(
                type = type,
                valid = true,
                message = "Chave detectada.",
                recipientName = example.name,
                recipientDocMasked = example.docMasked,
                recipientInstitution = EXAMPLE_INSTITUTION
            )
        } else {
            PixDetection(
                type = type,
                valid = true,
                message = "Chave válida, mas não está nos exemplos da simulação. " +
                    "Confere cada caractere: chave errada manda pra pessoa errada. " +
                    "Preenche nome e instituição pra testar."
            )
        }
    }

    fun isValidCpf(digits: String): Boolean {
        if (digits.length != 11 || digits.all { it == digits[0] }) return false
        fun checkDigit(upTo: Int): Int {
            var sum = 0
            for (i in 0 until upTo) {
                sum += (digits[i] - '0') * (upTo + 1 - i)
            }
            val rest = sum % 11
            return if (rest < 2) 0 else 11 - rest
        }
        return checkDigit(9) == digits[9] - '0' && checkDigit(10) == digits[10] - '0'
    }

    fun isValidCnpj(digits: String): Boolean {
        if (digits.length != 14 || digits.all { it == digits[0] }) return false
        fun checkDigit(weights: IntArray): Int {
            var sum = 0
            for (i in weights.indices) sum += (digits[i] - '0') * weights[i]
            val rest = sum % 11
            return if (rest < 2) 0 else 11 - rest
        }
        val first = checkDigit(intArrayOf(5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2))
        val second = checkDigit(intArrayOf(6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2))
        return first == digits[12] - '0' && second == digits[13] - '0'
    }

    /** Mascara a chave pro comprovante: nunca mostrar completa. */
    fun maskKey(raw: String): String {
        val key = raw.trim()
        return when {
            key.contains("@") -> {
                val parts = key.split("@", limit = 2)
                val user = parts[0]
                val shown = if (user.length <= 2) user else user.take(2) + "***"
                "$shown@${parts.getOrElse(1) { "" }}"
            }
            key.contains("-") && key.length > 20 -> key.take(8) + "-****-****-****-************"
            else -> {
                val digits = key.filter { it.isDigit() }
                if (digits.length >= 7) "***." + digits.takeLast(4) else "***"
            }
        }
    }
}
