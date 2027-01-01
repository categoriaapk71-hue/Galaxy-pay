package br.galaxypay.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import br.galaxypay.app.model.Transaction
import br.galaxypay.app.model.formatBRL
import br.galaxypay.app.model.formatDateTime
import br.galaxypay.app.ui.theme.CianoGalaxy
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoCardClaro
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.TextoPrincipal
import br.galaxypay.app.ui.theme.TextoSecundario
import br.galaxypay.app.ui.theme.VerdeOk
import br.galaxypay.app.model.HomeUiState
import kotlin.math.abs

@Composable
fun ExtratoScreen(
    state: HomeUiState,
    onOpenReceipt: (Transaction) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        Text(
            text = "Extrato",
            style = MaterialTheme.typography.headlineMedium,
            color = TextoPrincipal
        )
        Text(
            text = if (state.isBalanceVisible) "Saldo: ${formatBRL(state.balanceCents)} (fictício) · toca numa movimentação pra ver o comprovante" else "Saldo oculto · toca no olho na home pra mostrar",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Spacer(modifier = Modifier.height(16.dp))

        if (state.transactions.isEmpty()) {
            Text(
                text = "Nenhuma movimentação ainda.",
                style = MaterialTheme.typography.bodyLarge,
                color = TextoSecundario
            )
        }

        LazyColumn(verticalArrangement = Arrangement.spacedBy(12.dp)) {
            items(state.transactions, key = { it.id }) { tx ->
                Card(
                    colors = CardDefaults.cardColors(containerColor = EspacoCard),
                    modifier = Modifier
                        .fillMaxWidth()
                        .clickable { onOpenReceipt(tx) }
                ) {
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(16.dp),
                        horizontalArrangement = Arrangement.SpaceBetween
                    ) {
                        Column(modifier = Modifier.weight(1f)) {
                            Text(
                                text = tx.title,
                                style = MaterialTheme.typography.bodyLarge,
                                fontWeight = FontWeight.SemiBold,
                                color = TextoPrincipal
                            )
                            Text(
                                text = tx.destName,
                                style = MaterialTheme.typography.bodyMedium,
                                color = TextoSecundario
                            )
                            Text(
                                text = formatDateTime(tx.dateMillis),
                                style = MaterialTheme.typography.bodyMedium,
                                color = TextoSecundario
                            )
                        }
                        Text(
                            // Olho fechado oculta os valores das transações.
                            text = if (state.isBalanceVisible) formatBRL(tx.amountCents) else "••••",
                            style = MaterialTheme.typography.bodyLarge,
                            fontWeight = FontWeight.Bold,
                            color = if (tx.amountCents >= 0) VerdeOk else TextoPrincipal
                        )
                    }
                }
            }
        }
    }
}
