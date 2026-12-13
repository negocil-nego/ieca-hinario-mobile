import 'package:mobile/_import.dart';

abstract class ISectionRepo {
  Future<Result<List<Section>>> findAll();
}
