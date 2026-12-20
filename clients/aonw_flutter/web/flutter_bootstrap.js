{{flutter_js}}
{{flutter_build_config}}

// The map and replay routes require a live session. After a reload, start at
// the menu where the player can choose a local save. Keep public links intact.
if (['#/map', '#/replay', '#/multiplayer'].includes(location.hash.split('?')[0])) {
  history.replaceState(history.state, '', location.pathname + location.search);
}
_flutter.loader.load();
