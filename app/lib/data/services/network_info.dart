import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:papo/data/content/content_store.dart';

/// Wi‑Fi or mobile data, for the download rule («التعلم أوفلاين»).
class ConnectivityNetworkInfo implements NetworkInfo {
  const new();

  @override
  Future<NetworkKind> current() async {
    try {
      final kinds = await Connectivity().checkConnectivity();
      if (kinds.contains(ConnectivityResult.wifi) ||
          kinds.contains(ConnectivityResult.ethernet)) {
        return NetworkKind.wifi;
      }
      if (kinds.contains(ConnectivityResult.mobile) ||
          kinds.contains(ConnectivityResult.vpn) ||
          kinds.contains(ConnectivityResult.other)) {
        return NetworkKind.mobile;
      }
      return NetworkKind.none;
    } on Object {
      // Unknown: treat as mobile so the learner is asked, never surprised.
      return NetworkKind.mobile;
    }
  }
}
