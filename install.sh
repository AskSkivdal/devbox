
set -e

docker build -t devbox:1  --progress=plain .
docker save devbox:1 | microsandbox load --tag devbox:1
