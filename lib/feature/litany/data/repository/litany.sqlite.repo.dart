import 'package:mobile/_import.dart';

class LitanySqliteRepo extends TitledSqliteRepo<LitanyTitle, LitanyContent> {
  const LitanySqliteRepo() : super(litanyTables);
}
