-- Verifica se o Supabase tem os mesmos dados que assets/db/app.db.
-- Corra no SQL Editor. Cada linha deve mostrar OK.
with expected(tabela, registos, soma_ids, caracteres) as (values
  ('tb_sections', 8, 36, 57),
  ('tb_hymns_group', 86, 3915, 1185),
  ('tb_hymns_number', 1091, 647791, 23916),
  ('tb_hymns_content', 4592, 11306644, 520458),
  ('tb_invocation_title', 27, 378, 348),
  ('tb_invocation_content', 82, 3498, 13992),
  ('tb_litany_title', 41, 916, 958),
  ('tb_litany_content', 517, 133903, 77451),
  ('tb_psalms_title', 46, 1081, 407),
  ('tb_psalms_content', 363, 71991, 51220)
), actual(tabela, registos, soma_ids, caracteres) as (
  select 'tb_sections', count(*), coalesce(sum(id),0), coalesce(sum(length(name)),0) from tb_sections
  union all select 'tb_hymns_group', count(*), coalesce(sum(id),0), coalesce(sum(length(name)),0) from tb_hymns_group
  union all select 'tb_hymns_number', count(*), coalesce(sum(id),0), coalesce(sum(length(label)),0) from tb_hymns_number
  union all select 'tb_hymns_content', count(*), coalesce(sum(id),0), coalesce(sum(length(content)),0) from tb_hymns_content
  union all select 'tb_invocation_title', count(*), coalesce(sum(id),0), coalesce(sum(length(name)),0) from tb_invocation_title
  union all select 'tb_invocation_content', count(*), coalesce(sum(id),0), coalesce(sum(length(content)),0) from tb_invocation_content
  union all select 'tb_litany_title', count(*), coalesce(sum(id),0), coalesce(sum(length(name)),0) from tb_litany_title
  union all select 'tb_litany_content', count(*), coalesce(sum(id),0), coalesce(sum(length(content)),0) from tb_litany_content
  union all select 'tb_psalms_title', count(*), coalesce(sum(id),0), coalesce(sum(length(name)),0) from tb_psalms_title
  union all select 'tb_psalms_content', count(*), coalesce(sum(id),0), coalesce(sum(length(content)),0) from tb_psalms_content
)
select e.tabela,
       e.registos as esperado,
       a.registos as no_supabase,
       case
         when a.registos < e.registos then 'FALTAM ' || (e.registos - a.registos) || ' registos'
         when a.registos > e.registos then 'SOBRAM ' || (a.registos - e.registos) || ' registos'
         when a.soma_ids <> e.soma_ids then 'IDS DIFERENTES'
         when a.caracteres <> e.caracteres then 'TEXTO DIFERENTE'
         else 'OK'
       end as estado
from expected e join actual a using (tabela)
order by e.tabela;
