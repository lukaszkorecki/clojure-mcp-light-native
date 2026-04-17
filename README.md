# What is this?

This project turns command line utilities provided by
https://github.com/bhauman/clojure-mcp-light/ as native binaries: no
dependencies on bbin or babashka.  There's nothing wrong with using
either babashka or bbin, but depending on them introduces
complications in scenarios where installation needs to be automated
and come with a little dependencies as possible.

The name is a bit confusing, but that's not on me ;-)

# How does it work?

- original repo is cloned as a submodule
- necessary native-image build harness is added
- binaries come out
- you get them from GH releases

# How to use it?

- clone this repo
- `git submodule update --init`
- `mise run build:all`

or to build individual binaries:

```
mise run build:clj-nrepl-eval
mise run build:clj-paren-repair
```

# Non goals

- Claude hook support
- configuring Claude or any other AI assistant

# License

EPL-2.0 same as `clojure-mcp-light`
