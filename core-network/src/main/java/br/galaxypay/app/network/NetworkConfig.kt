package br.galaxypay.app.network

/**
 * Configuração de rede preparada pro servidor do parceiro autorizado.
 *
 * Certificate pinning: [certificatePins] começa VAZIO de propósito.
 * Nenhum hash inventado: quando o servidor real existir, os pins
 * (formato "sha256/AAAA...=") entram aqui ou via configuração remota
 * assinada, sempre com um pin de backup. Com a lista vazia, o pinning
 * fica desligado e vale a validação normal de certificado do Android
 * (só âncoras do sistema, ver network_security_config).
 */
data class NetworkConfig(
    val baseUrl: String = "https://api.galaxypay.exemplo/",
    val pinHost: String = "api.galaxypay.exemplo",
    val certificatePins: List<String> = emptyList(),
    val debugLogging: Boolean = false,
    /** Simulação: SDUI local, sem chamar servidor que ainda não existe. */
    val remoteEnabled: Boolean = false
) {
    val pinningEnabled: Boolean get() = certificatePins.isNotEmpty()
}
