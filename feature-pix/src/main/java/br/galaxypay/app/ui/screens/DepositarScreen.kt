package br.galaxypay.app.ui.screens

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import br.galaxypay.app.model.Transaction
import br.galaxypay.app.model.formatBRL
import br.galaxypay.app.model.parseBRLToCents
import br.galaxypay.app.ui.components.GalaxyTextField
import br.galaxypay.app.ui.theme.CianoGalaxy
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.TextoPrincipal
import br.galaxypay.app.ui.theme.TextoSecundario
import br.galaxypay.app.model.HomeUiState

/**
 * Depositar / Receber Pix (simulação): mostra a chave de teste pra
 * copiar e permite simular o dinheiro entrando — saldo sobe e a
 * movimentação grava no Room.
 */
@Composable
fun DepositarScreen(
    state: HomeUiState,
    onDeposit: (amountCents: Long, viaPix: Boolean) -> Transaction?,
    onReceipt: (Transaction) -> Unit
) {
    val context = LocalContext.current
    var amount by remember { mutableStateOf("") }
    var message by remember { mutableStateOf<String?>(null) }
    val testKey = "kleyson@galaxypay.teste"
    val amountCents = parseBRLToCents(amount)

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        Text(
            text = "Depositar / Receber Pix",
            style = MaterialTheme.typography.headlineMedium,
            color = TextoPrincipal
        )
        Text(
            text = "Saldo atual: ${formatBRL(state.balanceCents)} (fictício)",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Spacer(modifier = Modifier.height(20.dp))

        Card(
            colors = CardDefaults.cardColors(containerColor = EspacoCard),
            modifier = Modifier.fillMaxWidth()
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Text(
                    text = "Tua chave Pix de teste",
                    style = MaterialTheme.typography.labelMedium,
                    color = TextoSecundario
                )
                Text(
                    text = testKey,
                    style = MaterialTheme.typography.titleMedium,
                    color = CianoGalaxy
                )
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = "No produto real, quem te pagar nessa chave cai direto " +
                        "na tua conta Galaxy pelo parceiro autorizado.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
            }
        }

        Spacer(modifier = Modifier.height(12.dp))
        OutlinedButton(
            onClick = {
                val clipboard =
                    context.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
                clipboard.setPrimaryClip(ClipData.newPlainText("Chave Pix Galaxy Pay", testKey))
                message = "Chave copiada."
            },
            modifier = Modifier
                .fillMaxWidth()
                .height(50.dp)
        ) {
            Text(text = "Copiar chave", color = CianoGalaxy)
        }

        Spacer(modifier = Modifier.height(24.dp))
        GalaxyTextField(
            value = amount,
            onValueChange = { amount = it; message = null },
            label = "Valor pra simular que entrou (ex.: 50,00)",
            keyboardType = KeyboardType.Decimal
        )

        Spacer(modifier = Modifier.height(16.dp))
        Button(
            onClick = {
                val cents = amountCents
                if (cents == null) {
                    message = "Digita um valor válido."
                } else {
                    val tx = onDeposit(cents, true)
                    if (tx != null) onReceipt(tx)
                }
            },
            enabled = amountCents != null,
            colors = ButtonDefaults.buttonColors(
                containerColor = DouradoGalaxy,
                contentColor = EspacoProfundo
            ),
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp)
        ) {
            Text(text = "Simular Pix recebido", fontWeight = FontWeight.Bold)
        }

        Spacer(modifier = Modifier.height(12.dp))
        OutlinedButton(
            onClick = {
                val cents = amountCents
                if (cents == null) {
                    message = "Digita um valor válido."
                } else {
                    val tx = onDeposit(cents, false)
                    if (tx != null) onReceipt(tx)
                }
            },
            enabled = amountCents != null,
            modifier = Modifier
                .fillMaxWidth()
                .height(50.dp)
        ) {
            Text(text = "Simular depósito", color = CianoGalaxy)
        }

        message?.let {
            Spacer(modifier = Modifier.height(12.dp))
            Text(
                text = it,
                style = MaterialTheme.typography.bodyMedium,
                color = TextoSecundario
            )
        }
        Spacer(modifier = Modifier.height(16.dp))
        Text(
            text = "Simulação: nenhum dinheiro real entra. O saldo fictício " +
                "e o histórico ficam salvos neste aparelho (Room).",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
    }
}
