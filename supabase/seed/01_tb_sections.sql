insert into tb_sections (id, code, name, is_active) values
(1, 'pt', 'Português', 1),
(2, 'um', 'Umbundu', 0),
(3, 'ng', 'Ngangela', 0),
(4, 'co', 'Cokwe', 0),
(5, 'km', 'Kimbundu', 0),
(6, 'ft', 'Fiote', 0),
(7, 'kk', 'Kikongo', 0),
(8, 'kw', 'Kwanyama', 0)
on conflict (id) do nothing;
