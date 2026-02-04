# Build a static binary
FROM --platform=$BUILDPLATFORM golang:1.23-alpine AS build
WORKDIR /src
COPY main.go .
RUN go mod init echo && go mod tidy && \
    CGO_ENABLED=0 GOOS=${TARGETOS:-linux} GOARCH=${TARGETARCH:-amd64} \
    go build -trimpath -ldflags="-s -w" -o /out/echo .

# Final image: from scratch
FROM scratch
# Use a numeric, non-root UID/GID (works without /etc/passwd)
USER 65532:65532
COPY --from=build /out/echo /echo
ENTRYPOINT ["/echo"]
