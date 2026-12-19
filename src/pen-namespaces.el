(require 'namespaces)

;; Example:
;; (namespace foo :export [hello])
;; (defn hello () "Hello, world!")

;; (namespace bar)
;; (foo/hello)    ; # => "Hello, world!"



;; TODO Make a j:letsf macro which is like letf but automatically adds symbolfunction
;; so that I can quickly alias functions to shorten come code

(defmacro letsf (bindings &rest body)
  ""
  ;; (tv bindings)
  (setq bindings (mapcar
                  (lambda (tp)
                    `((symbol-function ',(car tp))
                      ',(cadr tp)))

                  bindings))
  `(letf ,bindings
     ,@body))

(defmacro shorthand (&rest body)
  `(letsf ((fm format))
          ,@body))

(comment
 (letsf ((fm format))
        (message (fm "yo %s" "hi")))
 (shorthand
  (message (fm "yo %s" "hi")))


 (letsf (((symbol-function 'files--message)
          'ignore-truthy))
        (not-modified)))


(provide 'pen-namespaces)
