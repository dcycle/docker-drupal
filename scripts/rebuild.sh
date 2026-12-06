#!/bin/bash
# Rebuild script
# This is meant to be run on a regular basis after the Wednesdays security
# window, to rebuild the images with the latest security features.

set -e

./test.sh

CREDENTIALS="$HOME/.dcycle-docker-credentials.sh"

if [ ! -f "$CREDENTIALS" ]; then
  echo "Please create $CREDENTIALS and add to it:"
  echo "DOCKERHUBUSER=xxx"
  echo "DOCKERHUBPASS=xxx"
  exit;
else
  source "$CREDENTIALS";
fi

DATE=`date '+%Y-%m-%d-%H-%M-%S-%Z'`

# Register QEMU emulators with binfmt_misc so buildx can build for other
# architectures (e.g. arm64 for M1 native images). This replaces
# https://github.com/dcycle/prepare-docker-buildx, which relies on
# update-binfmts (binfmt-support), no longer installed by default on
# Ubuntu 24.04. See https://docs.docker.com/build/building/multi-platform/.
docker run --privileged --rm tonistiigi/binfmt --install all

docker buildx create --name mybuilder
docker buildx use mybuilder
docker buildx inspect --bootstrap

docker login -u"$DOCKERHUBUSER" -p"$DOCKERHUBPASS"

# Rebuild the entire thing because there may be security updates
# since the last build.

source ./scripts/lib/rebuild-version-multiarch.sh 10-fpm-alpine 10-php8.1-fpm-alpine linux/amd64,linux/arm64/v8
source ./scripts/lib/rebuild-version-multiarch.sh 10-fpm-alpine-dev 10-php8.1-fpm-alpine linux/amd64,linux/arm64/v8
source ./scripts/lib/rebuild-version-multiarch.sh 11 11-php8.3-fpm-alpine3.20 linux/amd64,linux/arm64/v8
source ./scripts/lib/rebuild-version-multiarch.sh 11-dev 11-php8.3-fpm-alpine3.20 linux/amd64,linux/arm64/v8
source ./scripts/lib/rebuild-version-multiarch.sh 12-beta2-fpm-alpine 12.0.0-beta2-php8.5-fpm-alpine linux/amd64,linux/arm64/v8
source ./scripts/lib/rebuild-version-multiarch.sh 12-beta2-fpm-alpine-dev 12.0.0-beta2-php8.5-fpm-alpine linux/amd64,linux/arm64/v8
