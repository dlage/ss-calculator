#!/bin/sh
set -eu
version=4.0.10
sha256=b53eef3371fa5d3e3b74340edcd015f06d5d8853968d4e539a5264fce41ed9f1
prefix=/opt/ruby/$version
if test -x "$prefix/bin/ruby"; then
  "$prefix/bin/ruby" --version
  exit 0
fi
build_dir=$(mktemp -d /tmp/ss-calculator-ruby.XXXXXX)
trap 'rm -rf "$build_dir"' EXIT
cd "$build_dir"
curl --fail --location --retry 3 -o ruby.tar.gz "https://cache.ruby-lang.org/pub/ruby/4.0/ruby-$version.tar.gz"
printf '%s  ruby.tar.gz\n' "$sha256" | sha256sum --check
# Dependencies: build-essential libssl-dev libyaml-dev zlib1g-dev libreadline-dev.
tar -xzf ruby.tar.gz
cd "ruby-$version"
./configure --prefix="$prefix" --enable-shared --disable-install-doc --disable-yjit
make -j "${BUILD_JOBS:-4}"
make install
"$prefix/bin/ruby" --version
