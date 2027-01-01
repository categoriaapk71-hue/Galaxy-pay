import 'package:flutter/material.dart';

import '../data/cache_local.dart';
import '../data/conta.dart';
import 'tema.dart';

/// Modalidades do Pix no Galaxy Pay — tudo SIMULADO, sem dinheiro
/// real, textos próprios. Crédito só "em preparação com parceiro
/// autorizado": o Galaxy Pay é pré-pago e nada de limite ou parcela
/// está prometido; se um dia existir, juros e taxas existiriam.
abstract final class PixModalidades {
  /// (modalidade, quando usar, custo honesto)
  static const modalidades = <(String, String, String)>[
    (
      'Pix tradicional (chave ou QR)',
      'Pra pagar pessoa ou loja na hora, a qualquer hora do dia, '
          'precisando ter saldo. É o Pix do dia a dia.',
      'Neste protótipo, sem cobrança. Na conta real, condições do '
          'parceiro autorizado, escritas antes de tu usar.',
    ),
    (
      'Pix por aproximação (NFC)',
      'Pra loja física: encosta o celular na maquininha habilitada, '
          'sem ler QR, autenticando toda transação.',
      'Simulado aqui. Depende de celular com NFC, internet, '
          'maquininha habilitada e parceiro autorizado.',
    ),
    (
      'Pix agendado',
      'Pra conta com data certa: aluguel, parcela combinada, mesada. '
          'Programa uma vez ou repete semanal, a cada 15 dias ou '
          'mensal, e cancela antes se precisar.',
      'Simulado e só neste aparelho. Na conta real, lembra de ter '
          'saldo no dia — a gente te avisa antes.',
    ),
    (
      'Pix automático',
      'Pra conta de consumo e assinatura: tu autoriza a empresa uma '
          'vez, com teto por cobrança, e ela cobra sozinha todo mês. '
          'Cancela quando quiser e foge do boleto falso.',
      'Simulado com empresa fictícia. Na conta real, só empresa '
          'autorizada e com teu teto respeitado.',
    ),
    (
      'Pix no crédito',
      'Seria pagar agora e o recebedor receber na hora, com tu '
          'pagando depois ou parcelado. No Galaxy Pay, que é pré-pago, '
          'isso está em preparação com parceiro autorizado.',
      'Nada liberado hoje, sem promessa de limite nem parcela. Se um '
          'dia existir, juros e taxas existiriam e tu simularia o '
          'custo total antes de aceitar.',
    ),
  ];

  static const empresasFicticias = [
    'Luz Exemplo (fictícia)',
    'Internet Exemplo (fictícia)',
    'Assinatura Exemplo (fictícia)',
  ];

  static String? respostaBot(String lower) {
    const fim = ' Vê tudo em Início > Tudo num lugar só > Modalidades '
        'Pix. Hoje é simulação, sem dinheiro real.';
    if (lower.contains('agendado') ||
        lower.contains('programado') ||
        lower.contains('agendar pix')) {
      return 'Pix agendado é pra data certa: programa uma vez ou '
          'repete semanal, 15 dias ou mensal, com lembrete de saldo e '
          'cancelamento antes do dia. Aqui tu cria e cancela na '
          'simulação.$fim';
    }
    if (lower.contains('automático') || lower.contains('automatico')) {
      return 'Pix automático é pra conta de consumo e assinatura: tu '
          'autoriza a empresa com teto por cobrança e cancela quando '
          'quiser. Ajuda a fugir de boleto falso. Aqui a empresa é '
          'fictícia.$fim';
    }
    if (lower.contains('modalidade') ||
        lower.contains('tipos de pix') ||
        lower.contains('qual pix')) {
      return 'Modalidades do Pix: tradicional pra hora, aproximação '
          'na maquininha, agendado pra data certa, automático pra '
          'conta recorrente e crédito em preparação com parceiro '
          'autorizado, sem promessa.$fim';
    }
    if (lower.contains('pix no crédito') ||
        lower.contains('pix no credito') ||
        lower.contains('pix parcelado')) {
      return 'Pix no crédito no Galaxy Pay está em preparação com '
          'parceiro autorizado: somos pré-pago, nada de limite ou '
          'parcela prometido. Se existir um dia, juros e taxas '
          'existiriam, com simulação antes.$fim';
    }
    return null;
  }
}

class PaginaPixModalidades extends StatefulWidget {
  const PaginaPixModalidades({super.key});
  @override
  State<PaginaPixModalidades> createState() => _PaginaPixModalidadesState();
}

class _PaginaPixModalidadesState extends State<PaginaPixModalidades> {
  CacheLocal get cache => CacheLocal.instancia;
  double valorAgendado = 50;
  String quando = 'Amanhã';
  String recorrencia = 'Uma vez';
  String empresa = PixModalidades.empresasFicticias.first;
  double tetoAutomatico = 100;

  Widget _chips<T>(List<T> opcoes, T atual, String Function(T) rotulo,
      ValueChanged<T> aoEscolher) {
    return Wrap(spacing: 10, runSpacing: 10, children: [
      for (final o in opcoes)
        ChoiceChip(
          label: Text(rotulo(o)),
          selected: atual == o,
          selectedColor: CoresGalaxy.dourado,
          backgroundColor: CoresGalaxy.superficie,
          side: const BorderSide(color: CoresGalaxy.borda),
          labelStyle: TextStyle(
              color: atual == o
                  ? CoresGalaxy.fundoEscuro
                  : CoresGalaxy.texto,
              fontWeight: FontWeight.w600),
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onSelected: (_) => setState(() => aoEscolher(o)),
        ),
    ]);
  }

  Widget _cartao(List<Widget> filhos) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: CoresGalaxy.superficie,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CoresGalaxy.borda)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: filhos),
      );

  Widget _rotulo(String texto) => Text(texto,
      style: const TextStyle(
          color: CoresGalaxy.texto, fontWeight: FontWeight.w600));

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: CoresGalaxy.fundoEscuro,
        appBar: AppBar(
          backgroundColor: CoresGalaxy.fundoEscuro,
          foregroundColor: CoresGalaxy.texto,
          title: const Text('Modalidades do Pix'),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
            children: [
              const Text('Quando usar cada Pix',
                  style: TextStyle(
                      fontFamily: fonteTitulo,
                      fontFamilyFallback: fontesFallback,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: CoresGalaxy.texto)),
              const SizedBox(height: 8),
              const Text(
                  'Cinco jeitos de Pix, cada um pro seu momento. Tudo '
                  'simulado neste protótipo, sem dinheiro real.',
                  style:
                      TextStyle(color: CoresGalaxy.suave, height: 1.45)),
              const SizedBox(height: 20),
              for (final (nome, quandoUsar, custo)
                  in PixModalidades.modalidades)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                      color: CoresGalaxy.superficie,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: CoresGalaxy.borda)),
                  child: ExpansionTile(
                    iconColor: CoresGalaxy.dourado,
                    collapsedIconColor: CoresGalaxy.ciano,
                    leading: const Icon(Icons.bolt, color: CoresGalaxy.ciano),
                    title: Text(nome,
                        style: const TextStyle(
                            color: CoresGalaxy.texto,
                            fontWeight: FontWeight.w600)),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                              'Quando usar: $quandoUsar\n\nCusto: $custo',
                              style: const TextStyle(
                                  color: CoresGalaxy.suave, height: 1.5)),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              _cartao([
                const Text('Pix agendado (simulado)',
                    style: TextStyle(
                        color: CoresGalaxy.texto,
                        fontWeight: FontWeight.bold,
                        fontSize: 17)),
                const SizedBox(height: 6),
                const Text(
                    'Cria um agendamento fictício, só neste aparelho. '
                    'A gente te lembraria de deixar saldo no dia.',
                    style: TextStyle(
                        color: CoresGalaxy.suave, height: 1.45)),
                const SizedBox(height: 16),
                _rotulo('Valor'),
                const SizedBox(height: 10),
                _chips([25.0, 50.0, 100.0, 200.0], valorAgendado, reais,
                    (v) => valorAgendado = v),
                const SizedBox(height: 16),
                _rotulo('Quando'),
                const SizedBox(height: 10),
                _chips(['Amanhã', 'Dia 5', 'Dia 10'], quando, (v) => v,
                    (v) => quando = v),
                const SizedBox(height: 16),
                _rotulo('Repete?'),
                const SizedBox(height: 10),
                _chips(['Uma vez', 'Semanal', 'A cada 15 dias', 'Mensal'],
                    recorrencia, (v) => v, (v) => recorrencia = v),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      setState(() => cache.pixAgendados.add(
                          '$valorAgendado|$quando|$recorrencia|Destino fictício'));
                      await cache.salvar();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Pix agendado simulado criado! '
                                    'Lembrete de saldo ligado.')));
                      }
                    },
                    icon: const Icon(Icons.schedule_outlined),
                    label: const Text('Agendar Pix (simulado)'),
                  ),
                ),
                for (var i = 0; i < cache.pixAgendados.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule_outlined,
                        color: CoresGalaxy.ciano),
                    title: Text(
                        '${reais(double.tryParse(cache.pixAgendados[i].split('|').first) ?? 0)} • ${cache.pixAgendados[i].split('|')[1]} • ${cache.pixAgendados[i].split('|')[2]}',
                        style: const TextStyle(color: CoresGalaxy.texto)),
                    subtitle: const Text(
                        'Destino fictício • lembrete de saldo ligado',
                        style: TextStyle(color: CoresGalaxy.suave)),
                    trailing: IconButton(
                      tooltip: 'Cancelar agendamento',
                      icon: const Icon(Icons.close,
                          color: CoresGalaxy.erro),
                      onPressed: () async {
                        setState(() => cache.pixAgendados.removeAt(i));
                        await cache.salvar();
                      },
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              _cartao([
                const Text('Pix automático (simulado)',
                    style: TextStyle(
                        color: CoresGalaxy.texto,
                        fontWeight: FontWeight.bold,
                        fontSize: 17)),
                const SizedBox(height: 6),
                const Text(
                    'Autoriza uma empresa fictícia com teto por '
                    'cobrança. Cancela quando quiser — autorização de '
                    'verdade só com empresa autorizada e parceiro.',
                    style: TextStyle(
                        color: CoresGalaxy.suave, height: 1.45)),
                const SizedBox(height: 16),
                _rotulo('Empresa fictícia'),
                const SizedBox(height: 10),
                _chips(PixModalidades.empresasFicticias, empresa,
                    (v) => v, (v) => empresa = v),
                const SizedBox(height: 16),
                _rotulo('Teto por cobrança'),
                const SizedBox(height: 10),
                _chips([50.0, 100.0, 200.0], tetoAutomatico, reais,
                    (v) => tetoAutomatico = v),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () async {
                      setState(() => cache.pixAutomaticos
                          .add('$tetoAutomatico|Mensal|Automático|$empresa'));
                      await cache.salvar();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Pix automático simulado autorizado!')));
                      }
                    },
                    icon: const Icon(Icons.autorenew_outlined),
                    label: const Text('Autorizar Pix automático (simulado)'),
                  ),
                ),
                for (var i = 0; i < cache.pixAutomaticos.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.autorenew_outlined,
                        color: CoresGalaxy.ciano),
                    title: Text(cache.pixAutomaticos[i].split('|')[3],
                        style: const TextStyle(color: CoresGalaxy.texto)),
                    subtitle: Text(
                        'Teto ${reais(double.tryParse(cache.pixAutomaticos[i].split('|').first) ?? 0)} por cobrança • cancela quando quiser',
                        style: const TextStyle(color: CoresGalaxy.suave)),
                    trailing: IconButton(
                      tooltip: 'Cancelar autorização',
                      icon: const Icon(Icons.close,
                          color: CoresGalaxy.erro),
                      onPressed: () async {
                        setState(() => cache.pixAutomaticos.removeAt(i));
                        await cache.salvar();
                      },
                    ),
                  ),
              ]),
              const SizedBox(height: 20),
              const Text('Teu dinheiro, tua órbita. 🚀',
                  style: TextStyle(
                      color: CoresGalaxy.dourado,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
}

void abrirPixModalidades(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute<void>(
    builder: (_) => const PaginaPixModalidades(),
  ));
}
