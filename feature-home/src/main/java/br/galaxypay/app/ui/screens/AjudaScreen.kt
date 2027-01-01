package br.galaxypay.app.ui.screens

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
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import br.galaxypay.app.ui.theme.CianoGalaxy
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.TextoPrincipal
import br.galaxypay.app.ui.theme.TextoSecundario

@Composable
fun AjudaScreen(
    onTestBiometric: ((String) -> Unit) -> Unit
) {
    var biometricMessage by remember { mutableStateOf<String?>(null) }

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        Text(
            text = "Ajuda e segurança",
            style = MaterialTheme.typography.headlineMedium,
            color = TextoPrincipal
        )
        Text(
            text = "Teu dinheiro, tua órbita — com calma e sem golpe.",
            style = MaterialTheme.typography.bodyMedium,
            color = CianoGalaxy
        )
        Spacer(modifier = Modifier.height(20.dp))

        HelpCard(
            title = "Isso aqui já é banco de verdade?",
            body = "Ainda não. Esta é a versão de teste da Galaxy Pay: saldo fictício, " +
                "nenhum dinheiro real se move e não usa CPF nem senha de verdade. " +
                "Conta real só com parceiro autorizado pelo Banco Central."
        )
        HelpCard(
            title = "Como funciona a autodetecção do Pix?",
            body = "Tu cola a chave e o app reconhece o tipo (CPF, CNPJ, e-mail, " +
                "telefone ou aleatória) e mostra quem vai receber antes de confirmar. " +
                "No produto real essa consulta é no DICT, pelo parceiro autorizado."
        )
        HelpCard(
            title = "Proteção de tela",
            body = "Este app usa FLAG_SECURE: bloqueia print e esconde o conteúdo " +
                "na tela de aplicativos recentes, igual banco de verdade."
        )
        HelpCard(
            title = "Nunca passa tua senha",
            body = "A Galaxy Pay nunca pede senha, código ou CPF completo por mensagem. " +
                "Quem pedir isso é golpe. Desliga e fala com a gente pelo app."
        )

        Spacer(modifier = Modifier.height(8.dp))
        Button(
            onClick = {
                onTestBiometric { message -> biometricMessage = message }
            },
            colors = ButtonDefaults.buttonColors(
                containerColor = DouradoGalaxy,
                contentColor = EspacoProfundo
            ),
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp)
        ) {
            Text(text = "Testar biometria (digital/rosto)", fontWeight = FontWeight.Bold)
        }
        biometricMessage?.let {
            Spacer(modifier = Modifier.height(12.dp))
            Text(
                text = it,
                style = MaterialTheme.typography.bodyMedium,
                color = TextoSecundario
            )
        }
    }
}

@Composable
private fun HelpCard(title: String, body: String) {
    Card(
        colors = CardDefaults.cardColors(containerColor = EspacoCard),
        modifier = Modifier
            .fillMaxWidth()
            .padding(bottom = 12.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(
                text = title,
                style = MaterialTheme.typography.titleMedium,
                color = TextoPrincipal
            )
            Spacer(modifier = Modifier.height(6.dp))
            Text(
                text = body,
                style = MaterialTheme.typography.bodyMedium,
                color = TextoSecundario
            )
        }
    }
}
