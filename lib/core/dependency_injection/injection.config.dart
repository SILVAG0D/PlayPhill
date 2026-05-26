// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:play_phill/features/audio_player/data/datasources/audio_local_datasource.dart'
    as _i989;
import 'package:play_phill/features/audio_player/data/repositories/audio_repository_impl.dart'
    as _i580;
import 'package:play_phill/features/audio_player/domain/repositories/audio_repository.dart'
    as _i1025;
import 'package:play_phill/features/audio_player/domain/usecases/change_speed_use_case.dart'
    as _i313;
import 'package:play_phill/features/audio_player/domain/usecases/import_audio_use_case.dart'
    as _i713;
import 'package:play_phill/features/audio_player/domain/usecases/pause_audio_use_case.dart'
    as _i567;
import 'package:play_phill/features/audio_player/domain/usecases/play_audio_use_case.dart'
    as _i462;
import 'package:play_phill/features/audio_player/presentation/cubit/audio_player_cubit.dart'
    as _i1028;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.lazySingleton<_i989.AudioLocalDatasource>(
      () => _i989.AudioLocalDatasourceImpl(),
    );
    gh.lazySingleton<_i1025.AudioRepository>(
      () => _i580.AudioRepositoryImpl(gh<_i989.AudioLocalDatasource>()),
    );
    gh.factory<_i313.ChangeSpeedUseCase>(
      () => _i313.ChangeSpeedUseCase(gh<_i1025.AudioRepository>()),
    );
    gh.factory<_i713.ImportAudioUseCase>(
      () => _i713.ImportAudioUseCase(gh<_i1025.AudioRepository>()),
    );
    gh.factory<_i567.PauseAudioUseCase>(
      () => _i567.PauseAudioUseCase(gh<_i1025.AudioRepository>()),
    );
    gh.factory<_i462.PlayAudioUseCase>(
      () => _i462.PlayAudioUseCase(gh<_i1025.AudioRepository>()),
    );
    gh.factory<_i1028.AudioPlayerCubit>(
      () => _i1028.AudioPlayerCubit(
        gh<_i713.ImportAudioUseCase>(),
        gh<_i462.PlayAudioUseCase>(),
        gh<_i567.PauseAudioUseCase>(),
        gh<_i313.ChangeSpeedUseCase>(),
        gh<_i1025.AudioRepository>(),
      ),
    );
    return this;
  }
}
