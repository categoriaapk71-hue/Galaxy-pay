package br.galaxypay.app

import android.os.Bundle
import android.view.WindowManager
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.CreditCard
import androidx.compose.material.icons.outlined.HelpOutline
import androidx.compose.material.icons.outlined.Home
import androidx.compose.material.icons.outlined.QrCode2
import androidx.compose.material.icons.outlined.ReceiptLong
import androidx.compose.material3.Icon
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalLifecycleOwner
import androidx.compose.ui.unit.dp
import androidx.fragment.app.FragmentActivity
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavType
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import androidx.navigation.navArgument
import br.galaxypay.app.security.BiometricGate
import br.galaxypay.app.ui.screens.AjudaScreen
import br.galaxypay.app.ui.screens.CartaoScreen
import br.galaxypay.app.ui.screens.PixReceiptScreen
import br.galaxypay.app.ui.screens.DepositarScreen
import br.galaxypay.app.ui.screens.ExtratoScreen
import br.galaxypay.app.ui.screens.HomeScreen
import br.galaxypay.app.ui.screens.LockScreen
import br.galaxypay.app.ui.screens.PixTransferScreen
import br.galaxypay.app.ui.theme.DouradoGalaxy
import br.galaxypay.app.ui.theme.EspacoCard
import br.galaxypay.app.ui.theme.EspacoProfundo
import br.galaxypay.app.ui.theme.GalaxyPayTheme
import br.galaxypay.app.ui.theme.TextoSecundario
import br.galaxypay.app.viewmodel.HomeViewModel

private data class BottomItem(
    val route: String,
    val label: String,
    val icon: ImageVector
)

private val bottomItems = listOf(
    BottomItem("home", "Início", Icons.Outlined.Home),
    BottomItem("pix_transfer", "Pix", Icons.Outlined.QrCode2),
    BottomItem("extrato", "Extrato", Icons.Outlined.ReceiptLong),
    BottomItem("cartao", "Cartão", Icons.Outlined.CreditCard),
    BottomItem("ajuda", "Ajuda", Icons.Outlined.HelpOutline)
)

@dagger.hilt.android.AndroidEntryPoint
class MainActivity : FragmentActivity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Proteção de tela: sem print e sem conteúdo nos recentes.
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )

        enableEdgeToEdge()
        setContent {
            GalaxyPayTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = EspacoProfundo
                ) {
                    GalaxyPayApp(activity = this@MainActivity)
                }
            }
        }
    }
}

@Composable
private fun GalaxyPayApp(
    activity: FragmentActivity,
    viewModel: HomeViewModel = hiltViewModel()
) {
    val state by viewModel.uiState.collectAsState()
    val navController = rememberNavController()
    val backStackEntry by navController.currentBackStackEntryAsState()
    val currentRoute = backStackEntry?.destination?.route

    // Tela de bloqueio: abre bloqueado e rebloqueia no ON_STOP
    // (app foi pra segundo plano), igual banco de verdade.
    var locked by remember { mutableStateOf(true) }
    var lockMessage by remember { mutableStateOf<String?>(null) }
    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            if (event == Lifecycle.Event.ON_STOP) {
                locked = true
                lockMessage = null
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose { lifecycleOwner.lifecycle.removeObserver(observer) }
    }

    if (locked) {
        LockScreen(
            message = lockMessage,
            onUnlockWithBiometric = {
                BiometricGate.authenticate(
                    activity = activity,
                    onSuccess = {
                        locked = false
                        lockMessage = null
                    },
                    onError = { message -> lockMessage = message }
                )
            },
            onEnterSimulation = {
                locked = false
                lockMessage = null
            }
        )
        return
    }

    fun navigate(route: String) {
        navController.navigate(route) {
            popUpTo(navController.graph.findStartDestination().id) {
                saveState = true
            }
            launchSingleTop = true
            restoreState = true
        }
    }

    Scaffold(
        containerColor = EspacoProfundo,
        bottomBar = {
            NavigationBar(containerColor = EspacoCard) {
                bottomItems.forEach { item ->
                    NavigationBarItem(
                        selected = currentRoute == item.route,
                        onClick = { navigate(item.route) },
                        icon = {
                            Icon(imageVector = item.icon, contentDescription = item.label)
                        },
                        label = { Text(item.label) },
                        colors = NavigationBarItemDefaults.colors(
                            selectedIconColor = DouradoGalaxy,
                            selectedTextColor = DouradoGalaxy,
                            unselectedIconColor = TextoSecundario,
                            unselectedTextColor = TextoSecundario,
                            indicatorColor = EspacoProfundo
                        )
                    )
                }
            }
        }
    ) { padding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .background(EspacoProfundo)
                .padding(padding)
        ) {
            NavHost(navController = navController, startDestination = "home") {
                composable("home") {
                    HomeScreen(
                        state = state,
                        onToggleVisibility = viewModel::toggleBalanceVisibility,
                        onNavigate = ::navigate,
                        onOpenReceipt = { tx ->
                            navController.navigate("comprovante/${tx.id}")
                        },
                        onRefreshSdui = viewModel::refreshSdui
                    )
                }
                composable("pix_transfer") {
                    PixTransferScreen(
                        state = state,
                        onSendPix = viewModel::sendPix,
                        onReceipt = { tx ->
                            // Comprovante de sucesso antes de voltar.
                            navController.navigate("comprovante/${tx.id}")
                        }
                    )
                }
                composable("depositar") {
                    DepositarScreen(
                        state = state,
                        onDeposit = viewModel::deposit,
                        onReceipt = { tx ->
                            navController.navigate("comprovante/${tx.id}")
                        }
                    )
                }
                composable("extrato") {
                    ExtratoScreen(
                        state = state,
                        onOpenReceipt = { tx ->
                            navController.navigate("comprovante/${tx.id}")
                        }
                    )
                }
                composable("cartao") {
                    CartaoScreen(
                        state = state,
                        onStyleChange = viewModel::setCardStyle,
                        onBlockedChange = viewModel::setCardBlocked,
                        onDailyLimitChange = viewModel::setDailyLimitCents,
                        onVirtualCardChange = viewModel::setVirtualCardActive,
                        onCardPurchase = viewModel::cardPurchase,
                        onReceipt = { tx ->
                            navController.navigate("comprovante/${tx.id}")
                        }
                    )
                }
                composable("ajuda") {
                    AjudaScreen(
                        onTestBiometric = { callback ->
                            BiometricGate.authenticate(
                                activity = activity,
                                onSuccess = {
                                    callback("Biometria confirmada. É tu mesmo, irmão.")
                                },
                                onError = { message -> callback(message) }
                            )
                        }
                    )
                }
                composable(
                    route = "comprovante/{txId}",
                    arguments = listOf(navArgument("txId") { type = NavType.StringType })
                ) { entry ->
                    val txId = entry.arguments?.getString("txId")
                    val tx = state.transactions.firstOrNull { it.id == txId }
                    if (tx != null) {
                        PixReceiptScreen(
                            tx = tx,
                            onBack = { navController.popBackStack() }
                        )
                    } else {
                        // Transação recém-gravada no Room pode levar um instante.
                        Text(
                            text = "Carregando comprovante…",
                            color = TextoSecundario,
                            modifier = Modifier.padding(20.dp)
                        )
                    }
                }
            }
        }
    }
}
