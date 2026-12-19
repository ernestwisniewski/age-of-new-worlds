export 'platform_game_stores_native.dart'
    if (dart.library.js_interop) 'platform_game_stores_web.dart'
    show createLocalReplayStore, createLocalSaveStore;
