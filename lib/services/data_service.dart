import '../models/kesehatan_models.dart';

class DataService {
  static List<KesehatanModel> data = [];

  static void add(KesehatanModel d) {
    data.add(d);
  }

  static KesehatanModel? get latest => data.isEmpty ? null : data.last;
}
