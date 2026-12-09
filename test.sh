#!/bin/bash
#
# Test this on a continuous integration server.
#
set -e

docker pull drupal:12.0.0-rc1-php8.5-fpm-alpine3.24
docker pull drupal:11-fpm-alpine

echo "Testing Dockerfile-11"
docker build -f="Dockerfile-11" -t test-drupal-11 .
echo "Testing Dockerfile-11-dev"
docker build -f="Dockerfile-11-dev" -t test-drupal-11-dev .
echo "Testing Dockerfile-12"
docker build -f="Dockerfile-12" -t test-drupal-12 .
echo "Testing Dockerfile-12-dev"
docker build -f="Dockerfile-12-dev" -t test-drupal-12-dev .

./scripts/lib/test.sh 11
./scripts/lib/test.sh 12

echo ""
echo "Done with all continuous integration tests, your code should be good to go!!!"
echo ""
