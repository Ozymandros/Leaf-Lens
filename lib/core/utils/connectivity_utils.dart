import 'package:connectivity_plus/connectivity_plus.dart';

/// Utility for checking network connectivity status.
///
/// Provides a single-purpose method to determine whether the device
/// can reach the internet before making API calls.
final class ConnectivityUtils {
  const ConnectivityUtils._();

  /// Returns `true` if the device is connected to a network (Wi-Fi, mobile,
  /// or ethernet). Returns `false` if the device is fully offline.
  ///
  /// Note: A `true` result does not guarantee the internet is actually
  /// reachable (e.g., captive portals). API calls should still be wrapped
  /// in try/catch blocks.
  static Future<bool> get isConnected => _isConnected();

  static Future<bool> _isConnected() async {
    final result = await Connectivity().checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }
}
