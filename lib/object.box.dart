import 'objectbox.g.dart';
import 'object.entity.dart';

class ObjectBox {
  late final Store store;
  late final Box<Cebuano> cebuBox;
  late final Box<Sinama> samaBox;
  late final Box<History> temporalBox;
  late final Box<Settings> panelBox;

  ObjectBox._create(this.store) {
    cebuBox = store.box<Cebuano>();
    samaBox = store.box<Sinama>();
    temporalBox = store.box<History>();
    panelBox = store.box<Settings>();
  }

  static Future<ObjectBox> create() async {
    final store = openStore();
    return ObjectBox._create(await store);
  }
}
