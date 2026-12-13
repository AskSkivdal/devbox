#!/bin/bash

HERDR_AGENT=opencode microsandbox run \
  -t \
  --net-rule "allow@host:tcp:1234,allow@dns" \
  --cpus 6 --memory 16G \
  --mount-dir ./:/workspace:rw \
  --workdir /workspace \
  devbox:1 