-- ============================================================
-- GALAXY PAY — PASSO 6: SERVIDOR + LIVRO-CAIXA (PostgreSQL/Supabase)
-- Código 100% original. NÃO executado ainda: é o desenho pronto
-- pra rodar quando o Kleyson mandar (Supabase > SQL Editor > Run).
--
-- ANTES DE RODAR: troque categoriaapk71@gmail.com pelo e-mail de login
-- do painel do fundador (o mesmo do Supabase Auth).
--
-- IDEIA CENTRAL — LIVRO-CAIXA IMUTÁVEL (ledger):
-- * Cada entrada/saída é um LANÇAMENTO novo em `lancamentos`.
-- * Lançamento NUNCA é apagado nem alterado (trigger bloqueia
--   UPDATE/DELETE pra todo mundo, inclusive service_role via SQL
--   comum; correção = lançamento de ESTORNO apontando pro original).
-- * Saldo NÃO é coluna editável: saldo = SOMA dos lançamentos
--   (view `saldos_contas`). Ninguém "mexe no saldo" na mão.
-- * Dinheiro sempre em CENTAVOS (bigint): R$ 10,00 = 1000.
--   Lançamento positivo = entrou, negativo = saiu. Sem float.
-- * Idempotência: mesma `idempotency_key` = mesma operação;
--   repetir (retry de rede, toque duplo) nunca debita 2x.
-- * Débito só pela função `registrar_lancamento`, que trava a
--   conta (FOR UPDATE) e recusa se o saldo não cobre a saída —
--   duas saídas ao mesmo tempo não furam o saldo.
--
-- REGRAS DE SEGURANÇA:
-- * NUNCA guardar: CPF completo, senha, número completo do
--   cartão, CVV, chave Pix completa de terceiros. Só mascarado,
--   hash com salt (fora daqui) e últimos 4 dígitos.
-- * Conta/Pix/cartão REAIS moram no parceiro BaaS autorizado
--   pelo Banco Central; aqui é o espelho/registro da Galaxy.
-- * RLS ligado em TODAS as tabelas: sem política = sem acesso.
--   Visitante só entra na lista de espera com consentimento.
--   Cliente só vê o dele. Fundador vê tudo (painel separado).
--   Dinheiro só o servidor escreve (service_role, nunca no app).
-- ============================================================

create extension if not exists pgcrypto;

-- Quem é o fundador? Só este e-mail logado no Supabase Auth.
create or replace function public.eh_fundador()
returns boolean language sql stable as $$
  select coalesce(auth.jwt() ->> 'email', '') = 'categoriaapk71@gmail.com';
$$;

-- Atualiza `atualizado_em` sozinho nas tabelas editáveis.
create or replace function public.tocar_atualizado_em()
returns trigger language plpgsql as $$
begin
  new.atualizado_em := now();
  return new;
end $$;

-- ============================================================
-- 1) LEADS — lista de espera (compatível com o site no ar)
-- ============================================================
create table if not exists public.leads (
  id            uuid primary key default gen_random_uuid(),
  nome          text not null check (char_length(trim(nome)) between 2 and 120),
  whatsapp      text not null check (whatsapp ~ '^[0-9]{10,13}$'),
  email         text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  profissao     text not null check (char_length(trim(profissao)) between 2 and 80),
  origem        text not null default 'site-app' check (char_length(origem) <= 60),
  consentimento boolean not null default false,
  criado_em     timestamptz not null default now()
);
create unique index if not exists leads_whatsapp_unico on public.leads (whatsapp);
create unique index if not exists leads_email_unico on public.leads (lower(email));
create index if not exists leads_criado_em_idx on public.leads (criado_em desc);
create index if not exists leads_origem_idx on public.leads (origem);

-- ============================================================
-- 2) USUÁRIOS (perfis) — id = id do Supabase Auth.
--    Login/senha é do Auth; CPF completo fica no parceiro.
-- ============================================================
create table if not exists public.perfis (
  id              uuid primary key, -- = auth.users.id
  nome            text not null check (char_length(trim(nome)) between 2 and 120),
  apelido         text check (char_length(apelido) <= 40),
  email           text not null check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
  whatsapp        text check (whatsapp ~ '^[0-9]{10,13}$'),
  profissao       text check (char_length(profissao) <= 80),
  cidade          text check (char_length(cidade) <= 80),
  uf              char(2),
  documento_mascarado text check (documento_mascarado ~ '^\*\*\*\.[0-9]{3}\.[0-9]{3}-\*\*$'),
  documento_hash  text unique, -- hash com salt guardado fora daqui; nunca o CPF
  status          text not null default 'analise'
                  check (status in ('analise','aprovado','recusado','bloqueado','encerrado')),
  email_confirmado    boolean not null default false,
  telefone_confirmado boolean not null default false,
  parceiro_cliente_ref text, -- token/referência no parceiro BaaS
  criado_em       timestamptz not null default now(),
  atualizado_em   timestamptz not null default now()
);
create unique index if not exists perfis_email_unico on public.perfis (lower(email));
create index if not exists perfis_status_idx on public.perfis (status);
drop trigger if exists perfis_tocar on public.perfis;
create trigger perfis_tocar before update on public.perfis
  for each row execute function public.tocar_atualizado_em();

-- ============================================================
-- 3) CONTAS — carteira por finalidade. SEM coluna de saldo:
--    saldo é a soma dos lançamentos (view no fim do arquivo).
-- ============================================================
create table if not exists public.contas (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid not null references public.perfis(id) on delete restrict,
  tipo            text not null default 'principal'
                  check (tipo in ('principal','cofrinho','profissional','familia')),
  nome            text not null default 'Conta Galaxy'
                  check (char_length(trim(nome)) between 2 and 60),
  moeda           char(3) not null default 'BRL' check (moeda = 'BRL'),
  status          text not null default 'ativa'
                  check (status in ('ativa','bloqueada','encerrada')),
  parceiro_conta_ref text, -- conta real mora no parceiro autorizado
  criado_em       timestamptz not null default now(),
  atualizado_em   timestamptz not null default now(),
  unique (perfil_id, tipo, nome)
);
create index if not exists contas_perfil_idx on public.contas (perfil_id);
create index if not exists contas_status_idx on public.contas (status);
drop trigger if exists contas_tocar on public.contas;
create trigger contas_tocar before update on public.contas
  for each row execute function public.tocar_atualizado_em();

-- ============================================================
-- 4) CHAVES PIX do cliente (registro; a chave de verdade vive
--    no DICT via parceiro). Valor guardado mascarado + hash pra
--    detectar duplicidade sem expor a chave completa.
-- ============================================================
create table if not exists public.chaves_pix (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid not null references public.perfis(id) on delete cascade,
  conta_id        uuid not null references public.contas(id) on delete cascade,
  tipo            text not null check (tipo in ('cpf','cnpj','email','telefone','aleatoria')),
  valor_mascarado text not null check (char_length(valor_mascarado) <= 80),
  valor_hash      text not null unique, -- hash com salt; nunca a chave crua
  status          text not null default 'ativa'
                  check (status in ('ativa','removida','bloqueada')),
  criado_em       timestamptz not null default now(),
  removida_em     timestamptz
);
create index if not exists chaves_pix_perfil_idx on public.chaves_pix (perfil_id);
create index if not exists chaves_pix_conta_idx on public.chaves_pix (conta_id);
create index if not exists chaves_pix_ativas_idx on public.chaves_pix (perfil_id) where status = 'ativa';

-- ============================================================
-- 5) LANÇAMENTOS — O LIVRO-CAIXA. Só entra lançamento POSTADO
--    (dinheiro que de fato moveu no parceiro/simulador).
--    Intenção pendente/agendada fica em `transacoes` (item 6).
--    Positivo = entrou, negativo = saiu. Imutável (trigger).
-- ============================================================
create table if not exists public.lancamentos (
  id              uuid primary key default gen_random_uuid(),
  conta_id        uuid not null references public.contas(id) on delete restrict,
  perfil_id       uuid not null references public.perfis(id) on delete restrict,
  -- grupo_id liga as duas pernas de uma transferência interna
  -- (saída numa conta Galaxy + entrada em outra) e o estorno.
  grupo_id        uuid not null default gen_random_uuid(),
  tipo            text not null check (tipo in (
                    'pix_enviado','pix_recebido','pix_aproximacao',
                    'boleto','recarga','compra_cartao','deposito',
                    'saque','transferencia_enviada','transferencia_recebida',
                    'cofrinho_guardar','cofrinho_tirar',
                    'bonus_indicacao','coins_resgate','taxa','estorno','ajuste')),
  valor_centavos  bigint not null check (valor_centavos <> 0),
  descricao       text check (char_length(descricao) <= 200),
  contraparte_nome        text check (char_length(contraparte_nome) <= 120),
  contraparte_doc_mascarado text check (char_length(contraparte_doc_mascarado) <= 20),
  contraparte_instituicao text check (char_length(contraparte_instituicao) <= 120),
  chave_pix_mascarada     text check (char_length(chave_pix_mascarada) <= 80),
  cartao_id       uuid, -- FK adicionada depois de criar `cartoes`
  transacao_id    uuid, -- FK adicionada depois de criar `transacoes`
  estorno_de      uuid references public.lancamentos(id) on delete restrict,
  idempotency_key text not null unique,
  parceiro_ref    text, -- id da operação no parceiro (ex.: endToEndId Pix)
  criado_em       timestamptz not null default now(),
  -- Estorno sempre aponta pro original e tem sinal contrário
  -- (a conferência do sinal é feita na função de estorno).
  check (tipo <> 'estorno' or estorno_de is not null),
  check (estorno_de is null or tipo = 'estorno')
);
create index if not exists lancamentos_conta_data_idx
  on public.lancamentos (conta_id, criado_em desc);
create index if not exists lancamentos_perfil_data_idx
  on public.lancamentos (perfil_id, criado_em desc);
create index if not exists lancamentos_grupo_idx on public.lancamentos (grupo_id);
create index if not exists lancamentos_tipo_idx on public.lancamentos (tipo);
create index if not exists lancamentos_parceiro_ref_idx
  on public.lancamentos (parceiro_ref) where parceiro_ref is not null;

-- IMUTABILIDADE: ninguém altera nem apaga lançamento. Nunca.
create or replace function public.bloquear_alteracao_lancamento()
returns trigger language plpgsql as $$
begin
  raise exception 'livro-caixa imutável: correção é lançamento de estorno';
end $$;
drop trigger if exists lancamentos_sem_update on public.lancamentos;
create trigger lancamentos_sem_update
  before update or delete on public.lancamentos
  for each row execute function public.bloquear_alteracao_lancamento();
-- Nem truncar a tabela inteira passa.
drop trigger if exists lancamentos_sem_truncate on public.lancamentos;
create trigger lancamentos_sem_truncate
  before truncate on public.lancamentos
  for each statement execute function public.bloquear_alteracao_lancamento();

-- ============================================================
-- 6) TRANSAÇÕES — a INTENÇÃO/operação (pode estar processando,
--    agendada, recusada). Quando conclui, gera lançamento(s).
--    Comprovante lê daqui + do lançamento ligado.
-- ============================================================
create table if not exists public.transacoes (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid not null references public.perfis(id) on delete restrict,
  conta_id        uuid not null references public.contas(id) on delete restrict,
  tipo            text not null check (tipo in (
                    'pix','boleto','recarga','compra_cartao','deposito',
                    'saque','transferencia','cofrinho','bonus','estorno')),
  direcao         text not null check (direcao in ('entrada','saida')),
  valor_centavos  bigint not null check (valor_centavos > 0),
  taxa_centavos   bigint not null default 0 check (taxa_centavos >= 0),
  descricao       text check (char_length(descricao) <= 200),
  contraparte_nome        text check (char_length(contraparte_nome) <= 120),
  contraparte_doc_mascarado text check (char_length(contraparte_doc_mascarado) <= 20),
  contraparte_instituicao text check (char_length(contraparte_instituicao) <= 120),
  chave_pix_mascarada     text check (char_length(chave_pix_mascarada) <= 80),
  status          text not null default 'processando'
                  check (status in ('processando','concluida','recusada','cancelada','estornada')),
  idempotency_key text not null unique,
  parceiro_ref    text,
  agendado_para   timestamptz, -- Pix programado/automático
  recorrencia     text check (recorrencia in ('unica','semanal','quinzenal','mensal')),
  criado_em       timestamptz not null default now(),
  concluido_em    timestamptz
);
create index if not exists transacoes_perfil_data_idx
  on public.transacoes (perfil_id, criado_em desc);
create index if not exists transacoes_conta_data_idx
  on public.transacoes (conta_id, criado_em desc);
create index if not exists transacoes_status_idx on public.transacoes (status);
create index if not exists transacoes_agendadas_idx
  on public.transacoes (agendado_para) where status = 'processando';

-- Liga lançamento <-> transação (FK que faltava no item 5).
do $$ begin
  alter table public.lancamentos
    add constraint lancamentos_transacao_fk
    foreign key (transacao_id) references public.transacoes(id) on delete restrict;
exception when duplicate_object then null; end $$;

-- ============================================================
-- 7) CARTÕES — pré-pago, 3 estilos, bloqueio na hora, limite.
--    Número completo/CVV NUNCA aqui: só últimos 4 + token.
-- ============================================================
create table if not exists public.cartoes (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid not null references public.perfis(id) on delete cascade,
  conta_id        uuid not null references public.contas(id) on delete cascade,
  tipo            text not null check (tipo in ('fisico','virtual')),
  estilo          text not null default 'orbita'
                  check (estilo in ('nebulosa','eclipse','orbita')),
  ultimos4        char(4) check (ultimos4 ~ '^[0-9]{4}$'),
  bandeira        text, -- definida pelo emissor parceiro
  status          text not null default 'solicitado'
                  check (status in ('solicitado','producao','enviado','entregue','ativo','bloqueado','cancelado')),
  limite_dia_centavos bigint not null default 1000000
                  check (limite_dia_centavos between 0 and 1000000), -- teto R$ 10.000/dia
  aproximacao_ativa boolean not null default true,
  aproximacao_limite_centavos bigint not null default 50000
                  check (aproximacao_limite_centavos between 0 and 50000), -- R$ 500
  parceiro_cartao_ref text, -- token do emissor
  criado_em       timestamptz not null default now(),
  atualizado_em   timestamptz not null default now()
);
create index if not exists cartoes_perfil_idx on public.cartoes (perfil_id);
create index if not exists cartoes_conta_idx on public.cartoes (conta_id);
create index if not exists cartoes_status_idx on public.cartoes (status);
drop trigger if exists cartoes_tocar on public.cartoes;
create trigger cartoes_tocar before update on public.cartoes
  for each row execute function public.tocar_atualizado_em();

do $$ begin
  alter table public.lancamentos
    add constraint lancamentos_cartao_fk
    foreign key (cartao_id) references public.cartoes(id) on delete restrict;
exception when duplicate_object then null; end $$;

-- ============================================================
-- 8) INDICAÇÕES — R$ 10 + R$ 10 após indicado depositar R$ 10.
--    Bônus vira lançamento tipo 'bonus_indicacao' nas contas.
-- ============================================================
create table if not exists public.indicacoes (
  id              uuid primary key default gen_random_uuid(),
  indicador_id    uuid not null references public.perfis(id) on delete cascade,
  indicado_id     uuid unique references public.perfis(id) on delete set null,
  codigo          text not null,
  deposito_minimo_centavos bigint not null default 1000 check (deposito_minimo_centavos > 0),
  bonus_cada_centavos      bigint not null default 1000 check (bonus_cada_centavos > 0),
  status          text not null default 'aguardando_cadastro'
                  check (status in ('aguardando_cadastro','aguardando_deposito','bonus_pago','recusada')),
  criado_em       timestamptz not null default now(),
  bonus_pago_em   timestamptz,
  check (indicador_id is distinct from indicado_id)
);
create index if not exists indicacoes_indicador_idx on public.indicacoes (indicador_id);
create index if not exists indicacoes_codigo_idx on public.indicacoes (codigo);

-- ============================================================
-- 9) GALAXY COINS — 1 coin/R$ 1 gasto, 100 = R$ 1, não expira.
--    Também é livro-caixa: saldo = soma, sem apagar lançamento.
-- ============================================================
create table if not exists public.galaxy_coins_lancamentos (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid not null references public.perfis(id) on delete restrict,
  lancamento_id   uuid references public.lancamentos(id) on delete restrict,
  tipo            text not null check (tipo in ('ganho','resgate','bonus','estorno','ajuste')),
  pontos          int not null check (pontos <> 0), -- + ganha, - resgata
  motivo          text check (char_length(motivo) <= 200),
  expira_em       timestamptz, -- null = não expira (decisão Galaxy)
  criado_em       timestamptz not null default now()
);
create index if not exists coins_perfil_idx
  on public.galaxy_coins_lancamentos (perfil_id, criado_em desc);
drop trigger if exists coins_sem_update on public.galaxy_coins_lancamentos;
create trigger coins_sem_update
  before update or delete on public.galaxy_coins_lancamentos
  for each row execute function public.bloquear_alteracao_lancamento();

-- ============================================================
-- 10) NOTIFICAÇÕES
-- ============================================================
create table if not exists public.notificacoes (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid not null references public.perfis(id) on delete cascade,
  canal           text not null default 'app' check (canal in ('app','email','whatsapp','sms')),
  titulo          text not null check (char_length(titulo) <= 120),
  mensagem        text not null check (char_length(mensagem) <= 500),
  tipo            text not null default 'geral'
                  check (tipo in ('geral','transacao','cartao','seguranca','promocao','atendimento')),
  lida            boolean not null default false,
  criado_em       timestamptz not null default now()
);
create index if not exists notificacoes_perfil_idx
  on public.notificacoes (perfil_id, criado_em desc);
create index if not exists notificacoes_nao_lidas_idx
  on public.notificacoes (perfil_id) where lida = false;

-- ============================================================
-- 11) ATENDIMENTO (ticket com protocolo) + mensagens bot/humano
-- ============================================================
create table if not exists public.atendimentos (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid references public.perfis(id) on delete set null,
  protocolo       text not null unique,
  assunto         text not null check (char_length(assunto) <= 160),
  canal           text not null default 'app' check (canal in ('app','site','whatsapp','email')),
  status          text not null default 'aberto'
                  check (status in ('aberto','com_bot','com_humano','aguardando_cliente','resolvido','fechado')),
  prioridade      text not null default 'normal'
                  check (prioridade in ('baixa','normal','alta','urgente')),
  criado_em       timestamptz not null default now(),
  resolvido_em    timestamptz
);
create index if not exists atendimentos_perfil_idx on public.atendimentos (perfil_id);
create index if not exists atendimentos_status_idx on public.atendimentos (status);

create table if not exists public.atendimento_mensagens (
  id              uuid primary key default gen_random_uuid(),
  atendimento_id  uuid not null references public.atendimentos(id) on delete cascade,
  autor           text not null check (autor in ('cliente','bot','humano','sistema')),
  mensagem        text not null check (char_length(mensagem) between 1 and 2000),
  -- NUNCA salvar senha/código/CPF/cartão aqui: o bot remove antes.
  criado_em       timestamptz not null default now()
);
create index if not exists mensagens_atendimento_idx
  on public.atendimento_mensagens (atendimento_id, criado_em);

-- ============================================================
-- 12) CONSENTIMENTOS (LGPD) + 13) AUDITORIA
-- ============================================================
create table if not exists public.consentimentos (
  id              uuid primary key default gen_random_uuid(),
  perfil_id       uuid references public.perfis(id) on delete cascade,
  lead_id         uuid references public.leads(id) on delete cascade,
  finalidade      text not null
                  check (finalidade in ('lista_espera','termos_uso','privacidade','marketing','open_finance')),
  versao_texto    text not null,
  aceito          boolean not null,
  criado_em       timestamptz not null default now(),
  revogado_em     timestamptz,
  check (perfil_id is not null or lead_id is not null)
);
create index if not exists consentimentos_perfil_idx on public.consentimentos (perfil_id);

create table if not exists public.auditoria (
  id              uuid primary key default gen_random_uuid(),
  ator            text not null, -- 'fundador', 'sistema', 'parceiro', id do perfil
  acao            text not null,
  tabela          text,
  registro_id     uuid,
  detalhe         text check (char_length(detalhe) <= 500), -- sem dado sensível
  criado_em       timestamptz not null default now()
);
create index if not exists auditoria_data_idx on public.auditoria (criado_em desc);
create index if not exists auditoria_tabela_idx on public.auditoria (tabela, registro_id);
drop trigger if exists auditoria_sem_update on public.auditoria;
create trigger auditoria_sem_update
  before update or delete on public.auditoria
  for each row execute function public.bloquear_alteracao_lancamento();

-- ============================================================
-- VIEWS — saldo e extrato sempre derivados dos lançamentos
-- ============================================================
create or replace view public.saldos_contas as
select
  c.id as conta_id,
  c.perfil_id,
  c.tipo,
  c.nome,
  c.status,
  coalesce(sum(l.valor_centavos), 0)::bigint as saldo_centavos
from public.contas c
left join public.lancamentos l on l.conta_id = c.id
group by c.id, c.perfil_id, c.tipo, c.nome, c.status;

create or replace view public.extrato_contas as
select
  l.id,
  l.conta_id,
  l.perfil_id,
  l.grupo_id,
  l.tipo,
  l.valor_centavos,
  sum(l.valor_centavos) over (
    partition by l.conta_id
    order by l.criado_em, l.id
    rows between unbounded preceding and current row
  )::bigint as saldo_apos_centavos,
  l.descricao,
  l.contraparte_nome,
  l.contraparte_doc_mascarado,
  l.contraparte_instituicao,
  l.chave_pix_mascarada,
  l.estorno_de,
  l.parceiro_ref,
  l.criado_em
from public.lancamentos l;

create or replace view public.galaxy_coins_saldo as
select perfil_id, coalesce(sum(pontos), 0)::bigint as saldo_coins
from public.galaxy_coins_lancamentos
group by perfil_id;

-- Views no Postgres rodam com o dono por padrão; no Supabase,
-- security_invoker faz a view respeitar o RLS de quem consulta.
alter view public.saldos_contas set (security_invoker = true);
alter view public.extrato_contas set (security_invoker = true);
alter view public.galaxy_coins_saldo set (security_invoker = true);

-- ============================================================
-- FUNÇÕES DO LIVRO-CAIXA (só o servidor chama: service_role)
-- ============================================================

-- Registra UM lançamento com trava de saldo e idempotência.
-- Saída (valor negativo) só entra se o saldo atual cobre.
-- Repetir a mesma idempotency_key devolve o lançamento que já
-- existe (retry seguro); mesma chave com valor/conta diferente
-- é recusada. Retorna a linha do lançamento.
create or replace function public.registrar_lancamento(
  p_conta_id        uuid,
  p_tipo            text,
  p_valor_centavos  bigint,           -- + entra, - sai
  p_idempotency_key text,
  p_descricao       text default null,
  p_contraparte_nome        text default null,
  p_contraparte_doc_mascarado text default null,
  p_contraparte_instituicao text default null,
  p_chave_pix_mascarada     text default null,
  p_cartao_id       uuid default null,
  p_transacao_id    uuid default null,
  p_grupo_id        uuid default null,
  p_parceiro_ref    text default null
) returns public.lancamentos
language plpgsql
security definer
set search_path = public
as $$
declare
  v_conta   public.contas%rowtype;
  v_existe  public.lancamentos%rowtype;
  v_saldo   bigint;
  v_novo    public.lancamentos%rowtype;
begin
  if p_valor_centavos = 0 then
    raise exception 'valor do lançamento não pode ser zero';
  end if;

  -- Idempotência primeiro: já existe? devolve o mesmo.
  select * into v_existe from public.lancamentos
   where idempotency_key = p_idempotency_key;
  if found then
    if v_existe.conta_id <> p_conta_id
       or v_existe.valor_centavos <> p_valor_centavos
       or v_existe.tipo <> p_tipo then
      raise exception 'idempotency_key reutilizada com dados diferentes';
    end if;
    return v_existe;
  end if;

  -- Trava a conta: duas saídas simultâneas entram em fila aqui.
  select * into v_conta from public.contas
   where id = p_conta_id for update;
  if not found then
    raise exception 'conta não encontrada';
  end if;
  if v_conta.status <> 'ativa' then
    raise exception 'conta não está ativa (status %)', v_conta.status;
  end if;

  if p_valor_centavos < 0 then
    select coalesce(sum(valor_centavos), 0) into v_saldo
      from public.lancamentos where conta_id = p_conta_id;
    if v_saldo + p_valor_centavos < 0 then
      raise exception 'saldo insuficiente';
    end if;
  end if;

  insert into public.lancamentos (
    conta_id, perfil_id, grupo_id, tipo, valor_centavos, descricao,
    contraparte_nome, contraparte_doc_mascarado, contraparte_instituicao,
    chave_pix_mascarada, cartao_id, transacao_id, idempotency_key, parceiro_ref
  ) values (
    p_conta_id, v_conta.perfil_id, coalesce(p_grupo_id, gen_random_uuid()),
    p_tipo, p_valor_centavos, p_descricao,
    p_contraparte_nome, p_contraparte_doc_mascarado, p_contraparte_instituicao,
    p_chave_pix_mascarada, p_cartao_id, p_transacao_id,
    p_idempotency_key, p_parceiro_ref
  ) returning * into v_novo;

  return v_novo;
end $$;

-- Estorno: lançamento novo, sinal contrário, apontando pro
-- original. Estornar 2x a mesma operação é recusado pela
-- idempotency_key derivada ('estorno:<id do original>').
-- Estorno de saída devolve dinheiro (sempre entra); estorno de
-- entrada tira dinheiro e também respeita o saldo.
create or replace function public.estornar_lancamento(
  p_lancamento_id uuid,
  p_motivo        text default null
) returns public.lancamentos
language plpgsql
security definer
set search_path = public
as $$
declare
  v_orig public.lancamentos%rowtype;
  v_novo public.lancamentos%rowtype;
begin
  select * into v_orig from public.lancamentos where id = p_lancamento_id;
  if not found then
    raise exception 'lançamento original não encontrado';
  end if;
  if v_orig.tipo = 'estorno' then
    raise exception 'estorno não se estorna: faça um lançamento novo';
  end if;

  -- Reaproveita a trava de saldo/idempotência do registro comum,
  -- mas o insert aqui carrega o vínculo estorno_de.
  perform 1 from public.contas where id = v_orig.conta_id for update;
  if -v_orig.valor_centavos < 0 and (
       select coalesce(sum(valor_centavos), 0) from public.lancamentos
        where conta_id = v_orig.conta_id) + (-v_orig.valor_centavos) < 0 then
    raise exception 'saldo insuficiente para estornar esta entrada';
  end if;

  insert into public.lancamentos (
    conta_id, perfil_id, grupo_id, tipo, valor_centavos, descricao,
    contraparte_nome, contraparte_doc_mascarado, contraparte_instituicao,
    chave_pix_mascarada, cartao_id, transacao_id, estorno_de,
    idempotency_key, parceiro_ref
  ) values (
    v_orig.conta_id, v_orig.perfil_id, v_orig.grupo_id, 'estorno',
    -v_orig.valor_centavos,
    coalesce(p_motivo, 'Estorno de ' || v_orig.tipo),
    v_orig.contraparte_nome, v_orig.contraparte_doc_mascarado,
    v_orig.contraparte_instituicao, v_orig.chave_pix_mascarada,
    v_orig.cartao_id, v_orig.transacao_id, v_orig.id,
    'estorno:' || v_orig.id::text, v_orig.parceiro_ref
  ) returning * into v_novo;

  return v_novo;
end $$;

-- Transferência entre duas contas Galaxy: duas pernas no mesmo
-- grupo, tudo ou nada (transação do banco). Trava as contas em
-- ordem de id pra duas transferências cruzadas não travarem.
create or replace function public.transferir_entre_contas(
  p_conta_origem_id  uuid,
  p_conta_destino_id uuid,
  p_valor_centavos   bigint,          -- sempre positivo
  p_idempotency_key  text,
  p_descricao        text default null
) returns uuid                        -- devolve o grupo_id
language plpgsql
security definer
set search_path = public
as $$
declare
  v_grupo uuid := gen_random_uuid();
  v_saida public.lancamentos%rowtype;
begin
  if p_valor_centavos <= 0 then
    raise exception 'valor da transferência tem que ser positivo';
  end if;
  if p_conta_origem_id = p_conta_destino_id then
    raise exception 'origem e destino são a mesma conta';
  end if;

  perform 1 from public.contas
   where id in (p_conta_origem_id, p_conta_destino_id)
   order by id for update;

  v_saida := public.registrar_lancamento(
    p_conta_origem_id, 'transferencia_enviada', -p_valor_centavos,
    p_idempotency_key || ':saida', p_descricao,
    null, null, 'Galaxy Pay', null, null, null, v_grupo, null);

  -- Retry da mesma transferência: a saída já existia com o grupo
  -- dela; devolve esse grupo sem lançar a entrada de novo.
  if v_saida.grupo_id <> v_grupo then
    return v_saida.grupo_id;
  end if;

  perform public.registrar_lancamento(
    p_conta_destino_id, 'transferencia_recebida', p_valor_centavos,
    p_idempotency_key || ':entrada', p_descricao,
    null, null, 'Galaxy Pay', null, null, null, v_grupo, null);

  return v_grupo;
end $$;

-- Funções de dinheiro: NINGUÉM chama direto do app/site.
-- Só o servidor (service_role) executa, depois de validar a
-- operação com o parceiro autorizado.
revoke all on function public.registrar_lancamento(
  uuid, text, bigint, text, text, text, text, text, text, uuid, uuid, uuid, text)
  from public, anon, authenticated;
revoke all on function public.estornar_lancamento(uuid, text)
  from public, anon, authenticated;
revoke all on function public.transferir_entre_contas(uuid, uuid, bigint, text, text)
  from public, anon, authenticated;

-- ============================================================
-- SEGURANÇA (RLS) — ligado em TODAS as tabelas.
-- Sem política = sem acesso. service_role (servidor) ignora RLS
-- e é a ÚNICA via de escrita de dinheiro; a chave service_role
-- nunca vai pro app, site ou painel no navegador.
-- ============================================================
alter table public.leads enable row level security;
alter table public.perfis enable row level security;
alter table public.contas enable row level security;
alter table public.chaves_pix enable row level security;
alter table public.lancamentos enable row level security;
alter table public.transacoes enable row level security;
alter table public.cartoes enable row level security;
alter table public.indicacoes enable row level security;
alter table public.galaxy_coins_lancamentos enable row level security;
alter table public.notificacoes enable row level security;
alter table public.atendimentos enable row level security;
alter table public.atendimento_mensagens enable row level security;
alter table public.consentimentos enable row level security;
alter table public.auditoria enable row level security;

-- LEADS: visitante insere com consentimento; fundador lê tudo,
-- corrige e exclui (LGPD). Cliente nunca vê a lista.
drop policy if exists "leads_insert_publico" on public.leads;
create policy "leads_insert_publico" on public.leads for insert
  to anon, authenticated with check (consentimento = true);
drop policy if exists "leads_select_fundador" on public.leads;
create policy "leads_select_fundador" on public.leads for select
  to authenticated using (public.eh_fundador());
drop policy if exists "leads_update_fundador" on public.leads;
create policy "leads_update_fundador" on public.leads for update
  to authenticated using (public.eh_fundador()) with check (public.eh_fundador());
drop policy if exists "leads_delete_fundador" on public.leads;
create policy "leads_delete_fundador" on public.leads for delete
  to authenticated using (public.eh_fundador());

-- PERFIS: cada um vê/edita só o próprio; fundador vê todos
-- (aba Clientes do painel). Status quem muda é o servidor.
drop policy if exists "perfis_select_proprio" on public.perfis;
create policy "perfis_select_proprio" on public.perfis for select
  to authenticated using (id = auth.uid() or public.eh_fundador());
drop policy if exists "perfis_insert_proprio" on public.perfis;
create policy "perfis_insert_proprio" on public.perfis for insert
  to authenticated with check (id = auth.uid());
drop policy if exists "perfis_update_proprio" on public.perfis;
create policy "perfis_update_proprio" on public.perfis for update
  to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- DINHEIRO E CONTA: cliente só LÊ o dele; fundador lê tudo
-- (aba Lançamentos do painel). Nenhuma escrita direta do app:
-- lançamento/transação/conta/chave só via servidor.
do $$
declare t text;
begin
  foreach t in array array['contas','chaves_pix','lancamentos','transacoes',
                           'cartoes','galaxy_coins_lancamentos']
  loop
    execute format('drop policy if exists "%s_select_proprio" on public.%I', t, t);
    execute format(
      'create policy "%s_select_proprio" on public.%I for select to authenticated '
      'using (perfil_id = auth.uid() or public.eh_fundador())', t, t);
  end loop;
end $$;

-- INDICAÇÕES: indicador e indicado veem a deles; fundador tudo.
drop policy if exists "indicacoes_select_proprio" on public.indicacoes;
create policy "indicacoes_select_proprio" on public.indicacoes for select
  to authenticated
  using (indicador_id = auth.uid() or indicado_id = auth.uid() or public.eh_fundador());

-- NOTIFICAÇÕES: lê as dele e marca como lida.
drop policy if exists "notificacoes_select_proprio" on public.notificacoes;
create policy "notificacoes_select_proprio" on public.notificacoes for select
  to authenticated using (perfil_id = auth.uid() or public.eh_fundador());
drop policy if exists "notificacoes_update_proprio" on public.notificacoes;
create policy "notificacoes_update_proprio" on public.notificacoes for update
  to authenticated using (perfil_id = auth.uid()) with check (perfil_id = auth.uid());

-- ATENDIMENTO: cliente abre e lê o dele; fundador lê/responde.
drop policy if exists "atendimentos_select_proprio" on public.atendimentos;
create policy "atendimentos_select_proprio" on public.atendimentos for select
  to authenticated using (perfil_id = auth.uid() or public.eh_fundador());
drop policy if exists "atendimentos_insert_proprio" on public.atendimentos;
create policy "atendimentos_insert_proprio" on public.atendimentos for insert
  to authenticated with check (perfil_id = auth.uid());
drop policy if exists "atendimentos_update_fundador" on public.atendimentos;
create policy "atendimentos_update_fundador" on public.atendimentos for update
  to authenticated using (public.eh_fundador()) with check (public.eh_fundador());

drop policy if exists "mensagens_select_proprio" on public.atendimento_mensagens;
create policy "mensagens_select_proprio" on public.atendimento_mensagens for select
  to authenticated using (public.eh_fundador() or exists (
    select 1 from public.atendimentos a
    where a.id = atendimento_id and a.perfil_id = auth.uid()));
drop policy if exists "mensagens_insert_cliente" on public.atendimento_mensagens;
create policy "mensagens_insert_cliente" on public.atendimento_mensagens for insert
  to authenticated with check (
    (autor = 'cliente' and exists (
      select 1 from public.atendimentos a
      where a.id = atendimento_id and a.perfil_id = auth.uid()))
    or public.eh_fundador());

-- CONSENTIMENTOS: usuário registra/vê os dele; fundador vê.
drop policy if exists "consentimentos_select_proprio" on public.consentimentos;
create policy "consentimentos_select_proprio" on public.consentimentos for select
  to authenticated using (perfil_id = auth.uid() or public.eh_fundador());
drop policy if exists "consentimentos_insert_proprio" on public.consentimentos;
create policy "consentimentos_insert_proprio" on public.consentimentos for insert
  to authenticated with check (perfil_id = auth.uid());

-- AUDITORIA: só fundador lê; escrita só servidor. E é imutável.
drop policy if exists "auditoria_select_fundador" on public.auditoria;
create policy "auditoria_select_fundador" on public.auditoria for select
  to authenticated using (public.eh_fundador());

-- ============================================================
-- CONFERÊNCIA (rodar depois, manualmente, pra ver se subiu):
--   select tablename from pg_tables
--    where schemaname = 'public' order by 1;
--   select * from public.saldos_contas;   -- saldo = soma
-- Exemplo de uso pelo SERVIDOR (nunca pelo app):
--   select public.registrar_lancamento(
--     '<conta_id>', 'deposito', 5000, 'dep-<id-unico-da-intencao>',
--     'Depósito de teste');
-- ============================================================
