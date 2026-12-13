-- Esquema do conteúdo do hinário no Supabase (mesmas tabelas e ids do SQLite).
-- Favoritos e histórico NÃO vão para aqui: ficam sempre no SQLite do telemóvel.

create table if not exists tb_sections (
  id bigint primary key,
  code text not null unique,
  name text not null unique,
  is_active integer not null default 0
);

create table if not exists tb_hymns_group (
  id bigint primary key,
  name text not null,
  beginning integer not null,
  finished integer not null,
  type text not null default 'NORMAL',
  section_id bigint references tb_sections(id)
);

create table if not exists tb_hymns_number (
  id bigint primary key,
  num integer not null,
  code text not null,
  label text not null,
  type text not null default 'NORMAL',
  hymns_group_id bigint not null references tb_hymns_group(id),
  -- Partitura e áudio (URL completo ou caminho "bucket/pasta/ficheiro" no Storage público).
  -- O nome "flie_mp3" é o que está na tabela do Supabase; a app lê esse nome.
  file_music_xml character varying,
  file_mdi character varying,
  flie_mp3 character varying,
  file_music_image character varying
);

-- Para bases criadas antes destas colunas existirem.
alter table tb_hymns_number add column if not exists file_music_xml character varying;
alter table tb_hymns_number add column if not exists file_mdi character varying;
alter table tb_hymns_number add column if not exists flie_mp3 character varying;
alter table tb_hymns_number add column if not exists file_music_image character varying;

create table if not exists tb_hymns_content (
  id bigint primary key,
  position integer not null,
  content text not null,
  type_stanza text not null default 'VERSE',
  lang text not null,
  hymns_number_id bigint not null references tb_hymns_number(id)
);

create table if not exists tb_invocation_title (
  id bigint primary key,
  name text not null,
  position integer not null,
  section_id bigint not null references tb_sections(id)
);

create table if not exists tb_invocation_content (
  id bigint primary key,
  position integer not null,
  invocation_title_id bigint not null references tb_invocation_title(id),
  books text,
  content text not null
);

create table if not exists tb_litany_title (
  id bigint primary key,
  name text not null,
  position integer not null,
  section_id bigint not null references tb_sections(id)
);

create table if not exists tb_litany_content (
  id bigint primary key,
  person text not null,
  litany_title_id bigint not null references tb_litany_title(id),
  content text not null,
  books text
);

create table if not exists tb_psalms_title (
  id bigint primary key,
  name text not null,
  position integer not null,
  section_id bigint not null references tb_sections(id)
);

create table if not exists tb_psalms_content (
  id bigint primary key,
  person text not null,
  psalms_title_id bigint not null references tb_psalms_title(id),
  content text not null,
  position integer not null
);

create index if not exists idx_hymns_group_section on tb_hymns_group(section_id, type);
create index if not exists idx_hymns_number_group on tb_hymns_number(hymns_group_id, num);
create index if not exists idx_hymns_content_number on tb_hymns_content(hymns_number_id, position);
create index if not exists idx_invocation_title_section on tb_invocation_title(section_id, position);
create index if not exists idx_litany_title_section on tb_litany_title(section_id, position);
create index if not exists idx_psalms_title_section on tb_psalms_title(section_id, position);

-- Leitura pública (só leitura) para a app.
do $$
declare t text;
begin
  foreach t in array array['tb_sections','tb_hymns_group','tb_hymns_number','tb_hymns_content',
    'tb_invocation_title','tb_invocation_content','tb_litany_title','tb_litany_content',
    'tb_psalms_title','tb_psalms_content']
  loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "leitura publica" on %I', t);
    execute format('create policy "leitura publica" on %I for select to anon, authenticated using (true)', t);
  end loop;
end $$;
