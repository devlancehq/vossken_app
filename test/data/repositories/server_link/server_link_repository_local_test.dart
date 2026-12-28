import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:vossken_app/data/repositories/server_link/server_link_repository_local.dart';
import 'package:vossken_app/domain/models/sync/server_link.dart';
import 'package:vossken_app/utils/result.dart';

void main() {
  const pin = 'sha256/YlmHooYeaSUZ8Bufwii4lyuw65t1FZb9zPYOUwYUR84=';
  final invite = 'A' * 43;
  final encodedPin = Uri.encodeQueryComponent(pin);
  const server = 'url=https%3A%2F%2Fvault.example.com';

  late ServerLinkRepositoryLocal repository;

  setUp(() => repository = ServerLinkRepositoryLocal());
  tearDown(() => repository.dispose());

  test('holds a link until it is taken', () {
    var notified = 0;
    repository.addListener(() => notified++);
    final link = ServerLink(
      url: 'https://vault.example.com',
      pin: pin,
      invite: invite,
    );
    final result = repository.accept(
      Uri.parse('vossken://server?$server&pin=$encodedPin&invite=$invite'),
    );
    expect(result, isA<Ok<ServerLink>>());
    expect(repository.pending, link);
    expect(repository.take(), link);
    expect(repository.pending, isNull);
    expect(notified, 1);
  });

  test('parses a link without holding it', () {
    final link = Uri.parse('vossken://server?$server&pin=$encodedPin');
    expect(repository.parse(link), isA<Ok<ServerLink>>());
    expect(repository.pending, isNull);
  });

  test('accepts the links that the app is opened with', () async {
    final links = StreamController<Uri>();
    final repository = ServerLinkRepositoryLocal(links: links.stream);
    links.add(Uri.parse('vossken://server?$server&pin=$encodedPin'));
    await pumpEventQueue();
    expect(repository.pending, isNotNull);
    links.add(Uri.parse('vossken://server'));
    await pumpEventQueue();
    expect(repository.pending, isNull);
    expect(repository.takeRejected(), isTrue);
    expect(repository.takeRejected(), isFalse);
    links.addError(Exception());
    await pumpEventQueue();
    expect(repository.takeRejected(), isTrue);
    repository.dispose();
    expect(links.hasListener, isFalse);
    await links.close();
  });

  test('ignores unknown parameters and needs no invite', () {
    repository.accept(
      Uri.parse('vossken://server?$server%3A8443&pin=$encodedPin&other=x'),
    );
    expect(
      repository.pending,
      const ServerLink(url: 'https://vault.example.com:8443', pin: pin),
    );
  });

  for (final (reason, link) in [
    (
      'http',
      'vossken://server?url=http%3A%2F%2Fvault.example.com&pin=$encodedPin',
    ),
    (
      'user info',
      'vossken://server?url=https%3A%2F%2Fu%3Ap%40example.com&pin=$encodedPin',
    ),
    ('a path', 'vossken://server?$server%2Fpath&pin=$encodedPin'),
    ('another host', 'vossken://other?$server&pin=$encodedPin'),
    ('another scheme', 'https://server?$server&pin=$encodedPin'),
    ('no pin', 'vossken://server?$server'),
    ('a short pin', 'vossken://server?$server&pin=sha256%2Fshort'),
    ('another pin type', 'vossken://server?$server&pin=md5%2F$encodedPin'),
    (
      'an unpadded pin',
      'vossken://server?$server&pin=${encodedPin.replaceAll('%3D', '')}',
    ),
    (
      'a bad invite',
      'vossken://server?$server&pin=$encodedPin&invite=short',
    ),
    ('an empty invite', 'vossken://server?$server&pin=$encodedPin&invite='),
    ('two addresses', 'vossken://server?$server&$server&pin=$encodedPin'),
    ('a link path', 'vossken://server/x?$server&pin=$encodedPin'),
    ('a fragment', 'vossken://server?$server&pin=$encodedPin#x'),
  ]) {
    test('refuses $reason and drops the link before', () {
      repository.accept(
        Uri.parse('vossken://server?$server&pin=$encodedPin'),
      );
      expect(repository.accept(Uri.parse(link)), isA<Error<ServerLink>>());
      expect(repository.pending, isNull);
    });
  }
}
