package br.galaxypay.app.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.KeyboardArrowRight
import androidx.compose.material.icons.outlined.AttachMoney
import androidx.compose.material.icons.outlined.CreditCard
import androidx.compose.material.icons.outlined.HelpOutline
import androidx.compose.material.icons.outlined.MarkEmailRead
import androidx.compose.material.icons.outlined.PersonOutline
import androidx.compose.material.icons.outlined.QrCode2
import androidx.compose.material.icons.outlined.RequestQuote
import androidx.compose.material.icons.outlined.Smartphone
import androidx.compose.material.icons.outlined.SwapHoriz
import androidx.compose.material.icons.outlined.Visibility
import androidx.compose.material.icons.outlined.VisibilityOff
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import br.galaxypay.app.model.ShortcutAction
import br.galaxypay.app.model.formatBRL
import br.galaxypay.app.ui.theme.CianoGalaxy
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoCardClaro
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.TextoPrincipal
import br.galaxypay.app.ui.theme.TextoSecundario
import br.galaxypay.app.model.HomeUiState

private data class HomeAction(
    val shortcut: ShortcutAction,
    val icon: ImageVector
)

private val quickActions = listOf(
    HomeAction(ShortcutAction("Área Pix", "pix_transfer"), Icons.Outlined.QrCode2),
    HomeAction(ShortcutAction("Pagar", "pix_transfer"), Icons.Outlined.QrCode2),
    HomeAction(ShortcutAction("Transferir", "pix_transfer"), Icons.Outlined.SwapHoriz),
    HomeAction(ShortcutAction("Depositar", "depositar"), Icons.Outlined.AttachMoney),
    HomeAction(ShortcutAction("Recarga", "ajuda"), Icons.Outlined.Smartphone),
    HomeAction(ShortcutAction("Cobrar", "depositar"), Icons.Outlined.RequestQuote)
)

/**
 * Home em blocos reutilizáveis (coluna rolável):
 * cabeçalho, conta, carrossel, meus cartões e cartão pré-pago.
 */
@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen(
    state: HomeUiState,
    onToggleVisibility: () -> Unit,
    onNavigate: (String) -> Unit,
    onOpenReceipt: (br.galaxypay.app.model.Transaction) -> Unit = {},
    onRefreshSdui: () -> Unit = {}
) {
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
    ) {
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
    ) {
        item {
            TopHeaderSection(
                userName = state.holderName,
                isBalanceVisible = state.isBalanceVisible,
                onToggleVisibility = onToggleVisibility,
                onHelp = { onNavigate("ajuda") },
                onInvite = { onNavigate("ajuda") }
            )
        }
        item {
            AccountSection(
                balanceCents = state.balanceCents,
                isVisible = state.isBalanceVisible,
                onClick = { onNavigate("extrato") }
            )
        }
        item {
            // Banner SDUI: conteúdo vem do servidor (simulação local
            // por enquanto), puxa pra baixo pra atualizar.
            Card(
                colors = CardDefaults.cardColors(containerColor = EspacoCard),
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 20.dp, vertical = 8.dp)
            ) {
                Column(modifier = Modifier.padding(16.dp)) {
                    Text(
                        text = state.sduiBannerTitle,
                        style = MaterialTheme.typography.titleMedium,
                        color = DouradoGalaxy
                    )
                    Text(
                        text = state.sduiBannerText,
                        style = MaterialTheme.typography.bodyMedium,
                        color = TextoSecundario
                    )
                    Text(
                        text = if (state.sduiRefreshing) "Atualizando…" else "Atualizar novidades",
                        style = MaterialTheme.typography.bodyMedium,
                        color = CianoGalaxy,
                        fontWeight = FontWeight.Bold,
                        modifier = Modifier.clickable { onRefreshSdui() }
                    )
                    state.sduiAlert?.let { alert ->
                        Spacer(modifier = Modifier.height(8.dp))
                        Text(
                            text = alert,
                            style = MaterialTheme.typography.bodyMedium,
                            color = DouradoGalaxy,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }
        }
        item { ActionCarouselSection(onNavigate = onNavigate) }
        item { MyCardsBanner(onClick = { onNavigate("cartao") }) }
        item {
            HorizontalDivider(
                thickness = 1.dp,
                color = EspacoCardClaro,
                modifier = Modifier.padding(horizontal = 20.dp, vertical = 8.dp)
            )
        }
        item {
            PrepaidCardSection(
                state = state,
                onClick = { onNavigate("cartao") }
            )
        }
        item {
            RecentTransactionsSection(
                state = state,
                onOpenReceipt = onOpenReceipt,
                onSeeAll = { onNavigate("extrato") }
            )
        }
        item {
            Text(
                text = "Versão de teste da Galaxy Pay: saldo fictício, nenhum dinheiro real se move.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextoSecundario,
                modifier = Modifier.padding(horizontal = 20.dp, vertical = 16.dp)
            )
        }
    }
    }
}

@Composable
private fun TopHeaderSection(
    userName: String,
    isBalanceVisible: Boolean,
    onToggleVisibility: () -> Unit,
    onHelp: () -> Unit,
    onInvite: () -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(
                Brush.verticalGradient(
                    colors = listOf(EspacoCardClaro, EspacoProfundo)
                )
            )
            .statusBarsPadding()
            .padding(horizontal = 20.dp, vertical = 20.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Box(
                modifier = Modifier
                    .size(48.dp)
                    .clip(CircleShape)
                    .background(DouradoGalaxy),
                contentAlignment = Alignment.Center
            ) {
                Icon(
                    imageVector = Icons.Outlined.PersonOutline,
                    contentDescription = "Perfil",
                    tint = EspacoProfundo,
                    modifier = Modifier.size(26.dp)
                )
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                IconButton(onClick = onToggleVisibility) {
                    Icon(
                        imageVector = if (isBalanceVisible) {
                            Icons.Outlined.Visibility
                        } else {
                            Icons.Outlined.VisibilityOff
                        },
                        contentDescription = "Mostrar ou ocultar saldo",
                        tint = TextoPrincipal
                    )
                }
                IconButton(onClick = onHelp) {
                    Icon(
                        imageVector = Icons.Outlined.HelpOutline,
                        contentDescription = "Ajuda",
                        tint = TextoPrincipal
                    )
                }
                IconButton(onClick = onInvite) {
                    Icon(
                        imageVector = Icons.Outlined.MarkEmailRead,
                        contentDescription = "Convidar amigos",
                        tint = TextoPrincipal
                    )
                }
            }
        }
        Spacer(modifier = Modifier.height(24.dp))
        Text(
            text = "Olá, $userName",
            style = MaterialTheme.typography.titleLarge,
            color = TextoPrincipal
        )
        Text(
            text = "Teu dinheiro, tua órbita.",
            style = MaterialTheme.typography.bodyMedium,
            color = CianoGalaxy
        )
    }
}

@Composable
private fun AccountSection(balanceCents: Long, isVisible: Boolean, onClick: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() }
            .padding(horizontal = 20.dp, vertical = 20.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Conta",
                style = MaterialTheme.typography.titleMedium,
                color = TextoPrincipal
            )
            Icon(
                imageVector = Icons.AutoMirrored.Filled.KeyboardArrowRight,
                contentDescription = "Ir para extrato",
                tint = TextoSecundario
            )
        }
        Spacer(modifier = Modifier.height(8.dp))
        if (isVisible) {
            Text(
                text = formatBRL(balanceCents),
                style = MaterialTheme.typography.headlineMedium,
                color = TextoPrincipal
            )
        } else {
            HiddenValueBar()
        }
    }
}

@Composable
fun HiddenValueBar() {
    Box(
        modifier = Modifier
            .width(160.dp)
            .height(28.dp)
            .clip(RoundedCornerShape(6.dp))
            .background(EspacoCardClaro)
    )
}

@Composable
private fun ActionCarouselSection(onNavigate: (String) -> Unit) {
    LazyRow(
        contentPadding = PaddingValues(horizontal = 20.dp),
        horizontalArrangement = Arrangement.spacedBy(12.dp),
        modifier = Modifier.padding(vertical = 8.dp)
    ) {
        items(quickActions) { action ->
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                modifier = Modifier.width(76.dp)
            ) {
                Box(
                    modifier = Modifier
                        .size(72.dp)
                        .clip(CircleShape)
                        .background(EspacoCard)
                        .clickable { onNavigate(action.shortcut.route) },
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = action.icon,
                        contentDescription = action.shortcut.title,
                        tint = CianoGalaxy,
                        modifier = Modifier.size(26.dp)
                    )
                }
                Spacer(modifier = Modifier.height(8.dp))
                Text(
                    text = action.shortcut.title,
                    style = MaterialTheme.typography.labelMedium,
                    color = TextoPrincipal,
                    maxLines = 1
                )
            }
        }
    }
}

@Composable
private fun MyCardsBanner(onClick: () -> Unit) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 20.dp, vertical = 16.dp)
            .clip(RoundedCornerShape(16.dp))
            .background(EspacoCard)
            .clickable { onClick() }
            .padding(16.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Icon(
            imageVector = Icons.Outlined.CreditCard,
            contentDescription = "Meus cartões",
            tint = DouradoGalaxy,
            modifier = Modifier.size(24.dp)
        )
        Spacer(modifier = Modifier.width(14.dp))
        Text(
            text = "Meus cartões",
            style = MaterialTheme.typography.bodyLarge,
            fontWeight = FontWeight.SemiBold,
            color = TextoPrincipal
        )
    }
}

@Composable
private fun PrepaidCardSection(state: HomeUiState, onClick: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .clickable { onClick() }
            .padding(horizontal = 20.dp, vertical = 8.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Cartão pré-pago ${state.cardStyle}",
                style = MaterialTheme.typography.titleMedium,
                color = TextoPrincipal
            )
            Icon(
                imageVector = Icons.AutoMirrored.Filled.KeyboardArrowRight,
                contentDescription = "Detalhes do cartão",
                tint = TextoSecundario
            )
        }
        Spacer(modifier = Modifier.height(12.dp))
        // Pré-pago Galaxy: sem fatura. O que vale é o saldo da conta.
        Text(
            text = if (state.cardBlocked) "Cartão bloqueado" else "Sem fatura — usa o saldo da conta",
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Spacer(modifier = Modifier.height(4.dp))
        if (state.isBalanceVisible) {
            Text(
                text = formatBRL(state.balanceCents),
                style = MaterialTheme.typography.titleLarge,
                color = TextoPrincipal
            )
            Spacer(modifier = Modifier.height(6.dp))
            Text(
                text = "Limite diário de compras de ${formatBRL(state.dailyLimitCents)}",
                style = MaterialTheme.typography.bodyMedium,
                color = TextoSecundario
            )
        } else {
            HiddenValueBar()
        }
    }
}


@Composable
private fun RecentTransactionsSection(
    state: HomeUiState,
    onOpenReceipt: (br.galaxypay.app.model.Transaction) -> Unit,
    onSeeAll: () -> Unit
) {
    Column(modifier = Modifier.padding(horizontal = 20.dp, vertical = 8.dp)) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(
                text = "Últimas movimentações",
                style = MaterialTheme.typography.titleMedium,
                color = TextoPrincipal
            )
            Text(
                text = "Ver extrato",
                style = MaterialTheme.typography.bodyMedium,
                color = CianoGalaxy,
                modifier = Modifier.clickable { onSeeAll() }
            )
        }
        Spacer(modifier = Modifier.height(8.dp))
        if (state.transactions.isEmpty()) {
            Text(
                text = "Nenhuma movimentação ainda.",
                style = MaterialTheme.typography.bodyMedium,
                color = TextoSecundario
            )
        }
        state.transactions.take(3).forEach { tx ->
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clip(RoundedCornerShape(16.dp))
                    .background(EspacoCard)
                    .clickable { onOpenReceipt(tx) }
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
                }
                // Olho fechado oculta também os valores das transações.
                Text(
                    text = if (state.isBalanceVisible) formatBRL(tx.amountCents) else "••••",
                    style = MaterialTheme.typography.bodyLarge,
                    fontWeight = FontWeight.Bold,
                    color = TextoPrincipal
                )
            }
            Spacer(modifier = Modifier.height(8.dp))
        }
    }
}
