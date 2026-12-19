(require 'warnings)
(require 'help)
(require 'yasnippet)
(require 'yasnippet-snippets)
(require 'ivy-yasnippet)
(require 'consult-yasnippet)
(require 'auto-yasnippet)

(setq yas-snippet-dirs
      (-uniq-u
       (append yas-snippet-dirs
               (string2list (esnc "find ~+ -name 'snippets' -type d" nil pen-user-emacs-directory))
               (string2list (esnc "find ~+ -name 'snippets' -type d" nil (f-join user-emacs-directory "elpa-full"))))))

;; (pendir (f-join pen-user-emacs-directory "pen.el"))

(setq warning-minimum-level :error)
(add-to-list 'warning-suppress-types '(yasnippet backquote-change))

(defun pen-yas-insert-snippet ()
  (interactive)
  (cond
   ((derived-mode-p 'term-mode)
    (pen-yas-insert-snippet-term))
   ((derived-mode-p 'vterm-mode)
    (pen-yas-insert-snippet-vterm))
   (t
    (pen-yas-insert-snippet-innerf))))

(defun pen-yas-insert-snippet-innerf ()
  (interactive)

  (yas-insert-snippet)

  (comment
   (if (>= (prefix-numeric-value current-prefix-arg) 4)
       (yas-insert-snippet)
     ;; Disable until I can be bothered debugging ivy-yasnippet
     ;; (call-interactively 'ivy-yasnippet)
     
     ;; Disable until I can be bothered debugging consult-yasnippet
     ;; (call-interactively 'consult-yasnippet)
     )))

(defun pen-yas-insert-snippet-term ()
  (interactive)
  ;; Firstly, get off the current term window. It will go haywire with fz
  (let ((s))
    (save-window-excursion
      (switch-to-buffer "*scratch*")
      (let ((b (new-buffer-from-string
                ""
                "yastemp"
                (intern
                 (fz (chomp (pen-sn "find " (pen-q pen-snippets-directory) " -maxdepth 1 -mindepth 1 -type d | sed '/\\.git/d' | sed 's=^.*/=='"))
                     nil nil "yas-insert-snippet-term: ")))))
        (save-window-excursion
          (save-excursion
            (with-current-buffer b
              (switch-to-buffer b)
              (pen-yas-insert-snippet-innerf))))
        (setq s (buffer-to-string b))
        (kill-buffer b)))
    (term-send-raw-string s)))

(defun pen-yas-insert-snippet-vterm ()
  (interactive)
  ;; Firstly, get off the current term window. It will go haywire with fz
  (let ((s))
    (save-window-excursion
      (switch-to-buffer "*scratch*")
      (let ((b (new-buffer-from-string
                ""
                "yastemp"
                (intern
                 (fz (chomp (pen-sn "find /home/shane/source/git/mullikine/yas-snippets -maxdepth 1 -mindepth 1 -type d | sed '/\\.git/d' | sed 's=^.*/=='"))
                     nil nil "yas-insert-snippet-term: ")))))
        (save-window-excursion
          (save-excursion
            (with-current-buffer b
              (switch-to-buffer b)
              (pen-yas-insert-snippet-innerf))))
        (setq s (buffer-to-string b))
        (kill-buffer b)))
    (vterm-insert s)))

(advice-add 'yas-describe-tables
            :after '(lambda (&rest args)
                      "Give the buffer a unique name and recenter to the top"
                      (with-current-buffer "*YASnippet Tables*"
                        (ignore-errors (rename-buffer (concat "*YASnippet Tables-" (myuuidshort)) "*") t))))

(defun yas-load-snippet-buffer-and-close-after-advice (&rest args)
  (yas-reload-all))

(advice-add 'yas-load-snippet-buffer-and-close :after 'yas-load-snippet-buffer-and-close-after-advice)

(setq yas-new-snippet-default "\
# -*- mode: snippet -*-
# name: $1
# group: 
# key: ${2:${1:$(yas--key-from-desc yas-text)}}
# --
$0`(yas-escape-text yas-selected-text)`")

(setq yas-wrap-around-region nil)

(pen-bp grep / | xargs -l mkdir -p (pen-list2str yas-snippet-dirs))

(defun pen-yas-complete ()
  "This just makes yas-complete a whole lot more reliable."
  (interactive)
  (yas-minor-mode 1)
  (company-abort)
  (try
   (call-interactively
    (company-yasnippet
     'interactive))
   nil)
  (yas-expand))

(defun show-yas-for-ext (ext)
  (with-temp-buffer
    (yas-describe-tables)))

(defun yas-tables-imenu ()
  (interactive)
  (let ((b (call-interactively 'yas-describe-tables)))
    ;; TODO Ensure that
    (switch-to-buffer "*YASnippet Tables*"))
  (call-interactively 'pen-helm-imenu))

(add-hook 'yas-minor-mode-hook
          (lambda ()
            (yas-activate-extra-mode '_)))

(defun activate-yas-python-interpreter ()
  (yas-minor-mode 1)
  (yas-activate-extra-mode 'python-mode))

(add-hook 'inferior-python-mode-hook #'activate-yas-python-interpreter)

(defun activate-yas-sql-interpreter ()
  (yas-minor-mode 1)
  (yas-activate-extra-mode 'sql-mode))

(add-hook 'sql-interactive-mode-hook #'activate-yas-sql-interpreter)

(cl-defun yasnew (ext &key contents &key name &key shortcut)
  (interactive)
  (if ext
      (let ((fp (concat "/tmp/" ext)))
        (find-file fp)
        (yas-new-snippet)
        (pen-kill-buffer-immediately fp)
        (if name
            (insert contents))
        (if key
            (progn (search-forward-regexp "key: ")
                   (insert key)))
        (if contents
            (progn (end-of-buffer)
                   (insert contents))))))

;; This also starts yas minor mode if it's not already enabled
(defun pen-yas-reload-all ()
  (interactive)
  (yas-minor-mode 1)
  (call-interactively 'yas/reload-all))

;; Fix the issue with selecting code and creating a new snippet
;; Would duplicate the code
(defun yas-new-snippet (&optional no-template)
  "Pops a new buffer for writing a snippet.

Expands a snippet-writing snippet, unless the optional prefix arg
NO-TEMPLATE is non-nil."
  (interactive "P")

  (let ((guessed-directories (yas--guess-snippet-directories))
        (yas-selected-text (or yas-selected-text
                               (and (region-active-p)
                                    (buffer-substring-no-properties
                                     (region-beginning) (region-end))))))

    ;; (tvd "hi" :dir "/")
    (switch-to-buffer yas-new-snippet-buffer-name)
    (erase-buffer)
    (kill-all-local-variables)
    (snippet-mode)
    (yas-minor-mode 1)
    (set (make-local-variable 'yas--guessed-modes)
         (mapcar (lambda (d) (yas--table-mode (car d)))
                 guessed-directories))
    (set (make-local-variable 'default-directory)
         (car (cdr (car guessed-directories))))
    (pen-sn (concat "mkdir -p " (pen-q default-directory)) nil "/")
     (if (and (not no-template) yas-new-snippet-default)
         (yas-expand-snippet yas-new-snippet-default))))

(defun yas-expand-snippet (snippet &optional start end expand-env)
  "Expand SNIPPET at current point.

Text between START and END will be deleted before inserting
template.  EXPAND-ENV is a list of (SYM VALUE) let-style dynamic
bindings considered when expanding the snippet.  If omitted, use
SNIPPET's expand-env field.

SNIPPET may be a snippet structure (e.g., as returned by
`yas-lookup-snippet'), or just a snippet body (which is a string
for normal snippets, and a list for command snippets)."
  (cl-assert (and yas-minor-mode
                  (memq 'yas--post-command-handler post-command-hook))
             nil
             "[yas] `yas-expand-snippet' needs properly setup `yas-minor-mode'")
  (run-hooks 'yas-before-expand-snippet-hook)

  (let* ((clear-field
          (let ((field (and yas--active-field-overlay
                            (overlay-buffer yas--active-field-overlay)
                            (overlay-get yas--active-field-overlay 'yas--field))))
            (and field (yas--skip-and-clear-field-p
                        field (point) (point) 0)
                 field)))
         (start (cond (start)
                      ((region-active-p)
                       (region-beginning))
                      (clear-field
                       (yas--field-start clear-field))
                      (t (point))))
         (end (cond (end)
                    ((region-active-p)
                     (region-end))
                    (clear-field
                     (yas--field-end clear-field))
                    (t (point))))
         (to-delete (and (> end start)
                         (buffer-substring-no-properties start end)))
         (yas-selected-text
          (cond (yas-selected-text)
                ((and (region-active-p)
                      (not clear-field))
                 to-delete))))
    (goto-char start)
    (setq yas--indent-original-column (current-column))
    ;; Delete the region to delete, this *does* get undo-recorded.
    (when to-delete
      (delete-region start end))

    (let ((content (if (yas--template-p snippet)
                       (yas--template-content snippet)
                     snippet)))

      (when (and (not expand-env) (yas--template-p snippet))
        (setq expand-env (yas--template-expand-env snippet)))
      (cond ((listp content)
             ;; x) This is a snippet-command.
             (yas--eval-for-effect content))
            (t
             ;; x) This is a snippet-snippet :-)
             (setq yas--start-column (current-column))
             ;; Stacked expansion: also shoosh the overlay modification hooks.
             (let ((yas--inhibit-overlay-hooks t))
               (setq snippet
                     (yas--snippet-create content expand-env start (point)))
               ;; (tvd (str snippet))
               )

             ;; Stacked-expansion: This checks for stacked expansion, save the
             ;; `yas--previous-active-field' and advance its boundary.
             (let ((existing-field (and yas--active-field-overlay
                                        (overlay-buffer yas--active-field-overlay)
                                        (overlay-get yas--active-field-overlay 'yas--field))))
               (when existing-field
                 (setf (yas--snippet-previous-active-field snippet) existing-field)
                 (yas--advance-end-maybe existing-field (overlay-end yas--active-field-overlay))))

             ;; Exit the snippet immediately if no fields.
             (unless (yas--snippet-fields snippet)
               (yas-exit-snippet snippet))

             ;; Now, schedule a move to the first field.
             (let ((first-field (car (yas--snippet-fields snippet))))
               (when first-field
                 (sit-for 0) ;; fix issue 125
                 (yas--letenv (yas--snippet-expand-env snippet)
                   (yas--move-to-field snippet first-field))
                 (when (and (eq (yas--field-number first-field) 0)
                            (> (length (yas--field-text-for-display
                                        first-field))
                               0))
                   ;; Keep region for ${0:exit text}.
                   (setq deactivate-mark nil))))
             (yas--message 4 "snippet %d expanded." (yas--snippet-id snippet))
             t)))))

(defun pen-yas-preview-snippet-under-cursor ()
  "Preview the snippet under the cursor"
  (interactive)
  (apply
   (lambda (template) (yas--visit-snippet-file-1 template))
   (button-get (button-at (point)) (quote help-args)))
  (other-window 1)
  nil)

(defun pen-select-from-existing-prompt-keys ()
  (interactive)
  (concat
   (pen-sn "sed 's/[^a-z\"-].*//' | uq"
           (fz (pen-sn
                "ci pen-list-all-prompt-keys | sed 's/^\\.//'"
                nil pen-prompts-directory))) ": "))

(defun get-interpreter-for-file (fp)
  (chomp (pen-bp xargs get-interpreter-for-file fp)))

(defun get-interpreter-for-buffer ()
  (if (eq major-mode 'go-mode)
      "///bin/true; exec /usr/bin/env go-interpreter \"$0\" \"$@\""
    (let ((tf (or (if (and (not (eq major-mode 'org-mode))
                           (string-match-p "\.org$" (get-path)))
                      (concat "x\." (get-ext-for-mode)))
                  (if (eq major-mode 'fundamental-mode)
                      "x\.sh")
                  (get-path))))

      (concat "#!" (chomp (pen-bp xargs get-shebang-for-file tf))))))

(defun yas--snippet-parse-create (snippet)
  "Parse a recently inserted snippet template, creating all
necessary fields, mirrors and exit points.

Meant to be called in a narrowed buffer, does various passes"
  (let ((saved-quotes nil)
        (parse-start (point)))
    ;; Avoid major-mode's syntax propertizing function, since we
    ;; change the syntax-table while calling `scan-sexps'.
    (let ((syntax-propertize-function nil))
      (setq yas--dollar-regions nil)  ; Reset the yas--dollar-regions.
      (yas--protect-escapes nil '(?`))  ; Protect just the backquotes.
      (goto-char parse-start)
      (setq saved-quotes (yas--save-backquotes)) ; `expressions`.
      (yas--protect-escapes)            ; Protect escaped characters.
      (goto-char parse-start)
      (yas--indent-parse-create)        ; Parse indent markers: `$>'.
      (goto-char parse-start)
      (yas--field-parse-create snippet) ; Parse fields with {}.
      (goto-char parse-start)
      (yas--simple-fom-create snippet) ; Parse simple mirrors & fields.
      (goto-char parse-start)
      (yas--transform-mirror-parse-create snippet) ; Parse mirror transforms.
      ;; Invalidate any syntax-propertizing done while
      ;; `syntax-propertize-function' was nil.
      (syntax-ppss-flush-cache parse-start))
    ;; Set "next" links of fields & mirrors.
    (yas--calculate-adjacencies snippet)
    (yas--save-restriction-and-widen    ; Delete $-constructs.
      (yas--delete-regions yas--dollar-regions))
    ;; Make sure to do this insertion *after* deleting the dollar
    ;; regions, otherwise we invalidate the calculated positions of
    ;; all the fields following $0.
    (let ((exit (yas--snippet-exit snippet)))
      (goto-char (if exit (yas--exit-marker exit) (point-max))))
    (when (eq yas-wrap-around-region 'cua)
      (setq yas-wrap-around-region ?0))
    (cond ((and yas-wrap-around-region yas-selected-text)
           (insert yas-selected-text))
          ((and (characterp yas-wrap-around-region)
                (get-register yas-wrap-around-region))
           (insert (prog1 (get-register yas-wrap-around-region)
                     (set-register yas-wrap-around-region nil)))))
    (yas--restore-backquotes saved-quotes)  ; Restore `expression` values.
    (goto-char parse-start)
    (yas--restore-escapes)        ; Restore escapes.
    (yas--update-mirrors snippet) ; Update mirrors for the first time.
    (goto-char parse-start)))

(defun yas-insert-snippet-around-advice (proc &rest args)
  (yas-minor-mode 1)
  (let ((res (apply proc args)))
    res))
(advice-add 'yas-insert-snippet :around #'yas-insert-snippet-around-advice)

(define-key help-mode-map (kbd "C-h") 'pen-yas-preview-snippet-under-cursor)
(define-key yas-minor-mode-map (kbd "C-c") nil)
(define-key yas-minor-mode-map (kbd "TAB") nil)
(define-key global-map (kbd "M-5") 'company-yasnippet)

(defun yas-reload-all-around-advice (proc &rest args)
  (message "Reloading snippets...")
  (let ((res (apply proc args)))
    (message "Finished reloading snippets")
    res))
(advice-add 'yas-reload-all :around #'yas-reload-all-around-advice)
;; (advice-remove 'yas-reload-all #'yas-reload-all-around-advice)

;; Modified this to not close snippets buffers
;; with risk of there being potential errors in the
;; snippet buffer.
(defun yas-reload-all (&optional no-jit interactive)
  "Reload all snippets and rebuild the YASnippet menu.

When NO-JIT is non-nil force immediate reload of all known
snippets under `yas-snippet-dirs', otherwise use just-in-time
loading.

When called interactively, use just-in-time loading when given a
prefix argument."
  (interactive (list (not current-prefix-arg) t))
  (catch 'abort
    (let ((errors)
          (snippet-editing-buffers
           (cl-remove-if-not (lambda (buffer)
                               (with-current-buffer buffer
                                 yas--editing-template))
                             (buffer-list))))
      ;; Warn if there are buffers visiting snippets, since reloading will break
      ;; any on-line editing of those buffers.
      ;;
      (when snippet-editing-buffers
        (mapc #'(lambda (buffer)
                  (with-current-buffer buffer
                    (kill-local-variable 'yas--editing-template)))
              (buffer-list)))

      ;; Empty all snippet tables and parenting info
      ;;
      (setq yas--tables (make-hash-table))
      (setq yas--parents (make-hash-table))

      ;; Before killing `yas--menu-table' use its keys to cleanup the
      ;; mode menu parts of `yas--minor-mode-menu' (thus also cleaning
      ;; up `yas-minor-mode-map', which points to it)
      ;;
      (maphash #'(lambda (menu-symbol _keymap)
                   (define-key yas--minor-mode-menu (vector menu-symbol) nil))
               yas--menu-table)
      ;; Now empty `yas--menu-table' as well
      (setq yas--menu-table (make-hash-table))

      ;; Cancel all pending 'yas--scheduled-jit-loads'
      ;;
      (setq yas--scheduled-jit-loads (make-hash-table))

      ;; Reload the directories listed in `yas-snippet-dirs' or prompt
      ;; the user to select one.
      ;;
      (setq errors (yas--load-snippet-dirs no-jit))
      ;; Reload the direct keybindings
      ;;
      (yas-direct-keymaps-reload)

      (run-hooks 'yas-after-reload-hook)
      (let ((no-snippets
             (cl-every (lambda (table) (= (hash-table-count table) 0))
                       (list yas--scheduled-jit-loads
                             yas--parents yas--tables))))
        (yas--message (if (or no-snippets errors) 2 3)
                      (if no-jit "Snippets loaded %s."
                        "Prepared just-in-time loading of snippets %s.")
                      (cond (errors
                             "with some errors.  Check *Messages*")
                            (no-snippets
                             "(but no snippets found)")
                            (t
                             "successfully")))))))

(defun org-current-level-bullets (&optional offset)
  (setq offset (or offset 0))
  (let ((n-stars
         (max (+ (or (org-current-level)
                     0)
                 offset)
              0)))
    (make-string n-stars
                 ?\*)))

(defun yas-describe-tables (&optional with-nonactive)
  "Display snippets for each table."
  (interactive "P")
  (let ((original-buffer (current-buffer))
        (tables (yas--get-snippet-tables)))
   (with-current-buffer (get-buffer-create "*YASnippet Tables*")
     (let ((inhibit-read-only t))
       (when with-nonactive
         (maphash #'(lambda (_k v)
                      (cl-pushnew v tables))
                  yas--tables))
       (erase-buffer)
       (insert "YASnippet tables:\n")
       (dolist (table tables)
         (yas--describe-pretty-table table original-buffer))
       (yas--create-snippet-xrefs))
     (help-mode)
     (goto-char 1)

     ;; This is needed because display-buffer returns a window
     (let ((buf (current-buffer)))
       (display-buffer (current-buffer))
       buf))))

(defun yas-get-first-populated-snippets-dir ()
  (-reduce (lambda (dira dirb)
             (if (f-files dira)
                 dira
               dirb))
           yas/root-directory))

(defun yas-describe-tables-around-advice (proc &rest args)
  (let ((buf (apply proc args)))
    (with-current-buffer buf
      (setq default-directory (yas-get-first-populated-snippets-dir)))
    buf))
(advice-add 'yas-describe-tables :around #'yas-describe-tables-around-advice)
;; (advice-remove 'yas-describe-tables #'yas-describe-tables-around-advice)

(provide 'pen-yasnippet)
