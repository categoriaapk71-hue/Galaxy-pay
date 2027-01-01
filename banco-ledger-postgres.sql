-- Galaxy Pay — ledger imutável (PostgreSQL), desenho pro backend
-- do parceiro autorizado. NÃO conectar dinheiro real nisto sem
-- parceiro, contrato e revisão. Sem CPF completo em nenhuma tabela:
-- só documento mascarado + hash com salt guardado fora daqui.

create extension if not exists pgcrypto;

-- Contas (carteiras) dos clientes no parceiro autorizado.
create table if not exists accounts (
    id uuid primary key default gen_random_uuid(),
    holder_name text not null,
    holder_doc_masked text not null,          -- ex.: ***.444.777-**
    holder_doc_hash text not null unique,     -- hash c/ salt, nunca o CPF
    status text not null default 'active'
        check (status in ('active','blocked','closed')),
    created_at timestamptz not null default now()
);

-- Ledger: cada movimentação é um lançamento que NUNCA muda.
-- Correção = novo lançamento de estorno apontando pro original.
create table if not exists ledger_entries (
    id uuid primary key default gen_random_uuid(),
    account_id uuid not null references accounts(id),
    -- Idempotência: mesma chave = mesma operação, nunca debita 2x.
    idempotency_key text not null unique,
    type text not null check (type in (
        'pix_sent','pix_received','deposit','card_purchase',
        'boleto','recharge','cofrinho_in','cofrinho_out','reversal','fee'
    )),
    amount_cents bigint not null check (amount_cents <> 0), -- + entra, - sai
    counterparty_name text,
    counterparty_doc_masked text,             -- mascarado, sempre
    counterparty_institution text,
    pix_key_masked text,
    reversal_of uuid references ledger_entries(id),
    created_at timestamptz not null default now()
);

create index if not exists ledger_entries_account_time_idx
    on ledger_entries (account_id, created_at desc);

-- Imutabilidade: bloqueia UPDATE/DELETE pra qualquer papel da app.
create or replace function forbid_ledger_change()
returns trigger language plpgsql as $$
begin
    raise exception 'ledger imutável: correção é lançamento de estorno';
end $$;

drop trigger if exists ledger_no_update on ledger_entries;
create trigger ledger_no_update
    before update or delete on ledger_entries
    for each row execute function forbid_ledger_change();

-- Saldo NUNCA é coluna editável: é a soma dos lançamentos.
create or replace view account_balances as
select
    a.id as account_id,
    coalesce(sum(l.amount_cents), 0) as balance_cents
from accounts a
left join ledger_entries l on l.account_id = a.id
group by a.id;

-- Débito seguro (exemplo de regra na transação da aplicação):
-- 1) begin; select ... from account_balances where account_id=$1 for update
--    (via lock na conta); 2) se saldo < valor, rollback;
-- 3) insert com idempotency_key única — retry com a mesma chave
--    bate no unique e devolve o lançamento já existente.
