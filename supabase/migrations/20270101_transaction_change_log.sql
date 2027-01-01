-- Atomic transaction edits with an audit entry and rollback support.
-- Transaction updates continue to use the database's existing wallet-balance
-- trigger. A DELETE trigger below reverses the wallet effect of removed rows.

create table if not exists public.transaction_logs (
  id uuid primary key default gen_random_uuid(),
  transaction_id uuid,
  user_id uuid not null references auth.users(id) on delete cascade,
  action text not null check (action in ('create', 'update', 'delete', 'rollback')),
  old_value jsonb,
  new_value jsonb,
  note text,
  created_at timestamptz not null default now(),
  created_by uuid references auth.users(id)
);

alter table public.transaction_logs
  add column if not exists created_by uuid references auth.users(id);

-- Keep the transaction id in audit entries after a transaction is deleted.
alter table public.transaction_logs
  drop constraint if exists transaction_logs_transaction_id_fkey;

create index if not exists transaction_logs_user_created_at_idx
  on public.transaction_logs (user_id, created_at desc);

create index if not exists transaction_logs_transaction_created_at_idx
  on public.transaction_logs (transaction_id, created_at desc);

alter table public.transaction_logs enable row level security;

drop policy if exists "Users can view own transaction logs"
  on public.transaction_logs;
create policy "Users can view own transaction logs"
  on public.transaction_logs
  for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own transaction logs"
  on public.transaction_logs;
create policy "Users can insert own transaction logs"
  on public.transaction_logs
  for insert
  to authenticated
  with check (auth.uid() = user_id and auth.uid() = created_by);

grant select, insert on public.transaction_logs to authenticated;

create or replace function public.update_transaction_with_log(
  p_transaction_id uuid,
  p_wallet_id uuid,
  p_destination_wallet_id uuid,
  p_category_id uuid,
  p_type public.transaction_type,
  p_amount numeric,
  p_note text,
  p_title text,
  p_transaction_date date
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_old_value jsonb;
  v_new_value jsonb;
begin
  if v_user_id is null then
    raise exception 'Authentication is required';
  end if;

  select jsonb_build_object(
    'wallet_id', t.wallet_id,
    'destination_wallet_id', t.destination_wallet_id,
    'category_id', t.category_id,
    'type', t.type,
    'amount', t.amount,
    'note', t.note,
    'title', t.title,
    'transaction_date', t.transaction_date
  )
  into v_old_value
  from public.transactions as t
  where t.id = p_transaction_id
    and t.user_id = v_user_id
  for update;

  if not found then
    raise exception 'Transaction not found or access denied';
  end if;

  v_new_value := jsonb_build_object(
    'wallet_id', p_wallet_id,
    'destination_wallet_id', p_destination_wallet_id,
    'category_id', p_category_id,
    'type', p_type,
    'amount', p_amount,
    'note', p_note,
    'title', coalesce(p_title, ''),
    'transaction_date', p_transaction_date
  );

  if v_old_value is not distinct from v_new_value then
    return;
  end if;

  update public.transactions
  set wallet_id = p_wallet_id,
      destination_wallet_id = p_destination_wallet_id,
      category_id = p_category_id,
      type = p_type,
      amount = p_amount,
      note = p_note,
      title = coalesce(p_title, ''),
      transaction_date = p_transaction_date,
      updated_at = now()
  where id = p_transaction_id
    and user_id = v_user_id;

  insert into public.transaction_logs (
    transaction_id,
    user_id,
    action,
    old_value,
    new_value,
    note,
    created_by
  ) values (
    p_transaction_id,
    v_user_id,
    'update',
    v_old_value,
    v_new_value,
    'Perubahan transaksi',
    v_user_id
  );
end;
$$;

create or replace function public.reverse_deleted_transaction_wallet_balance()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if old.type = 'expense' then
    update public.wallets
    set balance = balance + old.amount,
        updated_at = now()
    where id = old.wallet_id
      and user_id = old.user_id;
  elsif old.type = 'income' then
    update public.wallets
    set balance = balance - old.amount,
        updated_at = now()
    where id = old.wallet_id
      and user_id = old.user_id;
  elsif old.type = 'transfer' then
    update public.wallets
    set balance = balance + old.amount,
        updated_at = now()
    where id = old.wallet_id
      and user_id = old.user_id;

    if old.destination_wallet_id is not null then
      update public.wallets
      set balance = balance - old.amount,
          updated_at = now()
      where id = old.destination_wallet_id
        and user_id = old.user_id;
    end if;
  end if;

  return old;
end;
$$;

-- Disable any pre-existing DELETE balance trigger before applying this one,
-- otherwise the reversal could be applied twice.
drop trigger if exists transaction_delete_reverses_wallet_balance
  on public.transactions;
create trigger transaction_delete_reverses_wallet_balance
  after delete on public.transactions
  for each row
  execute function public.reverse_deleted_transaction_wallet_balance();

create or replace function public.delete_transaction_with_log(p_transaction_id uuid)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_old_value jsonb;
begin
  if v_user_id is null then
    raise exception 'Authentication is required';
  end if;

  select jsonb_build_object(
    'id', t.id,
    'user_id', t.user_id,
    'wallet_id', t.wallet_id,
    'destination_wallet_id', t.destination_wallet_id,
    'category_id', t.category_id,
    'type', t.type,
    'amount', t.amount,
    'note', t.note,
    'title', t.title,
    'transaction_date', t.transaction_date
  )
  into v_old_value
  from public.transactions as t
  where t.id = p_transaction_id
    and t.user_id = v_user_id
  for update;

  if not found then
    raise exception 'Transaction not found or access denied';
  end if;

  delete from public.transactions
  where id = p_transaction_id
    and user_id = v_user_id;

  insert into public.transaction_logs (
    transaction_id,
    user_id,
    action,
    old_value,
    new_value,
    note,
    created_by
  ) values (
    p_transaction_id,
    v_user_id,
    'delete',
    v_old_value,
    null,
    'Transaksi dihapus',
    v_user_id
  );
end;
$$;

create or replace function public.rollback_transaction_log(p_log_id uuid)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_log public.transaction_logs%rowtype;
  v_current_value jsonb;
  v_restored_value jsonb;
begin
  if v_user_id is null then
    raise exception 'Authentication is required';
  end if;

  select *
  into v_log
  from public.transaction_logs
  where id = p_log_id
    and user_id = v_user_id;

  if not found then
    raise exception 'Log not found or access denied';
  end if;

  if v_log.transaction_id is null or v_log.old_value is null then
    raise exception 'This log entry cannot be rolled back';
  end if;

  v_restored_value := v_log.old_value;

  if v_log.action = 'update' then
    if v_log.new_value is null then
      raise exception 'This log entry cannot be rolled back';
    end if;

    select jsonb_build_object(
      'wallet_id', t.wallet_id,
      'destination_wallet_id', t.destination_wallet_id,
      'category_id', t.category_id,
      'type', t.type,
      'amount', t.amount,
      'note', t.note,
      'title', t.title,
      'transaction_date', t.transaction_date
    )
    into v_current_value
    from public.transactions as t
    where t.id = v_log.transaction_id
      and t.user_id = v_user_id
    for update;

    if not found then
      raise exception 'Transaction no longer exists';
    end if;

    if v_current_value is distinct from v_log.new_value then
      raise exception 'Transaction has changed since this log entry; rollback is no longer safe';
    end if;

    update public.transactions
    set wallet_id = (v_restored_value ->> 'wallet_id')::uuid,
        destination_wallet_id = nullif(v_restored_value ->> 'destination_wallet_id', '')::uuid,
        category_id = nullif(v_restored_value ->> 'category_id', '')::uuid,
        type = (v_restored_value ->> 'type')::public.transaction_type,
        amount = (v_restored_value ->> 'amount')::numeric,
        note = v_restored_value ->> 'note',
        title = coalesce(v_restored_value ->> 'title', ''),
        transaction_date = (v_restored_value ->> 'transaction_date')::date,
        updated_at = now()
    where id = v_log.transaction_id
      and user_id = v_user_id;
  elsif v_log.action = 'delete' then
    if exists (
      select 1
      from public.transactions as t
      where t.id = v_log.transaction_id
    ) then
      raise exception 'Transaction already exists; rollback is no longer safe';
    end if;

    insert into public.transactions (
      id,
      user_id,
      wallet_id,
      destination_wallet_id,
      category_id,
      type,
      amount,
      note,
      title,
      transaction_date
    ) values (
      v_log.transaction_id,
      v_user_id,
      (v_restored_value ->> 'wallet_id')::uuid,
      nullif(v_restored_value ->> 'destination_wallet_id', '')::uuid,
      nullif(v_restored_value ->> 'category_id', '')::uuid,
      (v_restored_value ->> 'type')::public.transaction_type,
      (v_restored_value ->> 'amount')::numeric,
      v_restored_value ->> 'note',
      coalesce(v_restored_value ->> 'title', ''),
      (v_restored_value ->> 'transaction_date')::date
    );
    v_current_value := null;
  else
    raise exception 'This log entry cannot be rolled back';
  end if;

  insert into public.transaction_logs (
    transaction_id,
    user_id,
    action,
    old_value,
    new_value,
    note,
    created_by
  ) values (
    v_log.transaction_id,
    v_user_id,
    'rollback',
    v_current_value,
    v_restored_value,
    'Rollback dari log ' || v_log.id::text,
    v_user_id
  );
end;
$$;

revoke all on function public.update_transaction_with_log(
  uuid, uuid, uuid, uuid, public.transaction_type, numeric, text, text, date
) from public;
grant execute on function public.update_transaction_with_log(
  uuid, uuid, uuid, uuid, public.transaction_type, numeric, text, text, date
) to authenticated;

revoke all on function public.delete_transaction_with_log(uuid) from public;
grant execute on function public.delete_transaction_with_log(uuid) to authenticated;

revoke all on function public.rollback_transaction_log(uuid) from public;
grant execute on function public.rollback_transaction_log(uuid) to authenticated;
