import 'package:flutter/foundation.dart';

class AtlasAuthState {
  AtlasAuthState._();
  static final ValueNotifier<bool> authenticated = ValueNotifier<bool>(false);
}