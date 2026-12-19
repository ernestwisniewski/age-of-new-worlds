import '../../features/replay/application/local_replay_store.dart';
import '../../features/replay/infrastructure/atomic_local_replay_store.dart';
import '../../features/save_game/application/local_save_store.dart';
import '../../features/save_game/infrastructure/atomic_local_save_store.dart';

LocalSaveStore createLocalSaveStore() => AtomicLocalSaveStore.production();

LocalReplayStore createLocalReplayStore() =>
    AtomicLocalReplayStore.production();
