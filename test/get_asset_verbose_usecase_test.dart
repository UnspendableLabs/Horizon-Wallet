import 'package:flutter_test/flutter_test.dart';
import 'package:horizon/data/sources/network/counterparty_client_factory.dart';
import 'package:horizon/data/sources/repositories/asset_repository_impl.dart';
import 'package:horizon/domain/entities/http_config.dart';
import 'package:horizon/domain/repositories/asset_repository.dart';
import 'package:horizon/domain/services/error_service.dart';
import 'package:horizon/domain/usecases/get_asset_verbose.dart';
import 'package:mocktail/mocktail.dart';

class MockCounterpartyClientFactory extends Mock
    implements CounterpartyClientFactory {}

class MockAssetRepository extends Mock implements AssetRepository {}

class MockErrorService extends Mock implements ErrorService {}

void main() {
  setUpAll(() {
    registerFallbackValue(HttpConfig.mainnet());
  });

  group('AssetRepositoryImpl.getAssetVerbose', () {
    test('rejects empty and whitespace assetName before calling client',
        () async {
      final clientFactory = MockCounterpartyClientFactory();
      final repository =
          AssetRepositoryImpl(counterpartyClientFactory: clientFactory);

      await expectLater(
        repository.getAssetVerbose(
          assetName: '',
          httpConfig: HttpConfig.mainnet(),
        ),
        throwsA(isA<Exception>()),
      );
      await expectLater(
        repository.getAssetVerbose(
          assetName: '   ',
          httpConfig: HttpConfig.mainnet(),
        ),
        throwsA(isA<Exception>()),
      );

      verifyNever(() => clientFactory.getClient(any()));
    });
  });

  group('GetAssetVerboseUseCase', () {
    test('short-circuits empty assetName without repository or Sentry call',
        () async {
      final assetRepository = MockAssetRepository();
      final errorService = MockErrorService();
      final useCase = GetAssetVerboseUseCase(
        assetRepository: assetRepository,
        errorService: errorService,
      );

      final result = await useCase
          .call(GetAssetVerboseParams(
            httpConfig: HttpConfig.mainnet(),
            assetName: '   ',
          ))
          .run();

      expect(result.isLeft(), isTrue);
      verifyNever(() => assetRepository.getAssetVerbose(
            assetName: any(named: 'assetName'),
            httpConfig: any(named: 'httpConfig'),
          ));
      verifyNever(() => errorService.captureException(
            any(),
            stackTrace: any(named: 'stackTrace'),
            message: any(named: 'message'),
            context: any(named: 'context'),
          ));
    });
  });
}
