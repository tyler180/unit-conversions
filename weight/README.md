# Weight unit converter

A small, self-contained Go web app for converting between grams and
avoirdupois ounces. Enter a value in either row and the other row updates
automatically. The displayed units can be customized per browser; grams and
ounces are shown by default.

This app is one component of the `unit-conversions` repository. The commands
below are run from this `weight` directory unless noted otherwise.

## Run locally

```sh
go run .
```

Open <http://localhost:8080>. Set `PORT` to listen on another port.

## Test

```sh
go test ./...
```

## Build the container

```sh
docker build -t tyler180/weight:local .
./scripts/smoke-test.sh tyler180/weight:local
```

The final image is distroless, runs as a non-root user, and writes no
application data to disk.

## CI/CD

Pull requests run formatting, race-enabled tests, `go vet`, a binary build,
Kustomize rendering, and a hardened container smoke test.

After a change to `weight` is merged to `main`, CI runs and the release
workflow automatically increments the latest patch version. It publishes the
image, creates a namespaced tag such as `weight-v0.1.0`, and opens a pull
request in the deployment repository.