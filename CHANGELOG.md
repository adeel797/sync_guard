## 0.0.1

* Initial release of SyncGuard.
* Supports both Dio and standard http client.
* Automatic queueing of failed mutating requests (POST, PUT, PATCH, DELETE).
* Persistence using Hive.
* Configurable exponential backoff with jitter.
* Reactive sync status streams.
* Internal logging for debugging.
