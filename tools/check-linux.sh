#!/bin/bash
# Compiles and tests the part of the mouse that does not touch the system, on Linux, in Docker:
# reading the controller's bytes, aiming, clicks, scrolling, settings and the pretend person.
# There is no Linux program yet: nothing here reads a real controller or moves a real pointer.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -n 's/.*toolchain: "\(.*\)".*/\1/p' package.blood); version=${version:-0.0.28}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
cp joycon.blood link.blood aim.blood screen.blood engine.blood replay.blood store.blood status.blood ./*_tests.blood "$tmp/"
cat > "$tmp/package.blood" <<'P'
Package { name: "jcmouse", version: "0.1.0", test_deps: [Dep { name: "verify", source: .Blood }] }
P
# What the shared files need from the macOS ones: two shapes and one question.
cat > "$tmp/shapes.blood" <<'P'
namespace jcmouse
@repr(C) @derive(Copy, Show) pub struct Point { pub x: f64, pub y: f64 }
@repr(C) @derive(Copy, Show) pub struct Rect { pub x: f64, pub y: f64, pub w: f64, pub h: f64 }
pub fn in_app(path: str) -> bool { path.contains(".app/Contents/MacOS/") }
P
cat > "$tmp/Dockerfile" <<P
FROM ubuntu:24.04
RUN apt-get update -qq && apt-get install -y -qq clang lld curl ca-certificates git libc6-dev >/dev/null
RUN curl -fsSL https://blood-lang.org/install.sh | sh -s -- --version $version
ENV PATH=/root/.blood/bin:\$PATH
WORKDIR /mouse
COPY *.blood ./
RUN blood pkg lock
CMD blood --version && uname -sm && blood check && blood test
P
for arch in ${ARCHS:-arm64 amd64}; do
  echo "== linux/$arch"
  docker build -q --platform "linux/$arch" -t "jcmouse-$arch" "$tmp" >/dev/null
  docker run --rm --platform "linux/$arch" "jcmouse-$arch"
done
