import 'package:mobile/_import.dart';

/// Acesso ao conteúdo (SQLite ou Supabase). Favoritos e histórico ficam em [IUserDataRepo].
typedef ILitanyRepo = ITitledRepo<LitanyTitle, LitanyContent>;

/// Tabelas e conversões, partilhadas pelas duas implementações.
const litanyTables = TitledTables<LitanyTitle, LitanyContent>(
  titles: 'tb_litany_title',
  contents: 'tb_litany_content',
  foreignKey: 'litany_title_id',
  contentOrder: 'id',
  title: LitanyMapper.toMapper,
  content: LitanyContentMapper.toMapper,
);
