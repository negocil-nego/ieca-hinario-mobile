import 'package:mobile/_import.dart';

/// Acesso ao conteúdo (SQLite ou Supabase). Favoritos e histórico ficam em [IUserDataRepo].
typedef IPsalmRepo = ITitledRepo<PsalmsTitle, PsalmsContent>;

/// Tabelas e conversões, partilhadas pelas duas implementações.
const psalmTables = TitledTables<PsalmsTitle, PsalmsContent>(
  titles: 'tb_psalms_title',
  contents: 'tb_psalms_content',
  foreignKey: 'psalms_title_id',
  contentOrder: 'position',
  title: PsalmsMapper.toMapper,
  content: PsalmsContentMapper.toMapper,
);
