import 'package:mobile/_import.dart';

class InvocationSqliteRepo extends TitledSqliteRepo<InvocationTitle, InvocationContent> {
  const InvocationSqliteRepo() : super(invocationTables);
}
