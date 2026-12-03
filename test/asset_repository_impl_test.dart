import 'package:flutter_test/flutter_test.dart';
import 'package:horizon/data/sources/network/api/v2_api.dart';
import 'package:horizon/data/sources/repositories/asset_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

class MockV2Api extends Mock implements V2Api {}

void main() {
  late MockV2Api mockApi;
  late AssetRepositoryImpl repository;

  setUp(() {
    mockApi = MockV2Api();
    repository = AssetRepositoryImpl(api: mockApi);
  });

  test('getAssetVerbose rejects empty asset name without calling API',
      () async {
    await expectLater(
      repository.getAssetVerbose(''),
      throwsA(isA<Exception>()),
    );
    await expectLater(
      repository.getAssetVerbose('   '),
      throwsA(isA<Exception>()),
    );
    verifyNever(() => mockApi.getAssetVerbose(any(), any()));
  });
}
