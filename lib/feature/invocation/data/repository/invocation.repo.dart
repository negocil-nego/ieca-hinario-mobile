import 'package:mobile/_import.dart';

/// Acesso ao conteúdo (SQLite ou Supabase). Favoritos e histórico ficam em [IUserDataRepo].
typedef IInvocationRepo = ITitledRepo<InvocationTitle, InvocationContent>;

/// Tabelas e conversões, partilhadas pelas duas implementações.
const invocationTables = TitledTables<InvocationTitle, InvocationContent>(
  titles: 'tb_invocation_title',
  contents: 'tb_invocation_content',
  foreignKey: 'invocation_title_id',
  contentOrder: 'position',
  title: InvocationMapper.toMapper,
  content: InvocationContentMapper.toMapper,
);
