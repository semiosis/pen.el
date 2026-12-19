(require 'comint)
(require 'pen-comint-commands)

;; Unsure how this has broken
(comment
 (add-to-list 'universal-sidecar-sections '(comint-section :title "Comint!"))
 (remove-from-list 'universal-sidecar-sections '(comint-section :title "Comint!")))
(add-to-list 'universal-sidecar-sections '(comint-section :title "Comint!"))

(defset pen-sidecar-current-buffer nil)
(defun pen-sidecar-get-current-buffer (&optional b-noset)
  (if (not b-noset) (setq pen-sidecar-current-buffer (current-buffer)))
  pen-sidecar-current-buffer)

(defun pen-sidecar-current-buffer-name (&optional b-noset)
  (let ((b (pen-sidecar-get-current-buffer b-noset)))
    (if b
        (buffer-name b))))

(defun pen-sidecar-match-current-buffer-name (pattern &optional b-noset)
  (let ((bn (pen-sidecar-current-buffer-name b-noset)))
    (if bn
        (s-matches-p pattern bn))))

;; TODO Figure out how to wait for (expect) next comint prompt before inserting again into the repl.

(defun comint-smart-insert (game com)
  ;; (tv (format "game: %s, command: %s" game com))
  (with-current-buffer (pen-sidecar-current-buffer-name t)
    (end-of-buffer)
    (let* ((comname (format "pen-comint--%s--%s" (str game) (str com)))
           (comsym (str2sym comname)))
      (if (commandp comsym)
          (call-interactively comsym)
        (insert com)))))

(universal-sidecar-define-section comint-section (file title)
                                  (:major-modes comint-mode
                                                :predicate (or (pen-sidecar-match-current-buffer-name "bsdgames-adventure")
                                                               (pen-sidecar-match-current-buffer-name "battlestar")))
  (let* ((title "Comint!"))
    (universal-sidecar-insert-section comint-section title
      (insert
       (universal-sidecar-fontify-as org-mode ((org-fold-core-style 'overlays))
         ;; This is inserted
         (concat
          "Commands for "  (pen-sidecar-current-buffer-name t) ":\n"
          (s-join " " (-flatten
                       (mapcar
                        (lambda (bn)
                          (format "[[comint-smart-insert:%s %s][%s]]" (first bn) (second bn)
                                  (second bn)))
                        (-filter 'identity
                                 (flatten-once
                                  (loop for c in pen-comint-common-commands
                                        if (pen-sidecar-match-current-buffer-name (car c) t)
                                        collect (mapcar
                                                 (lambda (e) (list (car c)
                                                                   (cond
                                                                    ((listp e) (car e))
                                                                    ((stringp e) e))))
                                                 (cdr c))
                                        else collect nil))))))))))))


(provide 'pen-comint-sidecar)
