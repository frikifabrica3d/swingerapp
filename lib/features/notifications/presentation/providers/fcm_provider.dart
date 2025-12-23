import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/fcm_datasource.dart';

final fcmDatasourceProvider = Provider((ref) => FCMDatasource());
