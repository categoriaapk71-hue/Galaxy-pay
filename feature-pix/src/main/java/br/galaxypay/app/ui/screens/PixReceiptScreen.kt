package br.galaxypay.app.ui.screens

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Typeface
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
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.content.FileProvider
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
import java.io.File
import java.io.FileOutputStream
import kotlin.math.abs

/** Texto completo do comprovante (compartilhar como texto e base do PNG). */
fun receiptText(tx: Transaction): String = buildString {
    appendLine("Comprovante Galaxy Pay (simulação)")
    appendLine(formatDateTime(tx.dateMillis))
    appendLine("Valor: ${formatBRL(abs(tx.amountCents))}")
    appendLine("Tipo: ${tx.type}")
    appendLine("Status: ${tx.status}")
    appendLine()
    appendLine("Destino")
    appendLine("Nome: ${tx.destName}")
    appendLine("CPF/CNPJ: ${tx.destDocMasked}")
    appendLine("Instituição: ${tx.destInstitution}")
    appendLine("Chave Pix: ${tx.keyMasked}")
    appendLine()
    appendLine("Origem")
    appendLine("Nome: ${tx.originName}")
    appendLine("CPF/CNPJ: ${tx.originDocMasked}")
    appendLine("Instituição: ${tx.originInstitution}")
    appendLine()
    appendLine("Galaxy Pay · ID da transação: ${tx.id}")
    appendLine("Precisa de ajuda? Fala com a gente pelo app.")
    appendLine("Simulação: nenhum dinheiro real se moveu.")
}

/** Desenha o comprovante num PNG (identidade Galaxy) e devolve o arquivo. */
private fun receiptPngFile(context: Context, tx: Transaction): File {
    val lines = receiptText(tx).lines()
    val width = 1080
    val lineHeight = 52
    val height = 160 + lines.size * lineHeight
    val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.drawColor(0xFF04081A.toInt())
    val titlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = 0xFFF5C451.toInt()
        textSize = 56f
        typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
    }
    val bodyPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = 0xFFF4F7FF.toInt()
        textSize = 38f
        typeface = Typeface.SANS_SERIF
    }
    canvas.drawText("Galaxy Pay", 64f, 96f, titlePaint)
    var y = 180f
    for (line in lines) {
        // Quebra linhas longas pra caber na imagem.
        var rest = line
        while (rest.length > 46) {
            val cut = rest.lastIndexOf(' ', 46).takeIf { it > 20 } ?: 46
            canvas.drawText(rest.substring(0, cut), 64f, y, bodyPaint)
            y += lineHeight
            rest = rest.substring(cut).trimStart()
        }
        canvas.drawText(rest, 64f, y, bodyPaint)
        y += lineHeight
    }
    val dir = File(context.cacheDir, "comprovantes").apply { mkdirs() }
    val file = File(dir, "comprovante-${tx.id}.png")
    FileOutputStream(file).use { out ->
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
    }
    bitmap.recycle()
    return file
}

/**
 * Comprovante completo: valor, tipo, status, destino e origem com
 * CPF/CNPJ sempre mascarado, instituição, chave mascarada e ID.
 * Compartilha como texto ou como imagem PNG.
 */
@Composable
fun PixReceiptScreen(
    tx: Transaction,
    onBack: () -> Unit
) {
    val context = LocalContext.current

    Column(
        modifier = Modifier
            .fillMaxSize()
            .background(EspacoProfundo)
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp, vertical = 24.dp)
    ) {
        TextButton(onClick = onBack) {
            Text(text = "← Voltar", color = CianoGalaxy)
        }
        Text(
            text = "Comprovante de transferência",
            style = MaterialTheme.typography.titleLarge,
            color = TextoPrincipal
        )
        Text(
            text = formatDateTime(tx.dateMillis),
            style = MaterialTheme.typography.bodyMedium,
            color = TextoSecundario
        )
        Spacer(modifier = Modifier.height(16.dp))

        Card(
            colors = CardDefaults.cardColors(containerColor = EspacoCard),
            modifier = Modifier.fillMaxWidth()
        ) {
            Column(modifier = Modifier.padding(20.dp)) {
                ReceiptRow("Valor", formatBRL(abs(tx.amountCents)), bold = true)
                ReceiptRow("Tipo", tx.type)
                ReceiptRow("Status", tx.status)

                Spacer(modifier = Modifier.height(16.dp))
                HorizontalDivider(color = EspacoCardClaro)
                Spacer(modifier = Modifier.height(16.dp))

                Text(
                    text = "Destino",
                    style = MaterialTheme.typography.titleMedium,
                    color = DouradoGalaxy
                )
                ReceiptRow("Nome", tx.destName)
                ReceiptRow("CPF/CNPJ", tx.destDocMasked)
                ReceiptRow("Instituição", tx.destInstitution)
                ReceiptRow("Chave Pix", tx.keyMasked)

                Spacer(modifier = Modifier.height(16.dp))
                HorizontalDivider(color = EspacoCardClaro)
                Spacer(modifier = Modifier.height(16.dp))

                Text(
                    text = "Origem",
                    style = MaterialTheme.typography.titleMedium,
                    color = DouradoGalaxy
                )
                ReceiptRow("Nome", tx.originName)
                ReceiptRow("CPF/CNPJ", tx.originDocMasked)
                ReceiptRow("Instituição", tx.originInstitution)

                Spacer(modifier = Modifier.height(16.dp))
                HorizontalDivider(color = EspacoCardClaro)
                Spacer(modifier = Modifier.height(12.dp))
                Text(
                    text = "Galaxy Pay · ID da transação: ${tx.id}",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
                Text(
                    text = "Precisa de ajuda? Fala com a gente pelo app. " +
                        "Simulação: nenhum dinheiro real se moveu.",
                    style = MaterialTheme.typography.bodyMedium,
                    color = TextoSecundario
                )
            }
        }

        Spacer(modifier = Modifier.height(20.dp))
        Button(
            onClick = {
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_SUBJECT, "Comprovante Galaxy Pay")
                    putExtra(Intent.EXTRA_TEXT, receiptText(tx))
                }
                context.startActivity(
                    Intent.createChooser(intent, "Compartilhar comprovante")
                )
            },
            colors = ButtonDefaults.buttonColors(
                containerColor = DouradoGalaxy,
                contentColor = EspacoProfundo
            ),
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp)
        ) {
            Text(text = "Compartilhar texto", fontWeight = FontWeight.Bold)
        }

        Spacer(modifier = Modifier.height(12.dp))
        OutlinedButton(
            onClick = {
                val file = receiptPngFile(context, tx)
                val uri = FileProvider.getUriForFile(
                    context,
                    context.packageName + ".fileprovider",
                    file
                )
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "image/png"
                    putExtra(Intent.EXTRA_STREAM, uri)
                    putExtra(Intent.EXTRA_TEXT, receiptText(tx))
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                }
                context.startActivity(
                    Intent.createChooser(intent, "Compartilhar comprovante (imagem)")
                )
            },
            modifier = Modifier
                .fillMaxWidth()
                .height(54.dp)
        ) {
            Text(text = "Compartilhar imagem PNG", color = CianoGalaxy)
        }
    }
}

@Composable
private fun ReceiptRow(label: String, value: String, bold: Boolean = false) {
    Column(modifier = Modifier.padding(vertical = 4.dp)) {
        Text(
            text = label,
            style = MaterialTheme.typography.labelMedium,
            color = TextoSecundario
        )
        Text(
            text = value,
            style = if (bold) {
                MaterialTheme.typography.headlineMedium
            } else {
                MaterialTheme.typography.bodyLarge
            },
            fontWeight = if (bold) FontWeight.Bold else FontWeight.Normal,
            color = TextoPrincipal
        )
    }
}
