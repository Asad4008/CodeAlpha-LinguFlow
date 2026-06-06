import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'app_router.dart';

/// Router provider — re-creates router when FirebaseAuth instance is given.
final routerProvider = Provider.family<GoRouter, FirebaseAuth>((ref, auth) {
  return AppRouter.createRouter(auth);
});
