/// Identity of client presentation state, independent of canonical game revisions.
final class ClientSessionIdentity {
  ClientSessionIdentity({this.restoreKey})
    : instance = Object(),
      storageKeys = Set.unmodifiable([?restoreKey]);

  ClientSessionIdentity._(this.instance, this.restoreKey, this.storageKeys);

  final Object instance;
  final String? restoreKey;
  final Set<String> storageKeys;

  ClientSessionIdentity withSave(String slotId) => ClientSessionIdentity._(
    instance,
    restoreKey,
    Set.unmodifiable({...storageKeys, 'local:$slotId'}),
  );
}
