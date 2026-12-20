#!/bin/sh
# Build the static 64-bit Windows libraries that deps/ doesn't include:
# libcrypto from OpenSSL, and a small libcurl using Schannel (the TLS stack
# built into Windows), which checks certificates against the Windows store.
#
# Usage: .ci/build-win64-deps.sh [PREFIX]
#   PREFIX  install directory, deps/win64 by default, where the Makefile
#           looks for them
#
# Needs make, perl, curl and the x86_64-w64-mingw32 compiler. Libraries that
# are already in PREFIX in the right version are not built again.

set -eu

OPENSSL_VERSION=3.5.10
OPENSSL_SHA256=809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03
CURL_VERSION=8.23.0
CURL_SHA256=e3de77cfa6367083c776a26647fc9f633b538c06c3baa73d931a252ac8f72b49

host=x86_64-w64-mingw32
prefix=${1:-$(dirname "$0")/../deps/win64}
mkdir -p "$prefix"
prefix=$(cd "$prefix" && pwd)
jobs=$(nproc)

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# fetch URL SHA256: download a tarball, check it and unpack it in $work
fetch() {
    echo "Downloading $1"
    curl -fsSL --retry 3 -o "$work/source.tar.gz" "$1"
    echo "$2  $work/source.tar.gz" | sha256sum -c -
    tar -xzf "$work/source.tar.gz" -C "$work"
}

if [ ! -f "$prefix/.openssl-$OPENSSL_VERSION" ]; then
    fetch "https://github.com/openssl/openssl/releases/download/openssl-$OPENSSL_VERSION/openssl-$OPENSSL_VERSION.tar.gz" \
        "$OPENSSL_SHA256"
    (
        cd "$work/openssl-$OPENSSL_VERSION"
        # no-module keeps everything in the library instead of separate DLLs
        ./Configure mingw64 --cross-compile-prefix="$host-" \
            --prefix="$prefix" --libdir=lib \
            no-shared no-module no-apps no-tests no-docs
        make -j"$jobs" build_libs
        make install_dev
    )
    touch "$prefix/.openssl-$OPENSSL_VERSION"
fi

if [ ! -f "$prefix/.curl-$CURL_VERSION" ]; then
    fetch "https://curl.se/download/curl-$CURL_VERSION.tar.gz" "$CURL_SHA256"
    (
        cd "$work/curl-$CURL_VERSION"
        ./configure --host="$host" --prefix="$prefix" \
            --disable-shared --enable-static \
            --with-schannel --enable-ipv6 \
            --disable-dict --disable-file --disable-ftp --disable-gopher \
            --disable-imap --disable-ldap --disable-ldaps --disable-mqtt \
            --disable-pop3 --disable-rtsp --disable-smb --disable-smtp \
            --disable-telnet --disable-tftp --disable-websockets \
            --disable-docs --disable-manual --disable-curldebug \
            --without-brotli --without-zstd --without-zlib --without-libpsl \
            --without-libidn2 --without-nghttp2 --without-ngtcp2 \
            --without-nghttp3 --without-libssh2 --without-librtmp \
            CFLAGS="-O2"
        make -j"$jobs" -C lib
        make -C lib install
        make -C include install
    )
    touch "$prefix/.curl-$CURL_VERSION"
fi

echo "64-bit Windows libraries are in $prefix"
