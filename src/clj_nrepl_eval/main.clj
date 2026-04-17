(ns clj-nrepl-eval.main
  (:gen-class)
  (:require [clojure-mcp-light.nrepl-eval :as upstream]))

(defn -main [& args]
  (apply upstream/-main args))
