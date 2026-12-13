import 'package:mobile/_import.dart';

class LitanyService extends TitledService<LitanyTitle, LitanyContent> {
  LitanyService({ILitanyRepo? repo, super.userData})
    : super(kind: ContentKind.litany, repo: repo ?? Repositories.litany());
}
