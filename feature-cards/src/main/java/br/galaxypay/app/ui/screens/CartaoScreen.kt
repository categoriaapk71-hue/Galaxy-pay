package br.galaxypay.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.FilterChip
import androidx.compose.material3.FilterChipDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.Slider
import androidx.compose.material3.SliderDefaults
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import br.galaxypay.app.model.Transaction
import br.galaxypay.app.model.formatBRL
import br.galaxypay.app.model.parseBRLToCents
import androidx.compose.ui.text.input.KeyboardType
import br.galaxypay.app.ui.components.GalaxyTextField
import br.galaxypay.app.ui.theme.CianoGalaxy
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoCardClaro
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.TextoPrincipal
import br.galaxypay.app.ui.theme.TextoSecundario
import br.galaxypay.app.model.HomeUiState

private val cardStyles = listOf("Nebulosa", "Eclipse", "Órbita")

@Composable
fun CartaoScreen(
    state: HomeUiState,
    onStyleChange: (String) -> Unit,
    onBlockedChange: (Boolean) -> Unit,
    onDailyLimitChange: (Long) -> Unit = {},
    onVirtualCardChange: (Boolean) -> Unit = {},
    onCardPurchase: (amountCents: Long, merchant: String) -> Transaction? = { _, _ -> null },
    onReceipt: (Transaction) -> Unit = {}
) {
    var merchant by remember { mutableStateOf("") }
    var purchaseAmount by remember { mutableStateOf("") }
    var purchaseMessage by remember { mutableStateOf<String?>(null) }
    val purchaseCents = parseBRLToCents(purchaseAmount)
    val limitLeftCents = (state.dailyLimitCents - state.cardSpentTodayCents)
        .coerceAtLeast(0L)
    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        Text(
            text = "Meus cartões",
            style = MaterialTheme.typography.headlineMedium,
            color = TextoPrincipal
        )
        Text(
            text = "Pré-pago, sem fatura e sem anuidade na proposta Galaxy Pay.",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Spacer(modifier = Modifier.height(20.dp))

        // Cartão visual Galaxy (TON 618 no estilo Órbita).
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(200.dp)
                .clip(RoundedCornerShape(24.dp))
                .background(
                    Brush.linearGradient(
                        colors = listOf(EspacoCardClaro, EspacoProfundo, EspacoCard)
                    )
                )
                .padding(20.dp)
        ) {
            Column {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Text(
                        text = "Galaxy Pay",
                        style = MaterialTheme.typography.titleMedium,
                        color = DouradoGalaxy,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = state.cardStyle,
                        style = MaterialTheme.typography.bodyMedium,
                        color = CianoGalaxy
                    )
                }
                Spacer(modifier = Modifier.height(48.dp))
                Text(
                    text = "•••• •••• •••• 6180",
                    style = MaterialTheme.typography.titleLarge,
                    color = TextoPrincipal
                )
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = if (state.cardStyle == "Órbita") {
                        "TON 618 · ${state.holderName.uppercase()}"
                    } else {
                        state.holderName.uppercase()
                    },
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
                if (state.cardBlocked) {
                    Text(
                        text = "BLOQUEADO",
                        style = MaterialTheme.typography.bodyMedium,
                        color = DouradoGalaxy,
                        fontWeight = FontWeight.Bold
                    )
                }
            }
        }

        Spacer(modifier = Modifier.height(20.dp))
        Text(
            text = "Estilo do cartão",
            style = MaterialTheme.typography.titleMedium,
            color = TextoPrincipal
        )
        Spacer(modifier = Modifier.height(8.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            cardStyles.forEach { style ->
                FilterChip(
                    selected = state.cardStyle == style,
                    onClick = { onStyleChange(style) },
                    label = { Text(style) },
                    colors = FilterChipDefaults.filterChipColors(
                        selectedContainerColor = DouradoGalaxy,
                        selectedLabelColor = EspacoProfundo,
                        labelColor = TextoPrincipal
                    )
                )
            }
        }

        Spacer(modifier = Modifier.height(20.dp))
        Card(
            colors = CardDefaults.cardColors(containerColor = EspacoCard),
            modifier = Modifier.fillMaxWidth()
        ) {
            Column(modifier = Modifier.padding(16.dp)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Bloqueio instantâneo",
                            style = MaterialTheme.typography.bodyLarge,
                            fontWeight = FontWeight.SemiBold,
                            color = TextoPrincipal
                        )
                        Text(
                            text = "Perdeu o cartão? Bloqueia na hora.",
                            style = MaterialTheme.typography.bodyMedium,
                            color = TextoSecundario
                        )
                    }
                    Switch(
                        checked = state.cardBlocked,
                        onCheckedChange = onBlockedChange,
                        colors = SwitchDefaults.colors(
                            checkedThumbColor = EspacoProfundo,
                            checkedTrackColor = DouradoGalaxy
                        )
                    )
                }
                Spacer(modifier = Modifier.height(12.dp))
                Text(
                    text = "Saldo que o cartão usa: " +
                        if (state.isBalanceVisible) formatBRL(state.balanceCents) else "oculto",
                    style = MaterialTheme.typography.bodyLarge,
                    color = TextoPrincipal
                )
                Text(
                    text = "Limite diário de compras: ${formatBRL(state.dailyLimitCents)}",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
                Spacer(modifier = Modifier.height(16.dp))
                Text(
                    text = "Limite diário: ${formatBRL(state.dailyLimitCents)}",
                    style = MaterialTheme.typography.bodyLarge,
                    fontWeight = FontWeight.SemiBold,
                    color = TextoPrincipal
                )
                Slider(
                    value = state.dailyLimitCents.toFloat(),
                    onValueChange = { onDailyLimitChange(it.toLong()) },
                    valueRange = 10_000f..1_000_000f,
                    steps = 98,
                    colors = SliderDefaults.colors(
                        thumbColor = DouradoGalaxy,
                        activeTrackColor = CianoGalaxy
                    )
                )
                Text(
                    text = "Arrasta pra ajustar de R$ 100 até R$ 10.000. Fica salvo no aparelho (Room).",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
                Spacer(modifier = Modifier.height(16.dp))
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = "Cartão virtual",
                            style = MaterialTheme.typography.bodyLarge,
                            fontWeight = FontWeight.SemiBold,
                            color = TextoPrincipal
                        )
                        Text(
                            text = if (state.virtualCardActive) {
                                "Ativo · •••• •••• •••• 2027 · compras online"
                            } else {
                                "Desligado · liga pra comprar online com segurança"
                            },
                            style = MaterialTheme.typography.bodyMedium,
                            color = TextoSecundario
                        )
                    }
                    Switch(
                        checked = state.virtualCardActive,
                        onCheckedChange = onVirtualCardChange,
                        colors = SwitchDefaults.colors(
                            checkedThumbColor = EspacoProfundo,
                            checkedTrackColor = CianoGalaxy
                        )
                    )
                }
                Spacer(modifier = Modifier.height(20.dp))
                Text(
                    text = "Comprar com o cartão pré-pago (simulação)",
                    style = MaterialTheme.typography.titleMedium,
                    color = TextoPrincipal
                )
                Text(
                    text = "Debita do saldo na hora, sem fatura. " +
                        "Usado hoje: ${formatBRL(state.cardSpentTodayCents)} · " +
                        "resta do limite: ${formatBRL(limitLeftCents)}",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
                Spacer(modifier = Modifier.height(12.dp))
                GalaxyTextField(
                    value = merchant,
                    onValueChange = { merchant = it; purchaseMessage = null },
                    label = "Onde comprou? (ex.: Mercado Exemplo)"
                )
                Spacer(modifier = Modifier.height(12.dp))
                GalaxyTextField(
                    value = purchaseAmount,
                    onValueChange = { purchaseAmount = it; purchaseMessage = null },
                    label = "Valor da compra (ex.: 35,90)",
                    keyboardType = KeyboardType.Decimal
                )
                Spacer(modifier = Modifier.height(12.dp))
                Button(
                    onClick = {
                        val cents = purchaseCents
                        when {
                            state.cardBlocked ->
                                purchaseMessage = "Cartão bloqueado. Desbloqueia pra comprar."
                            cents == null ->
                                purchaseMessage = "Digita um valor válido."
                            merchant.isBlank() ->
                                purchaseMessage = "Diz onde foi a compra."
                            cents > state.balanceCents ->
                                purchaseMessage = "Saldo insuficiente: pré-pago só gasta o que tem."
                            cents > limitLeftCents ->
                                purchaseMessage = "Passou do limite diário restante."
                            else -> {
                                val tx = onCardPurchase(cents, merchant)
                                if (tx != null) {
                                    onReceipt(tx)
                                } else {
                                    purchaseMessage = "Compra recusada na simulação."
                                }
                            }
                        }
                    },
                    enabled = purchaseCents != null && merchant.isNotBlank(),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = DouradoGalaxy,
                        contentColor = EspacoProfundo
                    ),
                    modifier = Modifier.fillMaxWidth().height(54.dp)
                ) {
                    Text(text = "Simular compra", fontWeight = FontWeight.Bold)
                }
                purchaseMessage?.let {
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(
                        text = it,
                        style = MaterialTheme.typography.bodyMedium,
                        color = DouradoGalaxy
                    )
                }
                Spacer(modifier = Modifier.height(12.dp))
                Text(
                    text = "Cartão virtual e físico reais entram com o parceiro autorizado. " +
                        "Aqui é só a simulação do design.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario,
                    modifier = Modifier
                        .padding(top = 8.dp)
                        .clickable { }
                )
            }
        }
    }
}
