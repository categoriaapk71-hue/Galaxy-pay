package br.galaxypay.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import br.galaxypay.app.model.Transaction
import br.galaxypay.app.model.formatBRL
import br.galaxypay.app.model.parseBRLToCents
import br.galaxypay.app.pix.PixDetector
import br.galaxypay.app.ui.components.GalaxyTextField
import br.galaxypay.app.ui.theme.CianoGalaxy
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.TextoPrincipal
import br.galaxypay.app.ui.theme.TextoSecundario
import br.galaxypay.app.ui.theme.VerdeOk
import br.galaxypay.app.ui.theme.VermelhoAlerta
import br.galaxypay.app.model.HomeUiState

/**
 * Área Pix simulada com autodetecção:
 * colou a chave, já mostra quem recebe antes de confirmar.
 */
@Composable
fun PixTransferScreen(
    state: HomeUiState,
    onSendPix: (
        amountCents: Long,
        rawKey: String,
        destName: String,
        destDocMasked: String,
        destInstitution: String
    ) -> Transaction?,
    onReceipt: (Transaction) -> Unit
) {
    var key by remember { mutableStateOf("") }
    var amount by remember { mutableStateOf("") }
    var manualName by remember { mutableStateOf("") }
    var manualInstitution by remember { mutableStateOf("") }
    var error by remember { mutableStateOf<String?>(null) }

    val detection = remember(key) { PixDetector.detect(key) }
    val amountCents = parseBRLToCents(amount)

    val destName = detection.recipientName ?: manualName.trim()
    val destInstitution = detection.recipientInstitution
        ?: manualInstitution.trim().ifEmpty { "Instituição informada na simulação" }
    val destDoc = detection.recipientDocMasked ?: "***.***.***-**"

    val canSend = detection.valid &&
        destName.isNotEmpty() &&
        amountCents != null &&
        amountCents <= state.balanceCents

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        Text(
            text = "Área Pix",
            style = MaterialTheme.typography.headlineMedium,
            color = TextoPrincipal
        )
        Text(
            text = "Saldo disponível: ${formatBRL(state.balanceCents)} (fictício)",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Spacer(modifier = Modifier.height(20.dp))

        GalaxyTextField(
            value = key,
            onValueChange = { key = it; error = null },
            label = "Chave Pix (CPF, CNPJ, e-mail, telefone ou aleatória)"
        )

        if (key.isNotBlank()) {
            Spacer(modifier = Modifier.height(12.dp))
            Card(
                colors = CardDefaults.cardColors(containerColor = EspacoCard),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = "Tipo detectado: ${detection.type.label}",
                        style = MaterialTheme.typography.bodyMedium,
                        color = CianoGalaxy,
                        fontWeight = FontWeight.SemiBold
                    )
                    Spacer(modifier = Modifier.height(6.dp))
                    if (detection.foundInDirectory) {
                        Text(
                            text = "Quem vai receber",
                            style = MaterialTheme.typography.labelMedium,
                            color = TextoSecundario
                        )
                        Text(
                            text = detection.recipientName.orEmpty(),
                            style = MaterialTheme.typography.titleMedium,
                            color = TextoPrincipal
                        )
                        Text(
                            text = "CPF/CNPJ ${detection.recipientDocMasked}",
                            style = MaterialTheme.typography.bodyMedium,
                            color = TextoSecundario
                        )
                        Text(
                            text = detection.recipientInstitution.orEmpty(),
                            style = MaterialTheme.typography.bodyMedium,
                            color = TextoSecundario
                        )
                    } else {
                        Text(
                            text = detection.message,
                            style = MaterialTheme.typography.bodyMedium,
                            color = if (detection.valid) TextoSecundario else VermelhoAlerta
                        )
                    }
                }
            }
        }

        if (detection.valid && !detection.foundInDirectory) {
            Spacer(modifier = Modifier.height(12.dp))
            GalaxyTextField(
                value = manualName,
                onValueChange = { manualName = it },
                label = "Nome de quem recebe (pra testar)"
            )
            Spacer(modifier = Modifier.height(12.dp))
            GalaxyTextField(
                value = manualInstitution,
                onValueChange = { manualInstitution = it },
                label = "Instituição de quem recebe (pra testar)"
            )
        }

        Spacer(modifier = Modifier.height(16.dp))
        GalaxyTextField(
            value = amount,
            onValueChange = { amount = it; error = null },
            label = "Valor (ex.: 20,00)",
            keyboardType = KeyboardType.Decimal
        )

        if (amountCents != null && amountCents > state.balanceCents) {
            Spacer(modifier = Modifier.height(8.dp))
            Text(
                text = "Valor maior que o saldo fictício disponível.",
                color = VermelhoAlerta,
                style = MaterialTheme.typography.bodyMedium
            )
        }
        error?.let {
            Spacer(modifier = Modifier.height(8.dp))
            Text(text = it, color = VermelhoAlerta, style = MaterialTheme.typography.bodyMedium)
        }

        Spacer(modifier = Modifier.height(20.dp))
        Button(
            onClick = {
                val cents = amountCents
                if (cents == null) {
                    error = "Digita um valor válido."
                } else {
                    val tx = onSendPix(cents, key, destName, destDoc, destInstitution)
                    if (tx == null) {
                        error = "Não deu pra enviar: confere saldo e valor."
                    } else {
                        onReceipt(tx)
                    }
                }
            },
            enabled = canSend,
            colors = ButtonDefaults.buttonColors(
                containerColor = DouradoGalaxy,
                contentColor = EspacoProfundo
            ),
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp)
        ) {
            Text(text = "Enviar Pix simulado", fontWeight = FontWeight.Bold)
        }

        Spacer(modifier = Modifier.height(16.dp))
        Text(
            text = "Testa com maria.exemplo@teste.com ou (21) 99999-0000. " +
                "No produto real, quem recebe vem da consulta ao DICT pelo parceiro autorizado.",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Text(
            text = "Nenhum dinheiro real se move nesta versão.",
            style = MaterialTheme.typography.bodyMedium,
            color = VerdeOk
        )
    }
}
