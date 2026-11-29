-- QuipRash: rejoining, leaving mid-game, the reigning champion, and prompt authors.
-- Run once in Supabase: SQL Editor > New query > paste > Run. Safe to re-run.
alter table qp_players add column if not exists away boolean not null default false;

create table if not exists qp_champ (
  id int primary key default 1,
  name text not null,
  pic text,
  streak int not null default 1,
  room text,
  won_at timestamptz not null default now()
);
alter table qp_champ enable row level security;
drop policy if exists "open" on qp_champ;
create policy "open" on qp_champ for all to anon, authenticated using (true) with check (true);
grant select, insert, update on qp_champ to anon, authenticated;
do $$ begin
  alter publication supabase_realtime add table qp_champ;
exception when duplicate_object then null; end $$;

-- Who wrote each prompt, by name, so nobody is handed their own prompt in later games.
do $$ begin if to_regclass('qp_prompts') is not null then alter table qp_prompts add column if not exists author_name text; end if; end $$;
