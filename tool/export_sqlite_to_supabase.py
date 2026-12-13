#!/usr/bin/env python3
"""Gera supabase/seed/NN_*.sql a partir de assets/db/app.db (só o conteúdo).

Uso: python3 tool/export_sqlite_to_supabase.py
Depois, no SQL Editor do Supabase, corra supabase/schema.sql e a seguir
cada ficheiro de supabase/seed/ pela ordem dos números. Cada ficheiro tem
menos de ~200 KB para o editor aceitar e pode ser corrido de novo sem duplicar.
"""
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DB = ROOT / "assets" / "db" / "app.db"
OUT = ROOT / "supabase" / "seed"
MAX_BYTES = 200_000

# Ordem respeita as chaves estrangeiras. Colunas de favoritos/acessos ficam de fora.
TABLES = {
    "tb_sections": ["id", "code", "name", "is_active"],
    "tb_hymns_group": ["id", "name", "beginning", "finished", "type", "section_id"],
    "tb_hymns_number": ["id", "num", "code", "label", "type", "hymns_group_id", "file_music_xml", "file_mdi", "flie_mp3", "file_music_image"],
    "tb_hymns_content": ["id", "position", "content", "type_stanza", "lang", "hymns_number_id"],
    "tb_invocation_title": ["id", "name", "position", "section_id"],
    "tb_invocation_content": ["id", "position", "invocation_title_id", "books", "content"],
    "tb_litany_title": ["id", "name", "position", "section_id"],
    "tb_litany_content": ["id", "person", "litany_title_id", "content", "books"],
    "tb_psalms_title": ["id", "name", "position", "section_id"],
    "tb_psalms_content": ["id", "person", "psalms_title_id", "content", "position"],
}


def literal(value):
    if value is None:
        return "null"
    if isinstance(value, (int, float)):
        return str(value)
    return "'" + str(value).replace("'", "''") + "'"


def main():
    con = sqlite3.connect(DB)
    OUT.mkdir(parents=True, exist_ok=True)
    for old in OUT.glob("*.sql"):
        old.unlink()
    parts, current, size = [], [], 0
    for table, cols in TABLES.items():
        rows = con.execute(f"select {', '.join(cols)} from {table} order by id").fetchall()
        for i in range(0, len(rows), 100):
            values = ",\n".join("(" + ", ".join(literal(v) for v in row) + ")" for row in rows[i:i + 100])
            stmt = f"insert into {table} ({', '.join(cols)}) values\n{values}\non conflict (id) do nothing;"
            n = len(stmt.encode("utf-8"))
            if current and (size + n > MAX_BYTES or current[0][0] != table):
                parts.append(current)
                current, size = [], 0
            current.append((table, stmt))
            size += n
    if current:
        parts.append(current)
    for idx, part in enumerate(parts, 1):
        name = OUT / f"{idx:02d}_{part[0][0]}.sql"
        name.write_text("\n".join(stmt for _, stmt in part) + "\n", encoding="utf-8")
    print(f"Escritos {len(parts)} ficheiros em {OUT.relative_to(ROOT)}/")
    write_verify(con)


# Texto somado por tabela, para detetar registos cortados ou alterados.
TEXT_COLUMN = {
    "tb_sections": "name", "tb_hymns_group": "name", "tb_hymns_number": "label",
    "tb_hymns_content": "content", "tb_invocation_title": "name", "tb_invocation_content": "content",
    "tb_litany_title": "name", "tb_litany_content": "content", "tb_psalms_title": "name",
    "tb_psalms_content": "content",
}


def write_verify(con):
    """Gera supabase/verify.sql: compara contagens, ids e tamanho do texto com o SQLite."""
    rows = []
    for table in TABLES:
        col = TEXT_COLUMN[table]
        count, ids, chars = con.execute(
            f"select count(*), coalesce(sum(id),0), coalesce(sum(length({col})),0) from {table}").fetchone()
        rows.append((table, col, count, ids, chars))
    expected = ",\n  ".join(f"('{t}', {n}, {i}, {c})" for t, _, n, i, c in rows)
    actual = "\n  union all ".join(
        f"select '{t}', count(*), coalesce(sum(id),0), coalesce(sum(length({c})),0) from {t}"
        for t, c, *_ in rows)
    sql = f"""-- Verifica se o Supabase tem os mesmos dados que assets/db/app.db.
-- Corra no SQL Editor. Cada linha deve mostrar OK.
with expected(tabela, registos, soma_ids, caracteres) as (values
  {expected}
), actual(tabela, registos, soma_ids, caracteres) as (
  {actual}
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
"""
    path = ROOT / "supabase" / "verify.sql"
    path.write_text(sql, encoding="utf-8")
    print(f"Escrito {path.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
