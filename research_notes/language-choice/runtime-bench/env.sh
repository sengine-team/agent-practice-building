M=$HOME/.local/share/mise/installs
export PATH=$M/go/1.27.3/bin:$M/java/temurin-25.0.4+101.0.LTS/bin:$M/zig/0.15.2/bin:$PATH
export GOFLAGS=-mod=mod GOTOOLCHAIN=local GOCACHE=$PWD/.gocache GOPATH=$PWD/.gopath
export ZIG_GLOBAL_CACHE_DIR=$PWD/.zigcache ZIG_LOCAL_CACHE_DIR=$PWD/.zigcache
