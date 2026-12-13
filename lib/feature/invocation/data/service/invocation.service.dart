import 'package:mobile/_import.dart';

class InvocationService extends TitledService<InvocationTitle, InvocationContent> {
  InvocationService({IInvocationRepo? repo, super.userData})
    : super(kind: ContentKind.invocation, repo: repo ?? Repositories.invocation());
}
