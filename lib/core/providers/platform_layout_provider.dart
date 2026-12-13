import '../constants/k_design.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indicates whether the dedicated Web workspace UI should be rendered.
///
/// Defaults to [kIsWeb] in runtime builds and can be overridden in widget tests
/// to test Web-distinct layouts on Flutter VM.
final isWebPlatformProvider = Provider<bool>((ref) => kIsWeb);

/// Returns `true` when either running in Web mode or on wide desktop viewports.
bool useWebWorkspace(WidgetRef ref, double width) {
  return ref.watch(isWebPlatformProvider) || width >= KDesign.desktop;
}
