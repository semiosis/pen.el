(require 'wordnut)
(require 'org)
(require 'org-macs)
(require 'org-goto)
(require 'org-table)
(ignore-errors (require 'org-remark))
(require 'evil-org)
(load-library "find-lisp")
;; https://writequit.org/articles/emacs-org-mode-generate-ids.html#automating-id-creation
(require 'org-id)
(require 'org-clock)
(advice-add 'org-clocking-p :around #'ignore-errors-around-advice)
(require 'org-habit)
(require 'org-translate)
(require 'org-link-minor-mode)
(require 'org-parser)
(require 'org-sql)
(require 'org-ql)
(require 'org-wc)
(require 'pen-org-habit)
;; I need to be ensuring that I have the package
(ignore-errors
  (require 'org-download)
  ;; Have a "pen-require" which doesn't stop loading if it's not there
  (require 'org-transclusion))
;; There appears to be an issue with helm-org-ql currently
;; TODO Fix it
;; (require 'helm-org-ql)

(setq org-use-sub-superscripts '{})
(setq org-export-with-sub-superscripts '{})

;; https://emacs.stackexchange.com/questions/49038/how-can-i-get-superscripts-at-the-beginning-of-a-line-in-org-mode
(add-to-list 'org-entities-user
      '("zwsp"
      "\\hspace{0pt}"       ; latex
      nil             ; not in math-mode
      "&#8203;"           ; html
      ""              ; ascii
      nil                 ; latin1 not sure what to put here
      "​"             ; utf-8
      ))

(defun org-link-minor-mode-maybe (arg)
  (interactive)
  (if (not (derived-mode-p 'vimhelp-mode))
      (org-link-minor-mode arg)))

(setq org-export-with-broken-links t)

(define-key org-link-minor-mode-map (kbd "C-c C-o") 'org-open-at-point)

;; https://github.com/suvayu/.emacs.d/blob/master/lisp/nifty.el
;; recursively find .org files in provided directory
;; modified from an Emacs Lisp Intro example
(defun sa-find-org-file-recursively (&optional directory filext)
  "Return .org and .org_archive files recursively from DIRECTORY.
If FILEXT is provided, return files with extension FILEXT instead."
  (interactive "DDirectory: ")
  (let* (org-file-list
	     (case-fold-search t)	      ; filesystems are case sensitive
	     (file-name-regex "^[^.#].*") ; exclude dot, autosave, and backup files
	     (filext (or filext "org$\\\|org_archive"))
	     (fileregex (format "%s\\.\\(%s$\\)" file-name-regex filext))
	     (cur-dir-list (directory-files directory t file-name-regex)))
    ;; loop over directory listing
    (dolist (file-or-dir cur-dir-list org-file-list) ; returns org-file-list
      (cond
       ((file-regular-p file-or-dir)         ; regular files
	    (if (string-match fileregex file-or-dir) ; org files
	        (add-to-list 'org-file-list file-or-dir)))
       ((file-directory-p file-or-dir)
	    (dolist (org-file (sa-find-org-file-recursively file-or-dir filext)
			              org-file-list) ; add files found to result
	      (add-to-list 'org-file-list org-file)))))))

;; nadvice - proc is the original function, passed in. do not modify
;; nadvice - proc is the original function, passed in. do not modify
(defun org-open-at-point-around-advice (proc &rest args)
  (try
   (let ((res (apply proc args)))
     res)
   (let ((url (sor (sh/xurls (current-line-string)))))
     (if url
         (cond
          ((string-match-p "^file://" url) (find-file (pen-cl-sn "sed 's=^file://=='" :stdin url :chomp t)))
          (t (eww url)))))
   (error "Nothing found here")))
(advice-add 'org-open-at-point :around #'org-open-at-point-around-advice)
(advice-remove 'org-open-at-point #'org-open-at-point-around-advice)

;; Disable indentation
(setq org-adapt-indentation nil)

(setq org-blank-before-new-entry '((heading . t) (plain-list-item . t)))
(setq org-todo-keywords
      '((sequence "TODO" "|" "DONE" "INCOMPLETE" "DISCARD" "FAILED"
                  "IDEA")))

(defvar docsdir (f-join penconfdir "documents"))
(if (not (f-directory-p docsdir))
    (f-mkdir docsdir))

(defvar agendadir (f-join penconfdir "documents/agenda"))
(if (not (f-directory-p agendadir))
    (f-mkdir agendadir))

(defun org-agenda-refresh ()
  (interactive)
  (setq org-agenda-files
        (append
         ;; (find-lisp-find-files agendadir "\.org$")
         (sa-find-org-file-recursively agendadir "org")
         ;; (sa-find-org-file-recursively some-other-dir "org")
         ))
  (ignore-errors (org-agenda-redo)))

(org-agenda-refresh)

(add-hook 'org-mode-hook (lambda () (modify-syntax-entry (string-to-char "\u25bc") "w"))) ; Down arrow for collapsed drawer.

; Speed up org-mode
; Reduce the number of Org agenda files to avoid slowdowns due to hard drive accesses.
; Reduce the number of ‘DONE’ and archived headlines so agenda operations that skip over these can finish faster.
; Do not dim blocked tasks:
(setq org-agenda-dim-blocked-tasks nil)
; Stop preparing agenda buffers on startup:
(setq org-agenda-inhibit-startup nil)
; Disable tag inheritance for agendas:
(setq org-agenda-use-tag-inheritance nil)

(setq org-cycle-separator-lines 0)

(setq org-link-file-path-type 'absolute)
(setq org-startup-indented t)
(setq org-hide-leading-stars t)         ; This uses the face 'org-hide' behind the scenes. Therefore, it wont hide in vt100
(setq org-odd-level-only nil)
(setq org-insert-heading-respect-content nil)
(setq org-M-RET-may-split-line '((item) (default . t)))
(setq org-special-ctrl-a/e t)
(setq org-return-follows-link nil)

(setq org-use-speed-commands t)
(setq org-speed-commands-user
      '(("x" . org-cut-subtree)
        ("n" . (org-speed-move-safe 'org-next-visible-heading))
        ("p" . (org-speed-move-safe 'org-previous-visible-heading))
        ("j" . (org-speed-move-safe 'org-forward-heading-same-level))
        ("k" . (org-speed-move-safe 'org-backward-heading-same-level))
        ;; ("g"             . org-goto)
        ("g" . counsel-outline)
        ("o" . counsel-outline)
        ;; ("G" . (org-refile t))
        ))

(setq org-startup-align-all-tables nil)
(setq org-log-into-drawer nil)
(setq org-tags-column 1)
(setq org-ellipsis " \u25bc" )
;; (setq org-speed-commands-user nil)
(setq org-blank-before-new-entry '((heading . nil) (plain-list-item . nil)))
(setq org-completion-use-ido t)
(setq org-indent-mode -1)               ; it's ugly with indent-mode disabled. But adding extra stars in vt100 is unacceptable
(setq org-startup-indented nil) ;; this prevents spacemacs from turning on indent mode automatically
;; (setq org-indent-mode t) ;; this looks nice but is annoying in vt100 ;; this added extra stars to the start
;; and needs an annoying redraw
(setq org-startup-truncated nil)
;; (setq org-startup-truncated t) ;; I think i want this ; this isn't truncating long lines so disable it
(setq auto-fill-mode -1)
;; (setq-default fill-column 99999)
;; (setq fill-column 99999)
(global-auto-revert-mode t)
(prefer-coding-system 'utf-8)
;(cua-mode t) ;; keep the cut and paste shortcut keys people are used to.
(cua-mode nil) ;; keep the cut and paste shortcut keys people are used to.
(setq cua-auto-tabify-rectangles nil) ;; Don't tabify after rectangle commands
(transient-mark-mode nil)               ;; No region when it is not highlighted
(setq cua-keep-region-after-copy t)

;; python
(setq-default indent-tabs-mode nil)    ; use only spaces and no tabs
(setq default-tab-width 4)

;; i like pageup page down for buffer changes.
(global-set-key [(control next)] 'next-buffer)
(global-set-key [(control prior)] 'previous-buffer)

;; Add copy a whole line to clipboard to Emacs, bound to meta-c.
(defun quick-copy-line ()
  "Copy the whole line that point is on and move to the beginning of the next line.
    Consecutive calls to this command append each line to the
    kill-ring."
  (interactive)
  (let ((beg (line-beginning-position 1))
        (end (line-beginning-position 2)))
    (if (eq last-command 'quick-copy-line)
        (kill-append (buffer-substring beg end) (< end beg))
      (kill-new (buffer-substring beg end))))
  (beginning-of-line 2)
  (message "Line appended to kill-ring."))

;; Add inserting current date time.
(defun pen-insert-date (prefix)
    "Insert the current date. With prefix-argument, use ISO format. With
   two prefix arguments, write out the day and month name."
    (interactive "P")
    (let ((format (cond
                   ((not prefix) "%Y-%m-%d %H:%M")
                   ((equal prefix '(4)) "%Y-%m-%d")
                   ((equal prefix '(16)) "%A, %d. %B %Y")))
          )
      (insert (format-time-string format))))

(defun output-up-heading-top (arg)
  "Goes to the top-level heading"
  (interactive "p")
  ;; (kbd "M-1 0 0 M-a")
  (dotimes (interactive 100)
    (outline-up-heading arg)))

(advice-add 'output-up-heading-top :around #'ignore-errors-around-advice)

                                        ; HIGHLIGHT LATEX TEXT IN ORG MODE
(setq org-highlight-latex-and-related '(latex))

(require 'ox-latex)

;; Also needs to be updated here
;; [[sps:v +/"pdflatex-bookify" "$EMACSD/pen.el/scripts/org2pdf"]]
(add-to-list 'org-latex-compilers "pdflatex-bookify")
(add-to-list 'org-latex-compilers "pdflatex-cvify")

(setq org-latex-pdf-process
      '("%latex -interaction nonstopmode -output-directory %o %f"
        ;; "%latex -interaction nonstopmode -output-directory %o %f"
        ;; "%latex -interaction nonstopmode -output-directory %o %f"
        ))

(setq org-latex-default-packages-alist (cons '("mathletters" "ucs" nil) org-latex-default-packages-alist))
(setq org-latex-inputenc-alist '(("utf8" . "utf8x")))
;; https://emacs.stackexchange.com/questions/20062/exporting-unicode-characters-to-pdf-using-latex-from-org-mode

(use-package org-table
  :defer t
  :config
  (progn

    (defun org-table-mark-field ()
      "Mark the current table field."
      (interactive)
      ;; Do not try to jump to the beginning of field if the point is already there
      (when (not (looking-back "|[[:blank:]]?"))
        (org-table-beginning-of-field 1))
      (set-mark-command nil)
      (org-table-end-of-field 1))

    (defhydra hydra-org-table-mark-field
      (:body-pre (org-table-mark-field)
                 :color red
                 :hint nil)
      "
  ^^      _k_     ^^
 _h_  selection  _l_
  ^^      _j_     ^^
"
      ("x" exchange-point-and-mark "exchange point/mark")
      ("l" (lambda (arg)
             (interactive "p")
             (when (eq 1 arg)
               (setq arg 2))
             (org-table-end-of-field arg)))
      ("h" (lambda (arg)
             (interactive "p")
             (when (eq 1 arg)
               (setq arg 2))
             (org-table-beginning-of-field arg)))
      ("j" next-line)
      ("k" previous-line)
      ("q" nil "cancel" :color blue))

    (bind-keys
     :map org-mode-map
     :filter (org-at-table-p)
     ("M-r" . hydra-org-table-mark-field/body))))

(defadvice org-end-of-line (around pen-org-eol-around activate)
  (interactive)

  (let ((visual-line-mode -1))
    (if (interactive-p)
	(call-interactively (ad-get-orig-definition 'org-end-of-line))
      ad-do-it)))

(setq org-yank-folded-subtrees nil)
(setq org-yank-adjusted-subtrees t)

(define-key org-mode-map (kbd "M-J") 'evil-join)

(when (executable-find "iceweasel") (add-to-list 'org-file-apps '("\\.x?html\\'" . "iceweasel %s")))
(remove-from-list 'org-file-apps '("\\.pdf\\'" . default))

(defadvice org-babel-do-load-languages (around org-babel-do-load-languages-around activate)
  (setq org-babel-load-languages (delq (assoc 'sh org-babel-load-languages) org-babel-load-languages))
  ad-do-it)

;; prevent org mode from automatically executing babel blocks. hopefully this also prevents blocks from being executed when clicking on the block
(setq org-export-babel-evaluate nil)

;; This is important to let org-mode highlight code blocks
(setq org-src-fontify-natively t)

;; This is for the "j" menu
(defconst org-goto-help
  "Browse buffer copy, to find location or copy text.%s
Start typing to search.
\[C-m]           jump to location
\[C-g]           quit and return to previous location
\[PgUp]/[PgDown] up and down page
\[Up]/[Down]     next/prev headline
\[C-i]           cycle visibility
\[/]             org-occur")

(defun pen-org-publish-current-file ()
  (interactive)

  (pen-ns "Don't forget to add these under the headings: :PROPERTIES: \n :CUSTOM_ID: pen-headline-2 \n :END:")
  ;; (xc ":PROPERTIES: \n :CUSTOM_ID: pen-headline-2 \n :END:")

  ;; :PROPERTIES:
  ;; :CUSTOM_ID: server-config-yaml
  ;; :END:

  ;; Dont use this. I need to set up projects for this
  ;; (org-publish-current-file)

  (let ((htmlfn
         (replace-regexp-in-string "\\(.*\\)\\.org$" "\\1.html" (buffer-file-name))))

    (call-interactively #'org-html-export-as-html)

    ;; Need a shell script to touch a new file, including making the directories with mkdir -p
    ;; (replace-regexp-in-string "\\(.*\\)\\.org$" "\\1.html" (buffer-file-name))
    (set-visited-file-name htmlfn)
    ;; (save-current-buffer)
    (save-buffer)
    (kill-current-buffer)

    (pen-bl ff-view htmlfn)
    (delete-window))
  ;; Open chrome to this html file
  )

;; This fixes a compatibility with older org
;; Could not run org-edit-special without this
(defun org-get-indentation (&optional line)
  "Get the indentation of the current line, interpreting tabs.
When LINE is given, assume it represents a line and compute its indentation."
  (if line
      (when (string-match "^ *" (org-remove-tabs line))
	(match-end 0))
    (save-excursion
      (beginning-of-line 1)
      (skip-chars-forward " \t")
      (current-column))))

;; This works! The function moved to org-compat
(advice-add 'org-goto--set-map :after '(lambda (&rest args) (define-key org-goto-map (kbd "<next>") nil)))

(defun org-mode-hook-after ()
  (interactive)
  (let ((fp (get-path nil t)))
    (if fp
        (if (s-match "/glossary\.org$" fp)
            (org-global-cycle 1))))
  ;; This broke lsp company completion
  ;; (add-to-list 'company-backends 'company-ispell)
  )

;; (remove-from-list 'company-backends 'company-ispell)

(add-hook 'org-mode-hook 'org-mode-hook-after t)
(add-hook 'org-mode-hook #'company-mode)

(nconc org-modules
       '(
         org-capture
         org-habit
         org-id
         org-protocol
         org-brain
         ))

;; This should not care about ellipsis and go to the end anyway
(defun pen-org-end-of-line (&optional n)
  "If this is a headline, and `org-special-ctrl-a/e' is not nil or
symbol `reversed', ignore tags on the first attempt, and only
move to after the tags when the cursor is already beyond the end
of the headline.

If `org-special-ctrl-a/e' is symbol `reversed' then ignore tags
on the second attempt.

With argument N not nil or 1, move forward N - 1 lines first."
  (interactive "^p")
  (let ((origin (point))
        (special (pcase org-special-ctrl-a/e
                   (`(,_ . ,C-e) C-e) (_ org-special-ctrl-a/e)))
        deactivate-mark)
    ;; First move to a visible line.
    (if (bound-and-true-p visual-line-mode)
        (beginning-of-visual-line n)
      (move-beginning-of-line n))
    (cond
     ;; At a headline, with tags.
     ((and special
           (save-excursion
             (beginning-of-line)
             (let ((case-fold-search nil))
               (looking-at org-complex-heading-regexp)))
           (match-end 5))
      (let ((tags (save-excursion
                    (goto-char (match-beginning 5))
                    (skip-chars-backward " \t")
                    (point))))
        (cond ((eq special 'reversed)
               (if (and (= origin (line-end-position))
                        (eq this-command last-command))
                   (goto-char tags)
                 (end-of-line)))
              (t
               (if (or (< origin tags) (= origin (line-end-position)))
                   (goto-char tags)
                 (end-of-line))))))
     (t (end-of-line)))))

(defun tvipe-org-table-export ()
  (interactive)
  (let ((newfile (org-babel-temp-file "org-table" ".tsv")))
    (org-table-export newfile "orgtbl-to-tsv")
    (pen-sps (concat "vs " (pen-q newfile)))))
(defalias 'tvipe-org-table-export-tsv 'tvipe-org-table-export)

(defun etv-org-table-export ()
  (interactive)
  (let ((newfile (org-babel-temp-file "org-table" ".tsv")))
    (org-table-export newfile "orgtbl-to-tsv")
    (esph (pen-lm (pen-term-nsfa (concat "vs " (pen-q newfile)))))))
(defalias 'etv-org-table-export-tsv 'etv-org-table-export)

(defun fpvd-org-table-export ()
  (interactive)
  (let ((newfile (org-babel-temp-file "org-table" ".tsv")))
    (org-table-export newfile "orgtbl-to-tsv")
    (pen-sps (concat "fpvd " (pen-q newfile)))))

(defun fpvd-org-table-edit ()
  (interactive)
  (let ((newfile (org-babel-temp-file "org-table" ".tsv")))
    (org-table-export newfile "orgtbl-to-tsv")
    (pen-sps (concat "fpvd " (pen-q newfile)) nil nil nil nil t)
    (org-table-select)
    (delete-region (mark) (point))
    (org-table-import newfile nil)
    (org-table-insert-hline)))

(defun fpvd-org-table-edit-async ()
  (interactive)
  (let ((newfile (org-babel-temp-file "org-table" ".tsv"))
        (server (daemonp)))
    (org-table-export newfile "orgtbl-to-tsv")
    (pen-sps (concat "fpvd " (pen-q newfile)) nil nil nil nil t)
    (org-table-select)
    (delete-region (mark) (point))
    (org-table-import newfile nil)
    (org-table-insert-hline)))

;; This advice didn't work - I guess I need to advise org-table-export
;; (advice-add 'fpvd-org-table-export :around #'advise-to-yes)
;; (advice-remove 'fpvd-org-table-export #'advise-to-yes)
;; (advice-add 'fpvd-org-table-export :around #'advice-auto-yes)
;; (advice-remove 'fpvd-org-table-export #'advice-auto-yes)
;; That didn't work either
;; (advice-add 'org-table-export :around #'advise-to-yes)
;; (advice-remove 'org-table-export #'advise-to-yes)

(advice-add 'kill-buffer :around #'advise-to-yes)
;; (advice-add 'fpvd-org-table-export :around #'advise-to-yes)

(defun efpvd-org-table-export ()
  (interactive)
  (let ((newfile (org-babel-temp-file "org-table" ".tsv")))
    (org-table-export newfile "orgtbl-to-tsv")
    (esph (pen-lm (pen-term-nsfa (concat "fpvd " (pen-q newfile)))))))

(defun org-copy-src-block ()
  (interactive)
  (shut-up (xc (org-get-src-block-here))))

(defun org-get-src-block-here ()
  (interactive)
  (org-edit-src-code)
  (mark-whole-buffer)
  (let ((contents (chomp (pen-selected-text))))
    ;; (easy-kill 1)
    (org-edit-src-abort)
    contents))

(defun org-copy-thing-here ()
  (interactive)
  (if (or (org-in-src-block-p)
          (org-in-block-p '("src" "example" "verbatim" "clocktable" "example")))
      (org-copy-src-block)
    (self-insert-command 1)))

(pen-alist-setcdr 'org-link-frame-setup 'file 'find-file)

(defun pen-org-list-top-level-headings ()
  (ignore-errors (mapcar 'str (mapcar 'car (org-imenu-get-tree)))))

(defun pen-org-select-heading (name)
  (interactive (list (fz (pen-org-list-top-level-headings))))
  (let* ((lambda (-filter (lambda (e) (string-equal name (car e))) (org-imenu-get-tree)))
         (sel (if (> 0 (length l))
                  ;; I need an fz that lets me pick by a different thing
                  ;; (fz l)
                  (car l)
                (car l))))
    (setq sel (car sel))
    (if (sor sel)
        (goto-char (get-text-property 0 'org-imenu-marker sel)))))

(advice-remove 'org-clock-kill-emacs-query #'ignore-errors-around-advice)

(defun in-comment-p ()
  (eq 'font-lock-comment-face
      (pen-face-at-point)))

;; This broke org. Why did I have it here? Did I make changes?
;; It was badly formatted when I copied it too.
;; I added eww-cached
(defun org-activate-links--text-properties (limit)
  "Add link properties to links.
This includes angle, plain, and bracket links."
  (catch :exit
    (while (re-search-forward org-link-any-re limit t)
      (let* ((start (match-beginning 0))
             (end (match-end 0))
             (visible-start (or (match-beginning 3) (match-beginning 2)))
             (visible-end (or (match-end 3) (match-end 2)))
             (style (cond ((eq ?< (char-after start)) 'angle)
                          ((eq ?\[ (char-after (1+ start))) 'bracket)
                          (t 'plain))))
        (when (and (memq style org-highlight-links)
                   ;; Do not span over paragraph boundaries.
                   (not (string-match-p org-element-paragraph-separate
                                        (match-string 0)))

                   ;; Nice, now org-links will only show in prog mode if it's inside a comment
                   (or
                    (and (major-mode-p 'prog-mode)
                         (in-comment-p))
                    (not (major-mode-p 'prog-mode)))

                   ;; Do not confuse plain links with tags.
                   (not (and (eq style 'plain)
                             (let ((face (get-text-property
                                          (max (1- start) (point-min)) 'face)))
                               (if (consp face) (memq 'org-tag face)
                                 (eq 'org-tag face))))))
          (let* ((link-object (save-excursion
                                (goto-char start)
                                (save-match-data (org-element-link-parser))))
                 (link (org-element-property :raw-link link-object))
                 (type (org-element-property :type link-object))
                 (path (org-element-property :path link-object))
                 (face-property (pcase (org-link-get-parameter type :face)
                                  ((and (pred functionp) face) (funcall face path))
                                  ((and (pred facep) face) face)
                                  ((and (pred consp) face) face) ;anonymous
                                  ;; (_ 'org-link)
                                  (_
                                   'org-link
                                   ;; (if (lg-url-cache-exists link)
                                   ;;     'eww-cached
                                   ;;   'org-link)
                                   )))
                 (properties            ;for link's visible part
                  (list 'mouse-face (or (org-link-get-parameter type :mouse-face)
                                        'highlight)
                        'keymap (or (org-link-get-parameter type :keymap)
                                    org-mouse-map)
                        'help-echo (pcase (org-link-get-parameter type :help-echo)
                                     ((and (pred stringp) echo) echo)
                                     ((and (pred functionp) echo) echo)
                                     (_ (concat "LINK: " link)))
                        'htmlize-link (pcase (org-link-get-parameter type
                                                                     :htmlize-link)
                                        ((and (pred functionp) f) (funcall f))
                                        (_ `(:uri ,link)))
                        'font-lock-multiline t)))
            (org-remove-flyspell-overlays-in start end)
            (org-rear-nonsticky-at end)
            (if (not (eq 'bracket style))
                (progn
                  (add-face-text-property start end face-property)
                  (add-text-properties start end properties))
              ;; Initialize folding when used outside org-mode.
              (unless (or (derived-mode-p 'org-mode)
                          (and (org-fold-folding-spec-p 'org-link-description)
                               (org-fold-folding-spec-p 'org-link)))
                (org-fold-initialize (or (and (stringp org-ellipsis) (not (equal "" org-ellipsis)) org-ellipsis)
                                         "...")))
              ;; Handle invisible parts in bracket links.
              (let ((spec (or (org-link-get-parameter type :display)
                              'org-link)))
                (unless (org-fold-folding-spec-p spec)
                  (org-fold-add-folding-spec spec
                                             (cdr org-link--link-folding-spec)
                                             nil
                                             'append)
                  (org-fold-core-set-folding-spec-property spec :visible t))
                (org-fold-region start end nil 'org-link)
                (org-fold-region start end nil 'org-link-description)
                ;; We are folding the whole emphasized text with SPEC
                ;; first.  It makes everything invisible (or whatever
                ;; the user wants).
                (org-fold-region start end t spec)
                ;; The visible part of the text is folded using
                ;; 'org-link-description, which is forcing this part of
                ;; the text to be visible.
                (org-fold-region visible-start visible-end t 'org-link-description)
                (add-text-properties start end properties)
                (add-face-text-property start end face-property)
                (org-rear-nonsticky-at visible-start)
                (org-rear-nonsticky-at visible-end)))
            (let ((f (org-link-get-parameter type :activate-func)))
              (when (functionp f)
                (funcall f start end path (eq style 'bracket))))
            (throw :exit t)))))         ;signal success
    nil))


(define-key org-agenda-mode-map (kbd "r") 'org-agenda-refresh)
(define-key org-mode-map (kbd "M-{") nil) ; remove old binding
(define-key org-mode-map (kbd "M-p") 'org-backward-element)
(define-key org-mode-map (kbd "M-}") nil) ; remove old binding
(define-key org-mode-map (kbd "M-n") 'org-forward-element)
(define-key org-mode-map (kbd "M-q M-n") #'org-insert-heading-after-current)
(define-key org-mode-map (kbd "M-q M-o") #'org-insert-heading-after-current)
(define-key org-mode-map (kbd "C-M-a") #'output-up-heading-top)
(define-key org-mode-map (kbd "M-a") #'outline-up-heading)
(define-key org-mode-map (kbd "M-p") #'org-backward-heading-same-level)
(define-key org-mode-map (kbd "M-n") #'org-forward-heading-same-level)
(define-key org-mode-map (kbd "M-e") #'org-next-visible-heading)
(define-key org-mode-map (kbd "M-E") #'org-previous-visible-heading)
(define-key org-mode-map (kbd "M-9") 'handle-docs)
(define-key org-mode-map (kbd "M-8") nil)
(define-key org-mode-map (kbd "C-c M-p") #'pen-org-publish-current-file)
(define-key org-mode-map "\C-e" 'pen-org-end-of-line)
(define-key org-mode-map (kbd "M-P") 'handle-preverr)
(define-key org-mode-map (kbd "M-N") 'handle-nexterr)
(define-key org-mode-map (kbd "M-l M-j M-w") 'handle-spellcorrect)
(define-key org-mode-map (kbd "M-RET") 'org-meta-return)
(define-key org-mode-map (kbd "M-c") 'org-copy-thing-here)
(define-key org-mode-map (kbd "M-c") 'nil)
(define-key org-mode-map (kbd "M-*") 'pen-evil-star-maybe)

;; I'm not a fan of polymode. It also breaks <pre> blocks in eww
(require 'poly-org)
(remove-from-list 'auto-mode-alist '("\\.org\\'" . poly-org-mode))
;; But something elsewhere seems to be loading it.
;; Therefore I have to manually disable it after it has loaded.

;; This makes the org-man message go away
(advice-add 'org-link-minor-mode :around #'shut-up-around-advice)


;; nadvice - proc is the original function, passed in. do not modify
(defun org-agenda-around-advice (proc &rest args)
  (org-agenda-refresh)
  (let ((res (apply proc args)))
    res))
(advice-add 'org-agenda :around #'org-agenda-around-advice)
;; (advice-remove 'org-agenda #'org-agenda-around-advice)

;; org-todo
;; org-auto-repeat-maybe
(defun org-entry-put (pom property value)
  "Set PROPERTY to VALUE for entry at point-or-marker POM.

If the value is nil, it is converted to the empty string.  If it
is not a string, an error is raised.  Also raise an error on
invalid property names.

PROPERTY can be any regular property (see
d`org-special-properties').  It can also be \"TODO\",
\"PRIORITY\", \"SCHEDULED\" and \"DEADLINE\".

For the last two properties, VALUE may have any of the special
values \"earlier\" and \"later\".  The function then increases or
decreases scheduled or deadline date by one day."
  (cond ((null value) (setq value ""))
        ((not (stringp value)) (error "Properties values should be strings"))
        ((not (org--valid-property-p property))
         (user-error "Invalid property name: \"%s\"" property)))
  (org-no-read-only
   (org-with-point-at pom
     (if (or (not (featurep 'org-inlinetask)) (org-inlinetask-in-task-p))
         (org-back-to-heading-or-point-min t)
       (org-with-limited-levels (org-back-to-heading-or-point-min t)))
     (let ((beg (point)))
       (cond
        ((equal property "TODO")
         (cond ((not (org-string-nw-p value)) (setq value 'none))
               ((not (member value org-todo-keywords-1))
                (user-error "\"%s\" is not a valid TODO state" value)))
         (org-todo value)
         (org-align-tags))
        ((equal property "PRIORITY")
         (org-priority (if (org-string-nw-p value) (string-to-char value) ?\s))
         (org-align-tags))
        ((equal property "SCHEDULED")
         (forward-line)
         (if (and (looking-at-p org-planning-line-re)
                  (re-search-forward
                   org-scheduled-time-regexp (line-end-position) t))
             (cond ((string= value "earlier") (org-timestamp-change -1 'day))
                   ((string= value "later") (org-timestamp-change 1 'day))
                   ((string= value "") (org-schedule '(4)))
                   (t (org-schedule nil value)))
           (if (member value '("earlier" "later" ""))
               (call-interactively #'org-schedule)
             (org-schedule nil value))))
        ((equal property "DEADLINE")
         (forward-line)
         (if (and (looking-at-p org-planning-line-re)
                  (re-search-forward
                   org-deadline-time-regexp (line-end-position) t))
             (cond ((string= value "earlier") (org-timestamp-change -1 'day))
                   ((string= value "later") (org-timestamp-change 1 'day))
                   ((string= value "") (org-deadline '(4)))
                   (t (org-deadline nil value)))
           (if (member value '("earlier" "later" ""))
               (call-interactively #'org-deadline)
             (org-deadline nil value))))
        ((member property org-special-properties)
         (error "The %s property cannot be set with `org-entry-put'" property))
        (t
         (org-fold-core-ignore-modifications
           (let* ((range (org-get-property-block beg 'force))
                  (end (cdr range))
                  (case-fold-search t))
             (goto-char (car range))
             (if (re-search-forward (org-re-property property nil t) end t)
                 (progn
                   ;; I fixed a bug here.
                   ;; The match was changing, and the match-beginnging
                   ;; and match-end were no longer correct.
                   ;; But placing the let here seems to have  fixed it.
                   (let ((b (match-beginning 0))
                         (e (match-end 0)))
                     (delete-region b e)
                     (goto-char b)))
               (goto-char end)
               (insert-and-inherit "\n")
               (backward-char))
             (insert-and-inherit ":" property ":")
             (when value (insert-and-inherit " " value))
             (org-indent-line))))))
     (run-hook-with-args 'org-property-changed-functions property value))))

(defun sort-string-lessp (i j)
  "[internal] String comparator."
  (cond
   ((string= i j) 0)
   ((string< i j) -1)
   (t 1)))

(defun pen-org-add-tag ()
  (interactive)
  (let* ((tags (mapcar
                (lambda (s) (s-replace "_" " " s))
                (mapcar 'str (org-get-tags))))
         (all_agenda_tags (mapcar
                           (lambda (s) (s-replace "_" " " s))
                           (org-agenda-list-tags)))
         (sel (fz all_agenda_tags nil nil "Add tag:"))
         ;; (e (etv sel))
         (tags (-uniq (-sort 'sort-string-lessp (append tags (list sel))))))
    (if (sor sel)
        (org-set-tags
         (mapcar
          (lambda (s) (s-replace " " "_" s))
          tags)))))

;; Remember these
(setq org-speed-commands
      '(("Outline Navigation")
        ("n" org-speed-move-safe 'org-next-visible-heading)
        ("p" org-speed-move-safe 'org-previous-visible-heading)
        ("f" org-speed-move-safe 'org-forward-heading-same-level)
        ("b" org-speed-move-safe 'org-backward-heading-same-level)
        ("F" . org-next-block)
        ("B" . org-previous-block)
        ("u" org-speed-move-safe 'outline-up-heading)
        ("j" . org-goto)
        ("g" org-refile
         '(4))
        ("Outline Visibility")
        ("c" . org-cycle)
        ("C" . org-shifttab)
        (" " . org-display-outline-path)
        ("s" . org-toggle-narrow-to-subtree)
        ("k" . org-cut-subtree)
        ("=" . org-columns)
        ("Outline Structure Editing")
        ("U" . org-metaup)
        ("D" . org-metadown)
        ("r" . org-metaright)
        ("l" . org-metaleft)
        ("R" . org-shiftmetaright)
        ("L" . org-shiftmetaleft)
        ("i" progn
         (forward-char 1)
         (call-interactively 'org-insert-heading-respect-content))
        ("^" . org-sort)
        ("w" . org-refile)
        ("a" . org-archive-subtree-default-with-confirmation)
        ("@" . org-mark-subtree)
        ("#" . org-toggle-comment)
        ("Clock Commands")
        ("I" . org-clock-in)
        ("O" . org-clock-out)
        ("Meta Data Editing")
        ("t" . org-todo)
        ("," org-priority)
        ("0" org-priority 32)
        ("1" org-priority 65)
        ("2" org-priority 66)
        ("3" org-priority 67)
        (":" . org-set-tags-command)
        ("T" . pen-org-add-tag)
        ("e" . org-set-effort)
        ("E" . org-inc-effort)
        ("W" lambda
         (m)
         (interactive "sMinutes before warning: ")
         (org-entry-put
          (point)
          "APPT_WARNTIME" m))
        ("Agenda Views etc")
        ("v" . org-agenda)
        ("/" . org-sparse-tree)
        ("Misc")
        ("o" . org-open-at-point)
        ("?" . org-speed-command-help)
        ("<" org-agenda-set-restriction-lock 'subtree)
        (">" org-agenda-remove-restriction-lock)))

(defun org-toggle-link-display ()
  "Toggle the literal or descriptive display of links."
  (interactive)
  (if org-descriptive-links
      (progn (org-remove-from-invisibility-spec '(org-link))
         (org-restart-font-lock)
         (setq org-descriptive-links nil))
    (progn (add-to-invisibility-spec '(org-link))
       (org-restart-font-lock)
       (setq org-descriptive-links t))))

(define-key org-mode-map (kbd "C-c l") 'org-toggle-link-display)
(define-key global-map (kbd "C-c l") 'org-toggle-link-display)

(defun org-get-link ()
  (interactive)
  (shut-up (call-interactively 'org-store-link))
  (with-temp-buffer
    (call-interactively 'org-insert-last-stored-link)
    (chomp (buffer-string))))

(defun org-link-get-address ()
  (interactive)
  (let ((rawlink (plist-get (plist-get (org-element-lineage (org-element-context) '(link) t) 'link) :raw-link)))
    rawlink))

(defun org-link-copy-address ()
  (interactive)
  (let ((rawlink (org-link-get-address)))
    (if rawlink
        (xc rawlink))))

(defun org-copy-link ()
  (interactive)
  (xc (org-get-link)))

(define-key pen-map (kbd "C-c L") 'org-copy-link)

(require 'org-ref)
(require 'org-ref-prettify)

(comment
 (load-library "org-id")

 ;; For speed, open raw - But I can't do this because org-brain needs
 ;; to open them as org-mode
 (defun org-id-find-id-in-file (id file &optional markerp)
   "Return the position of the entry ID in FILE.

If that files does not exist, or if it does not contain this ID,
return nil.

The position is returned as a cons cell (file-name . position).  With
optional argument MARKERP, return the position as a new marker."
   (cond
    ((not file) nil)
    ((not (file-exists-p file)) nil)
    (t
     (let* ((visiting (find-buffer-visiting file))
            ;; For speed, open literally
	        (buffer (or visiting (find-file-noselect file nil t)))
            ;; (buffer (or visiting (find-file-noselect file)))
            )
       (unwind-protect
	       (with-current-buffer buffer
	         (let ((pos (org-find-entry-with-id id)))
	           (cond
	            ((null pos) nil)
	            (markerp (move-marker (make-marker) pos buffer))
	            (t (cons file pos)))))
	     ;; Remove opened buffer in the process.
	     (unless (or visiting markerp) (kill-buffer buffer))))))))

(defun org-back-to-heading (&optional invisible-ok)
  "Go back to beginning of heading."
  (beginning-of-line)
  (or (and (org-at-heading-p (not invisible-ok))
           (not (and (featurep 'org-inlinetask)
                   (fboundp 'org-inlinetask-end-p)
                   (org-inlinetask-end-p))))
      (if (org-element--cache-active-p)
          (let ((heading (org-element-lineage (org-element-at-point)
                                           '(headline inlinetask)
                                           'include-self)))
            (when heading
              (goto-char (org-element-property :begin heading)))
            (while (and (not invisible-ok)
                        heading
                        (org-fold-folded-p))
              (goto-char (org-fold-core-previous-visibility-change))
              (setq heading (org-element-lineage (org-element-at-point)
                                              '(headline inlinetask)
                                              'include-self))
              (when heading
                (goto-char (org-element-property :begin heading))))
            (unless heading
              (progn
                ;; (tv (point))
                ;; (tv (buffer-string))
                (user-error "Before first headline at position %d in buffer %s"
		                    (point) (current-buffer))))
            (point))
        (let (found)
	  (save-excursion
            ;; At inlinetask end.  Move to bol, so that the following
            ;; search goes to the beginning of the inlinetask.
            (when (and (featurep 'org-inlinetask)
                       (fboundp 'org-inlinetask-end-p)
                       (org-inlinetask-end-p))
              (goto-char (line-beginning-position)))
	    (while (not found)
	      (or (re-search-backward (concat "^\\(?:" outline-regexp "\\)")
				                  nil t)
              (progn
                ;; (tv (point))
                ;; (tv (buffer-string))
                (user-error "Before first headline at position %d in buffer %s"
		                    (point) (current-buffer))))
              ;; Skip inlinetask end.
              (if (and (featurep 'org-inlinetask)
                       (fboundp 'org-inlinetask-end-p)
                       (org-inlinetask-end-p))
                  (org-inlinetask-goto-beginning)
	        (setq found (and (or invisible-ok (not (org-fold-folded-p)))
			                 (point))))))
	  (goto-char found)
	  found))))


;; $PEN/ascii-adventures/todo.org
;; https://emacs.stackexchange.com/questions/57967/can-orgmode-be-made-to-open-all-property-drawers-by-default-upon-opening-my-docu
;; https://stackoverflow.com/questions/20033467/setting-a-local-file-variable-in-emacs-org-mode
(defun org+-show-drawers ()
  "Show all property drawers in current buffer."
  (interactive)
  (let ((data (org-element-parse-buffer)))
    (org-element-map
        data
        'property-drawer
      (lambda (drawer)
        (let ((b (org-element-property :begin drawer))
              (e (org-element-property :end drawer)))
          (org-flag-region b e nil 'org-hide-drawer))))))

(put 'org+-show-drawers 'safe-local-eval-function t)

;; I want to temporarily do this
;; %s/^\*\*\*\* /*** /

;; (defun my-org-latex-export-to-pdf (&optional async subtreep visible-only body-only ext-plist)
;;   (org-latex-export-to-pdf
;;    async subtreep visible-only body-only ext-plist))


;; C-c C-x RET org-meta-return
;; C-c C-x D   org-shiftmetadown
;; C-c C-x L   org-shiftmetaleft
;; C-c C-x R   org-shiftmetaright
;; C-c C-x U   org-shiftmetaup
;; C-c C-x l   org-metaleft
;; C-c C-x m   org-meta-return
;; C-c C-x r   org-metaright
;; C-c C-x u   org-metaup

(define-key org-mode-map (kbd "C-c C-x m") 'org-meta-return)

(define-key org-mode-map (kbd "C-c C-x h") 'org-metaleft)
(define-key org-mode-map (kbd "C-c C-x l") 'org-metaright)
(define-key org-mode-map (kbd "C-c C-x k") 'org-metaup)
(define-key org-mode-map (kbd "C-c C-x j") 'org-metadown)

(defun org-table-select (&optional txt)
  "Convert the table at point to a Lisp structure.

The structure will be a list.  Each item is either the symbol `hline'
for a horizontal separator line, or a list of field values as strings.
The table is taken from the parameter TXT, or from the buffer at point."
  (if txt
      (with-temp-buffer
        (insert txt)
        (goto-char (point-min))
        (org-table-to-lisp))
    (goto-char (org-table-begin))
    (let ((table nil))
      (set-mark (point))
      (while (re-search-forward "\\=[ \t]*|" nil t)
	    (let ((row nil))
	      (if (looking-at "-")
		      (push 'hline table)
	        (while (not (progn (skip-chars-forward " \t") (eolp)))
		      (push (buffer-substring
		             (point)
		             (progn (re-search-forward "[ \t]*\\(|\\|$\\)")
			                (match-beginning 0)))
		            row))
	        (push (nreverse row) table)))
	    (forward-line))
      (nreverse table))))

;; This is so I can select, say, URL inside of a markdown file and open it
(defun pen-org-open-at-point (&optional arg)
  (interactive "P")
  (if (selected-p)
      (with-current-buffer (new-buffer-from-string-or-selected)
        (org-open-at-point arg))
    (org-open-at-point arg)))

(comment
  (require 'org-remark)
  
  ;; mx:org-remark-mark-line sets a right margin somehow. I want to learn how to use the RHS margin
  ;; j:org-remark-mark-line
  
  (org-remark-global-tracking-mode 1)

  ;; Optional if you would like to highlight websites via eww-mode
  (with-eval-after-load 'eww
    (org-remark-eww-mode 1))

  ;; Optional if you would like to highlight EPUB books via nov.el
  (with-eval-after-load 'nov
    (org-remark-nov-mode 1))

  ;; Optional if you would like to highlight Info documentation via Info-mode
  (with-eval-after-load 'info
    (org-remark-info-mode 1))

  ;; Key-bind `org-remark-mark' to global-map so that you can call it
  ;; globally before the library is loaded.

  (define-key global-map (kbd "H-k m") #'org-remark-mark)
  (define-key global-map (kbd "H-k l") #'org-remark-mark-line) ; new in v1.3

  (define-key org-remark-mode-map (kbd "H-k o") #'org-remark-open)
  (define-key org-remark-mode-map (kbd "H-k ]") #'org-remark-view-next)
  (define-key org-remark-mode-map (kbd "H-k [") #'org-remark-view-prev)
  (define-key org-remark-mode-map (kbd "H-k r") #'org-remark-remove)
  (define-key org-remark-mode-map (kbd "H-k d") #'org-remark-delete)

  (comment
   (setq org-remark-notes-display-buffer-action
         '((display-buffer-in-side-window)
           (side . left)
           (slot . 1)))
   (setq org-remark-notes-display-buffer-action
         '((display-buffer-same-window))))

  (setq org-remark-notes-display-buffer-action
        '((display-buffer-same-window)))

  ;; The rest of keybidings are done only on loading `org-remark'
  ;; (with-eval-after-load 'org-remark
  ;;   (define-key org-remark-mode-map (kbd "H-k o") #'org-remark-open)
  ;;   (define-key org-remark-mode-map (kbd "H-k ]") #'org-remark-view-next)
  ;;   (define-key org-remark-mode-map (kbd "H-k [") #'org-remark-view-prev)
  ;;   (define-key org-remark-mode-map (kbd "H-k r") #'org-remark-remove)
  ;;   (define-key org-remark-mode-map (kbd "H-k d") #'org-remark-delete))

  (setq org-remark-line-minimum-margin-width
        '3)
  (setq org-remark-line-icon
        '" * ")
  ;; (setq org-remark-line-margin-side
  ;;       'left-margin)
  (setq org-remark-line-margin-side
        'right-margin)
  (setq org-remark-line-heading-title-max-length
        '40)
  (setq org-remark-line-ellipsis
        '"…"))

(define-key org-mode-map (kbd "C-c C-k") nil)

(comment
 ;; Too laggy
 (define-derived-mode org-strippeddown-mode org-mode "OrgStrippedDown"))

;; Not inheriting from org-mode, it is much faster.
(define-derived-mode org-strippeddown-mode outline-mode "OrgStrippedDown"
  "Outline-based notes management and organizer, alias
\"Carsten's outline-mode for keeping track of everything.\"

Org mode develops organizational tasks around a NOTES file which
contains information about projects as plain text.  Org mode is
implemented on top of Outline mode, which is ideal to keep the content
of large files well structured.  It supports ToDo items, deadlines and
time stamps, which magically appear in the diary listing of the Emacs
calendar.  Tables are easily created with a built-in table editor.
Plain text URL-like links connect to websites, emails (VM), Usenet
messages (Gnus), BBDB entries, and any files related to the project.
For printing and sharing of notes, an Org file (or a part of it)
can be exported as a structured ASCII or HTML file.

The following commands are available:

\\{org-mode-map}"
  (setq-local org-mode-loading t)
  (org-load-modules-maybe)
  (when org-agenda-file-menu-enabled
    (org-install-agenda-files-menu))
  (when (and org-link-descriptive
             (eq org-fold-core-style 'overlays))
    (add-to-invisibility-spec '(org-link)))
  (org-fold-initialize (or (and (stringp org-ellipsis) (not (equal "" org-ellipsis)) org-ellipsis)
                           "..."))
  (make-local-variable 'org-link-descriptive)
  (when (eq org-fold-core-style 'overlays) (add-to-invisibility-spec '(org-hide-block . t)))
  (if org-link-descriptive
      (org-fold-core-set-folding-spec-property (car org-link--link-folding-spec) :visible nil)
    (org-fold-core-set-folding-spec-property (car org-link--link-folding-spec) :visible t))
  (setq-local outline-regexp org-outline-regexp)
  (setq-local outline-level 'org-outline-level)
  (when (and (stringp org-ellipsis) (not (equal "" org-ellipsis)))
    (unless org-display-table
      (setq org-display-table (make-display-table)))
    (set-display-table-slot
     org-display-table 4
     (vconcat (mapcar (lambda (c) (make-glyph-code c 'org-ellipsis))
		              org-ellipsis)))
    (setq buffer-display-table org-display-table))
  (org-set-regexps-and-options)
  (org-set-font-lock-defaults)
  (when (and org-tag-faces (not org-tags-special-faces-re))
    ;; tag faces set outside customize.... force initialization.
    (org-set-tag-faces 'org-tag-faces org-tag-faces))
  ;; Calc embedded
  (setq-local calc-embedded-open-mode "# ")
  ;; Modify a few syntax entries
  (modify-syntax-entry ?\" "\"")
  (modify-syntax-entry ?\\ "_")
  (modify-syntax-entry ?~ "_")
  (modify-syntax-entry ?< "(>")
  (modify-syntax-entry ?> ")<")
  (setq-local font-lock-unfontify-region-function 'org-unfontify-region)
  ;; Activate before-change-function
  (setq-local org-table-may-need-update t)
  (add-hook 'before-change-functions 'org-before-change-function nil 'local)
  ;; Check for running clock before killing a buffer
  (add-hook 'kill-buffer-hook 'org-check-running-clock nil 'local)
  ;; Initialize cache.
  (org-element-cache-reset)
  (when (and org-element-cache-persistent
             org-element-use-cache)
    (org-persist-load 'org-element--cache (current-buffer) t))
  ;; Initialize macros templates.
  (org-macro-initialize-templates)
  ;; Initialize radio targets.
  (org-update-radio-target-regexp)
  ;; Indentation.
  (setq-local indent-line-function 'org-indent-line)
  (setq-local indent-region-function 'org-indent-region)
  ;; Filling and auto-filling.
  (org-setup-filling)
  ;; Comments.
  (org-setup-comments-handling)
  ;; Beginning/end of defun
  (setq-local beginning-of-defun-function 'org-backward-element)
  (setq-local end-of-defun-function
	          (lambda ()
		        (if (not (org-at-heading-p))
		            (org-forward-element)
		          (org-forward-element)
		          (forward-char -1))))
  ;; Next error for sparse trees
  (setq-local next-error-function 'org-occur-next-match)
  ;; Make commit log messages from Org documents easier.
  (setq-local add-log-current-defun-function #'org-add-log-current-headline)
  ;; Make sure dependence stuff works reliably, even for users who set it
  ;; too late :-(
  (if org-enforce-todo-dependencies
      (add-hook 'org-blocker-hook
		        'org-block-todo-from-children-or-siblings-or-parent)
    (remove-hook 'org-blocker-hook
		         'org-block-todo-from-children-or-siblings-or-parent))
  (if org-enforce-todo-checkbox-dependencies
      (add-hook 'org-blocker-hook
		        'org-block-todo-from-checkboxes)
    (remove-hook 'org-blocker-hook
		         'org-block-todo-from-checkboxes))

  ;; Align options lines
  (setq-local
   align-mode-rules-list
   '((org-in-buffer-settings
      (regexp . "^[ \t]*#\\+[A-Z_]+:\\(\\s-*\\)\\S-+")
      (modes . '(org-mode)))))

  ;; Setup the pcomplete hooks
  (setq-local pcomplete-command-completion-function #'org-pcomplete-initial)
  (setq-local pcomplete-command-name-function #'org-command-at-point)
  (setq-local pcomplete-default-completion-function #'ignore)
  (setq-local pcomplete-parse-arguments-function #'org-parse-arguments)
  (setq-local pcomplete-termination-string "")
  (add-hook 'completion-at-point-functions
            #'pcomplete-completions-at-point nil t)
  (setq-local buffer-face-mode-face 'org-default)

  ;; If empty file that did not turn on Org mode automatically, make
  ;; it to.
  (when (and org-insert-mode-line-in-empty-file
	         (called-interactively-p 'any)
	         (= (point-min) (point-max)))
    (insert "#    -*- mode: org -*-\n\n"))
  (unless org-inhibit-startup
    (when (or org-startup-align-all-tables org-startup-shrink-all-tables)
      (org-table-map-tables
       (cond ((and org-startup-align-all-tables
		           org-startup-shrink-all-tables)
	          (lambda () (org-table-align) (org-table-shrink)))
	         (org-startup-align-all-tables #'org-table-align)
	         (t #'org-table-shrink))
       t))
    ;; Suppress modification hooks to speed up the startup.
    ;; However, do it only when text properties/overlays, but not
    ;; buffer text are actually modified.  We still need to track text
    ;; modifications to make cache updates work reliably.
    (org-unmodified
     (when org-startup-with-beamer-mode (org-beamer-mode))
     (when org-startup-with-inline-images (org-display-inline-images))
     (when org-startup-with-latex-preview (org-latex-preview '(16)))
     (unless org-inhibit-startup-visibility-stuff (org-cycle-set-startup-visibility))
     (when org-startup-truncated (setq truncate-lines t))
     (when org-startup-numerated (require 'org-num) (org-num-mode 1))
     (when org-startup-indented (require 'org-indent) (org-indent-mode 1))))

  ;; Add a custom keymap for `visual-line-mode' so that activating
  ;; this minor mode does not override Org's keybindings.
  ;; FIXME: Probably `visual-line-mode' should take care of this.
  (let ((oldmap (cdr (assoc 'visual-line-mode minor-mode-map-alist)))
        (newmap (make-sparse-keymap)))
    (set-keymap-parent newmap oldmap)
    (define-key newmap [remap move-beginning-of-line] nil)
    (define-key newmap [remap move-end-of-line] nil)
    (define-key newmap [remap kill-line] nil)
    (make-local-variable 'minor-mode-overriding-map-alist)
    (push `(visual-line-mode . ,newmap) minor-mode-overriding-map-alist))

  ;; Activate `org-table-header-line-mode'
  (when org-table-header-line-p
    (org-table-header-line-mode 1))
  ;; Try to set `org-hide' face correctly.
  (let ((foreground (org-find-invisible-foreground)))
    (when foreground
      (set-face-foreground 'org-hide foreground)))
  ;; Set face extension as requested.
  (org--set-faces-extend '(org-block-begin-line org-block-end-line)
                         org-fontify-whole-block-delimiter-line)
  (org--set-faces-extend org-level-faces org-fontify-whole-heading-line)
  (setq-local org-mode-loading nil))

(setq org-strippeddown-mode-map org-mode-map)

(defun pen-org-table-format (s)
  "Align the formatted Org table in string s."
  (with-temp-buffer
    (insert s)
    (org-mode)
    (goto-char (point-min))
    (forward-char)
    (org-table-align)
    (buffer-string)))

(provide 'pen-org)
