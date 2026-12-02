import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/api_log_service.dart';

final apiLogProvider = ChangeNotifierProvider<ApiLogService>((ref) {
  return ApiLogService();
});
