import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:service_pilot/core/firebase/firebase_init.dart';
import 'package:service_pilot/features/auth/models/user_model.dart';

sealed class AdminSupportSummary {
  const AdminSupportSummary();
}

final class AdminAccountSummary extends AdminSupportSummary {
  const AdminAccountSummary({required this.role, required this.status});

  final String role;
  final String status;
}

final class AdminBookingSummary extends AdminSupportSummary {
  const AdminBookingSummary({
    required this.id,
    required this.status,
    required this.provider,
  });

  final String id;
  final String status;
  final String provider;
}

final adminSupportLookupServiceProvider = Provider<AdminSupportLookupService>(
  (ref) {
    final auth = FirebaseAuth.instance;
    final client = http.Client();
    ref.onDispose(client.close);
    final emulatorHost =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? '10.0.2.2'
            : firestoreEmulatorHost;
    return AdminSupportLookupService(
      client: client,
      projectId: auth.app.options.projectId,
      origin: firestoreEmulatorEnabled
          ? Uri.http('$emulatorHost:$firestoreEmulatorPort')
          : Uri.https('firestore.googleapis.com'),
      readIdToken: (actorId) async {
        final user = auth.currentUser;
        return user != null && user.uid == actorId ? user.getIdToken() : null;
      },
    );
  },
);

class AdminSupportLookupService {
  AdminSupportLookupService({
    required http.Client client,
    required String projectId,
    required Uri origin,
    required Future<String?> Function(String actorId) readIdToken,
  })  : _client = client,
        _root = 'projects/$projectId/databases/(default)/documents',
        _origin = origin,
        _readIdToken = readIdToken;

  final http.Client _client;
  final String _root;
  final Uri _origin;
  final Future<String?> Function(String actorId) _readIdToken;

  static bool isValidId(String input) {
    final id = input.trim();
    return id.isNotEmpty &&
        id.length <= 128 &&
        id != '.' &&
        id != '..' &&
        !id.contains('/') &&
        !id.contains(RegExp(r'[\x00-\x1f\x7f]'));
  }

  Future<AdminAccountSummary?> lookupAccount(
    String accountId, {
    required UserModel actor,
  }) async {
    final fields = await _lookupFields(
      accountId,
      actor: actor,
      collection: 'users',
      fieldNames: const ['role', 'status'],
    );
    if (fields == null) return null;
    if (fields
        case {
          'role': {'stringValue': final String role},
          'status': {'stringValue': final String status},
        }) {
      return AdminAccountSummary(role: role, status: status);
    }
    throw const FormatException('Incomplete account summary');
  }

  Future<AdminBookingSummary?> lookupBooking(
    String bookingId, {
    required UserModel actor,
  }) async {
    final id = bookingId.trim();
    final fields = await _lookupFields(
      id,
      actor: actor,
      collection: 'bookings',
      fieldNames: const ['status', 'providerId', 'providerName'],
    );
    if (fields == null) return null;
    if (fields
        case {
          'status': {'stringValue': final String status},
          'providerId': {'stringValue': final String providerId},
        }) {
      final name = switch (fields['providerName']) {
        {'stringValue': final String value} => value.trim(),
        _ => '',
      };
      return AdminBookingSummary(
        id: id,
        status: status,
        provider: name.isEmpty ? providerId : name,
      );
    }
    throw const FormatException('Incomplete booking summary');
  }

  Future<Map<String, dynamic>?> _lookupFields(
    String id, {
    required UserModel actor,
    required String collection,
    required List<String> fieldNames,
  }) async {
    if (!actor.isAdmin || !actor.isActive) throw _accessDenied();
    if (!isValidId(id)) {
      throw ArgumentError('Invalid lookup ID');
    }
    final token = await _readIdToken(actor.id);
    if (token == null || token.isEmpty) throw _accessDenied();

    // Project the case fields on the server before any data reaches the app.
    final response = await _client
        .post(
          _origin.replace(path: '/v1/$_root:runQuery'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'structuredQuery': {
              'select': {
                'fields': [
                  for (final name in fieldNames) {'fieldPath': name},
                ],
              },
              'from': [
                {'collectionId': collection},
              ],
              'where': {
                'fieldFilter': {
                  'field': {'fieldPath': '__name__'},
                  'op': 'EQUAL',
                  'value': {
                    'referenceValue': '$_root/$collection/${id.trim()}',
                  },
                },
              },
              'limit': 1,
            },
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw _accessDenied();
    }
    if (response.statusCode != 200) {
      throw StateError('Support lookup request failed');
    }
    final rows = jsonDecode(response.body) as List<dynamic>;
    for (final row in rows) {
      if (row case {'error': _}) {
        throw StateError('Support lookup query failed');
      }
      if (row
          case {
            'document': {
              'fields': final Map<String, dynamic> fields,
            }
          }) {
        return fields;
      }
      if (row case {'document': _}) {
        throw const FormatException('Missing support fields');
      }
    }
    return null;
  }

  FirebaseException _accessDenied() =>
      FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
}
