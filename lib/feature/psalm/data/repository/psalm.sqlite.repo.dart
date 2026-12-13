import 'package:mobile/_import.dart';

class PsalmSqliteRepo extends TitledSqliteRepo<PsalmsTitle, PsalmsContent> {
  const PsalmSqliteRepo() : super(psalmTables);
}
