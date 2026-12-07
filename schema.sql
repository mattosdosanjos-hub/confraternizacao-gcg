-- Confraternização GCG / CBMSC — lista de presença
create table if not exists public.convidados (
  id text primary key default gen_random_uuid()::text,
  nome text not null check (char_length(nome) between 1 and 60),
  ordem integer not null default 999,
  status text not null default 'pendente' check (status in ('pendente','sim','nao')),
  acomp integer not null default 0 check (acomp between 0 and 12),
  criancas integer not null default 0 check (criancas between 0 and 12 and criancas <= acomp),
  obs text not null default '' check (char_length(obs) <= 120),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);
alter table public.convidados enable row level security;
drop policy if exists "ler lista" on public.convidados;
drop policy if exists "incluir convidado" on public.convidados;
drop policy if exists "responder" on public.convidados;
create policy "ler lista" on public.convidados for select to anon, authenticated using (true);
create policy "incluir convidado" on public.convidados for insert to anon, authenticated with check (status = 'pendente' and acomp = 0);
create policy "responder" on public.convidados for update to anon, authenticated using (true) with check (true);
grant select, insert, update on public.convidados to anon, authenticated;
revoke delete on public.convidados from anon, authenticated;
do $$ begin
  alter publication supabase_realtime add table public.convidados;
exception when duplicate_object then null; end $$;
insert into public.convidados (id, nome, ordem) values
('c01','Comandante-Geral',1),('c02','Subcomandante-Geral',2),('c03','Chefe do Estado-Maior Geral',3),('c04','Corregedor-Geral',4),
('c05','TC Daniel',5),('c06','TC Fernandes',6),('c07','Ten Garcia',7),('c08','Cap Henrique',8),('c09','Sgt Elder',9),
('c10','Sd dos Anjos',10),('c11','Cb Campos',11),('c12','Franciele',12),('c13','Cap Maurício',13),('c14','Cb Juliano',14),
('c15','ST Fraga',15),('c16','Major Sarraff',16),('c17','Sgt Minoru',17),('c18','Cb Ângelo',18),('c19','Sgt Neves',19),
('c20','Alexandre',20),('c21','Cleber',21),('c22','TC Sommer',22),('c23','TC Lemos',23),('c24','Cap Ian',24),
('c25','Major Wagner',25),('c26','Cap Roesner',26)
on conflict (id) do nothing;
-- resposta já dada na versão anterior
update public.convidados set status='sim', acomp=1, criancas=0, obs='Duda' where id='c10' and status='pendente';
