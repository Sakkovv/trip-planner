# Network Trace Verification
Sample logs emitted by `ApiClient` (`kDebugMode`) during live execution:
```text
[api] GET /api/json/v1/1/search.php -> 200 (412ms)
[api] GET /api/v1/trips -> 200 (389ms)
[api] POST /api/v1/trips -> 201 (445ms)
[api] PUT /api/v1/trips/1 -> 200 (370ms)
[api] DELETE /api/v1/trips/1 -> 200 (355ms)
```