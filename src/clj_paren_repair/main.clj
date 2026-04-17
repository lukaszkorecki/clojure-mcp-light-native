(ns clj-paren-repair.main
  (:gen-class)
  (:require [clojure-mcp-light.paren-repair :as upstream]))

(defn -main [& args]
  (apply upstream/-main args))
