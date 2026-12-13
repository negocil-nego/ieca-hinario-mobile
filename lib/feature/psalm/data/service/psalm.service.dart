import 'package:mobile/_import.dart';

class PsalmService extends TitledService<PsalmsTitle, PsalmsContent> {
  PsalmService({IPsalmRepo? repo, super.userData}) : super(kind: ContentKind.psalm, repo: repo ?? Repositories.psalm());
}
