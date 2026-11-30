;; Shared functions for pen.els and pen

;; e:$EMACSD/pen.el/scripts/bible-mode-scripts/pen.els

;; ln -sf pen-els cmd-2d-to-1d
(defun cmd-2d-to-1d (ref &rest args)

  (pen-list2str (append (list ref) args)))

(defalias 're-match-p 'string-match)

(defun pen-q (&rest strings)
  (let ((print-escape-newlines t))
    (mapconcat 'identity (mapcar 'prin1-to-string-safe strings) " ")))

(defun e/pen-list2cmd-f (l)
  (mapconcat 'pen-q l " "))

(defalias 'pen-list2cmd-f 'e/pen-list2cmd-f)

(defun pen-cmd-f (&rest args)
  "This uses e:cmd-nice-posix"
  ;; default-directory specified here to avoid a bug with tramp
  (let ((default-directory "/"))
    ;; (pen-list2cmd-f (-filter 'identity args))
    (pen-list2cmd-f (-filter 'identity args))))

(defalias 'cmd-f 'pen-cmd-f)
(defalias 'cmd 'pen-cmd-f)

;; cat $MYGIT_HOST/semiosis/thoughts-on-theology/README.org | pel scrape-biblegateway-urls | v
(defun scrape-biblegateway-urls (input)
  ;; (pen-sn-basic "scrape '\\*[[[^]]*biblegateway.com/passage" input)
  ;; (pen-sn-basic "scrape '\\*\\[\\[[[[^]]]]*biblegateway.com/passage'" input)
  (pen-sn-basic (cmd "scrape" "\\*\\[\\[[^]].*biblegateway.com/passage[^]]*\\]\\[[^]]*\\]\\]\\*") input)
  ;; (pen-sn-basic "cat" input)
  )

(defun sh-scrape (input pattern)
  ;; (pen-sn-basic "scrape '\\*[[[^]]*biblegateway.com/passage" input)
  ;; (pen-sn-basic "scrape '\\*\\[\\[[[[^]]]]*biblegateway.com/passage'" input)
  (pen-sn-basic (cmd "scrape" pattern) input)
  ;; (pen-sn-basic (cmd "myeval" "-tv" "cat") input)
  ;; (pen-sn-basic "cat" input)
  )

(defun scrape-list (re s &optional delim)
  "Return a list of matches of re within s.
delim is used to guarantee the function returns multiple matches per line
(pen-etv (scrape \"\\b\\w+\\b\" (buffer-string) \" +\"))"
  (if delim
      (setq s (pen-list2str (s-split delim s))))
  (-flatten
   (cl-loop
    for
    line
    in
    (s-split "\n" (str s))
    collect
    (if (string-match-p re line)
        (s-replace-regexp (concat "^.*\\(" re "\\).*") "\\1" line)))))

(defun scrape (re s &optional delim)
  "Return a list of matches of re within s.
delim is used to guarantee the function returns multiple matches per line
(pen-etv (scrape \"\\b\\w+\\b\" (buffer-string) \" +\"))"
  (pen-list2str (scrape-list re s delim)))

(defun e-scrape (input pattern)
  (scrape pattern input))

;; Yes, that works now cmd-2d-to-1d yo

(comment
 (bible-canonicalise-ref "Rev")
 (bible-canonicalise-ref-short "Revelation of John")
 (bible-canonicalise-ref "I John" nil t))

;; This is an example:
;; ln -sf pen-els bible-canonicalise-ref
(defun bible-canonicalise-ref (ref &optional nilfailure short?)
  (let* ((booktitle (s-replace-regexp "[. ][0-9].*" "" ref))
         (chapverse (pen-sn-basic "sed -n 's/.*[. ]\\([0-9].*\\)/\\1/p'" ref))
         (booktitle (bible-canonicalise-book-title booktitle nilfailure short?)))
    (if (test-n chapverse)
        (concat booktitle " " chapverse)
      booktitle)))

(defun bible-canonicalise-ref-short (ref &optional nilfailure)
  (bible-canonicalise-ref ref nilfailure t))

(defun bible-canonicalise-book-title (ref &optional nilfailure short?)
  (setq ref (s-replace-regexp "\\(\\. \\?\\|\\.\\)" " " ref))
  (setq ref (esed "\\.$" "" ref))
  (cl-loop for tp in bible-book-map-names
           until ;; (member ref (cdr tp))
           (member-similar ref tp)
           ;; (member ref tp)
           finally return
           (if ;; (member ref (cdr tp))
               (member-similar ref tp)
               ;; (member ref tp)
               (if short?
                   ;; Sometimes the first one is quite big
                   (or (-first (lambda (s) (and
                                            (re-match-p "^[^ ]*$" s)
                                            (< (length s) 5))) tp)
                       (-first (lambda (s) (re-match-p "^[^ ]*$" s)) tp))
                 (car tp))
             (if nilfailure
                 nil
               ref))))

(provide 'pen-els)
