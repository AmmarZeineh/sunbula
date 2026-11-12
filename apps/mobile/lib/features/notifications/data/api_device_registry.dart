import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../../core/network/api_failure.dart';
import '../domain/device_registration.dart';
import '../domain/push_ports.dart';

/// [DeviceRegistry] on the API's `/me/devices`.
class ApiDeviceRegistry implements DeviceRegistry {
  ApiDeviceRegistry(SunbulaApi api) : _devices = api.getDevicesApi();

  final DevicesApi _devices;

  @override
  Future<void> register(String token, DevicePlatform platform) => _call(
    () => _devices.devicesControllerRegister(
      registerDeviceDto: RegisterDeviceDto(
        (b) => b
          ..token = token
          ..platform = switch (platform) {
            DevicePlatform.android => RegisterDeviceDtoPlatformEnum.ANDROID,
            DevicePlatform.ios => RegisterDeviceDtoPlatformEnum.IOS,
          },
      ),
    ),
  );

  @override
  Future<void> unregister(String token) => _call(
    // The generated client puts path parameters in as they are; a token
    // is escaped here so no character of it can change the path.
    () =>
        _devices.devicesControllerUnregister(token: Uri.encodeComponent(token)),
  );

  /// Runs [request]; a failure for want of a connection is a
  /// [RegistryUnreachable], any other its [ApiFailure].
  static Future<void> _call(Future<Object?> Function() request) async {
    try {
      await request();
    } on DioException catch (e) {
      throw switch (ApiFailure.fromDioException(e)) {
        NetworkFailure() => const RegistryUnreachable(),
        final failure => failure,
      };
    }
  }
}
