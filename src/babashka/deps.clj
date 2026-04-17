(ns babashka.deps)

(defn add-deps
  "JVM no-op. Upstream clojure-mcp-light uses babashka.deps/add-deps to pull
   runtime deps under bb. For native-image the same libraries are listed in
   deps.edn, so this shim keeps file load-time calls happy."
  [_deps]
  nil)
