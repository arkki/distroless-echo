# Distroless Echo

A minimal demonstration of distroless container best practices using Go. This project packages a simple `echo` command implementation in a container built from scratch, resulting in an incredibly small and secure Docker image.

## What is Distroless?

**Distroless** containers contain only your application and its runtime dependencies - no operating system distribution, no shell, no package manager, and no debugging tools. This approach provides:

- **Minimal Attack Surface**: No unnecessary binaries that could be exploited
- **Tiny Image Size**: Only 1.3MB for the entire container
- **Better Security**: Non-root user, no shell access
- **Faster Deployments**: Smaller images mean faster pulls and starts

## What This Code Does

This repository contains a simple Go implementation of the Unix `echo` command:

```go
// Prints command-line arguments to stdout
// Supports -n flag to suppress trailing newline
```

**Usage examples:**
```bash
docker run --rm scratch-echo hello world
# Output: hello world

docker run --rm scratch-echo -n "no newline"
# Output: no newline (without trailing newline)
```

## Why Distroless?

This project uses the `scratch` base image - Docker's empty base layer. The final container contains:

✅ **What's Included:**
- Statically compiled Go binary (1.3MB)
- Minimal runtime configuration files
- Non-root user (UID/GID 65532)

❌ **What's NOT Included:**
- No operating system (Ubuntu, Alpine, etc.)
- No package manager (apt, apk, yum)
- No shell (bash, sh)
- No Unix utilities (ls, cat, grep)
- No debugging tools
- No dynamic libraries

## Building and Running

### Quick Start

```bash
# Build and test
./build.sh

# Or manually:
docker build -t scratch-echo .
docker run --rm scratch-echo hello world
```

### Multi-Stage Build Process

The `Dockerfile` uses a two-stage build:

**Stage 1 - Build** (golang:1.23-alpine):
- Compiles the Go code with static linking (`CGO_ENABLED=0`)
- Strips debug symbols (`-ldflags="-s -w"`)
- Supports cross-platform builds

**Stage 2 - Runtime** (scratch):
- Copies only the compiled binary
- Runs as non-root user
- No OS, no shell, just the application

## Technical Details

### Compilation Flags

```dockerfile
CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH:-amd64} \
go build -trimpath -ldflags="-s -w" -o /out/echo .
```

- `CGO_ENABLED=0`: Produces a statically linked binary (no C dependencies)
- `-trimpath`: Removes file system paths from the binary
- `-ldflags="-s -w"`: Strips symbol table and debug info for smaller size

### Security Features

- Non-root user (UID/GID 65532)
- No shell access
- Minimal attack surface
- Immutable filesystem (read-only possible)

## File Structure

```
.
├── main.go          # Simple echo implementation in Go
├── go.mod           # Go module definition (go 1.23)
├── Dockerfile       # Multi-stage distroless build
├── build.sh         # Build and test script
└── container/       # Built artifacts (generated)
    ├── echo         # Compiled binary (1.3MB)
    └── container.tar
```

## Use Cases

This project demonstrates best practices for:

- Building minimal container images
- Go static compilation
- Security-hardened containers
- Multi-stage Docker builds
- Distroless deployment patterns

## Learning Resources

This repository serves as a template for building production-grade distroless containers. Key takeaways:

1. Use multi-stage builds to separate build and runtime environments
2. Compile statically to eliminate dependencies
3. Use `scratch` or minimal base images
4. Run as non-root users
5. Strip unnecessary metadata from binaries

## License

This is a demonstration project for educational purposes.
