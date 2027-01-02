;; j:pen-org-link-types

(org-add-link-type "bible" 'follow-bible-link)
(defun follow-bible-link (query)
  "Run `bible' with QUERY as argument."
  (bible-mode-lookup query))

;; TODO Run a loop over the various modules
;; (org-add-link-type "nasb" 'follow-bible-link-nasb)
;; (defun follow-bible-link-nasb (query)
;;   "Run `bible' with QUERY as argument."
;;   (bible-mode-lookup query "nasb"))

(org-add-link-type "strongs" 'follow-strongs-link)
(defun follow-strongs-link (query)
  "Run `strongs' with QUERY as argument."
  (bible-term-show-word query t)
  ;; (strongs-mode-lookup query)
  )

(defun bible-verse-url (ref)
  (esnc "cif -E 'canonicalise-bible-ref | biblegatewayify-bible-ref -urlonly'" ref))

(memoize 'bible-verse-url)

;; ev:org-link-parameters

(org-link-set-parameters
 "bible"
 :export (lambda (path desc backend)
           (let* ((title (or desc
                             (s-replace-regexp "^[^:]*:" "" path)))
                  (path (s-replace-regexp "\\(.*\\) (.*)" "\\1" path))
                  (url (bible-verse-url path))
                  ;; (urlsegment (urlencode path))
                  )
             (cond
              ((eq 'html backend)
               (format "<a href=\"%s\">%s</a>" url title))
              ((eq 'latex backend)
               (format "\\href{%s}{%s}" url title))))))

(defun strongs-code-url (code)
  (esnc "cif -E 'blueletterbibleify-strongs-code | xurls'" code))

(memoize 'strongs-code-url)

(org-link-set-parameters
 "strongs"
 :export (lambda (path desc backend)
           (let ((title (or desc
                            (s-replace-regexp "^[^:]*:" "" path)))
                 (url (strongs-code-url path))
                 ;; (urlsegment (urlencode path))
                 )
             (cond
              ((eq 'html backend)
               (format "<a href=\"%s\">%s</a>" url title))
              ((eq 'latex backend)
               (format "\\href{%s}{%s}" url title))))))

(provide 'pen-bible-org)
