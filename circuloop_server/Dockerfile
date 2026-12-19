# Build from the repository root (the directory containing pubspec.lock,
# circuloop_codec/ and circuloop_server/):
#   docker build -f circuloop_server/Dockerfile .
#
# circuloop_server depends on ../circuloop_codec through a path dependency, so
# the build stage copies both packages and generates a minimal Dart workspace
# that keeps dependency versions locked by the repository root pubspec.lock.

# Build stage
FROM dart:3.12.2 AS build

WORKDIR /app
COPY pubspec.lock .
COPY circuloop_codec circuloop_codec
COPY circuloop_server circuloop_server
RUN printf '%s\n' \
  'name: _' \
  'environment:' \
  '  sdk: ^3.12.2' \
  'workspace:' \
  '  - circuloop_codec' \
  '  - circuloop_server' \
  > pubspec.yaml
RUN dart pub get

# Compile the server executable.
WORKDIR /app/circuloop_server
RUN dart build cli --target bin/main.dart --output build
RUN mv build/bundle/bin/main build/bundle/bin/server

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Final stage
FROM alpine:latest
WORKDIR /app

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable and native libraries
COPY --from=build /app/circuloop_server/build/bundle/ ./

# Copy configuration files and resources
COPY --from=build /app/circuloop_server/config/ config/
COPY --from=build /app/circuloop_server/web/ web/
COPY --from=build /app/circuloop_server/migrations/ migrations/

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/circuloop_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command
ENTRYPOINT ./bin/server --mode=$runmode --server-id=$serverid --logging=$logging --role=$role
