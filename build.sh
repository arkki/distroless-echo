#!/bin/sh
docker build -t scratch-echo .
docker run --rm scratch-echo hello world

