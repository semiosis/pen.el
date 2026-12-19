(require 'selected)
(require 'guess-language)

(guess-language-mode 1)

(defun list-nouns (&optional fz-prompt)
  (interactive)
  (ifi-etv (fz (snc "ocif list-nouns | shuf") nil nil (or fz-prompt "Noun: "))))

(defun list-adverbs (&optional fz-prompt)
  (interactive)
  (ifi-etv (fz (snc "ocif list-adverbs | shuf") nil nil (or fz-prompt "Adverb: "))))

(defun list-adjectives (&optional fz-prompt)
  (interactive)
  (ifi-etv (fz (snc "ocif list-adjectives | shuf") nil nil (or fz-prompt "Adjective: "))))

(defun list-verbs (&optional fz-prompt)
  (interactive)
  (ifi-etv (fz (snc "ocif list-verbs | shuf") nil nil (or fz-prompt "Verb: "))))

(defun wordnet-verb ()
  (interactive)
  (let ((verb (list-verbs "Wordnet verb: ")))
    (wordnut--lookup verb)))

(defun wordnet-adverb ()
  (interactive)
  (let ((adverb (list-adverbs "Wordnet adverb: ")))
    (wordnut--lookup adverb)))

(defun wordnet-adjective ()
  (interactive)
  (let ((adjective (list-adjectives "Wordnet adjective: ")))
    (wordnut--lookup adjective)))

(defun wordnet-noun ()
  (interactive)
  (let ((noun (list-nouns "Wordnet noun: ")))
    (wordnut--lookup noun)))

(defun wordnet-wordlist ()
  (interactive)
  (fz
   ;; (helm-wordnet-wordnet-wordlist)
   (snc "ocif list-words | shuf")
   nil nil "Wordnet word: "))

(defun wordnet-word (&optional input_word)
  (interactive (list (pen-word-at-point)))

  (let ((word (fz
               ;; (mapcar
               ;;  (lambda (s) (s-replace-regexp "_" " " s))
               ;;  (helm-wordnet-wordnet-wordlist))

               ;; Faster
               (snc "ocif list-words | shuf")
               input_word nil "Wordnet word: ")))
        
    (wordnut--lookup word))
  
  ;; (spinner-start)
  ;; (unwind-protect
  ;;     (let ((word (fz
  ;;                  ;; (mapcar
  ;;                  ;;  (lambda (s) (s-replace-regexp "_" " " s))
  ;;                  ;;  (helm-wordnet-wordnet-wordlist))

  ;;                  ;; Faster
  ;;                  (snc "ocif list-words | shuf")
  ;;                  input_word nil "Wordnet word: ")))
        
  ;;       (wordnut--lookup word))
  ;;   (spinner-stop))
  )

(defun ntow (from &optional to ordinal)
  (setq to (or to from))

  (if ordinal
      (esnc (cmd "spellout" "-p" "ordinal" (format "%d-%d" from to)))
    (esnc (cmd "spellout" (format "%d-%d" from to))))
  ;; (cl-loop for i from from to to do
  ;;          (message "%d\n" i))
  )

;; TODO Make something to do this
;; Writing numbers to make the more readable
;; 19 oc 967 sp 568 sx 900 qu 859 qd 523 t 802 b 559 m 065 t 713/257829627945307727248226067259
;; 19 o 967 p 568 x 900 u 859 d 523 t 802 b 559 m 065 t
;; 19 octillion

;; Tags for grep : number human readable
;; It only seems to go up to about a billion
;; Improve worded-number-sequence to handle very large numbers
;; (worded-number-sequence 1 10)
;; (worded-number-sequence 1 10 2)
(defun worded-number-sequence (from &optional to inc)
  (interactive (list (read-number "from: " 1)
                     (read-number "to: " 10)
                     (read-number "inc: " 1)))
  (ifi-etv
   (let* ((nseq (number-sequence from to))
          (snums (str2lines (ntow from to)))
          (zipped (-zip-lists nseq snums)))

     (let ((nseqstepped (number-sequence from to inc)))
       (setq zipped (-filter (lambda (e) (-elem-index (car e) nseqstepped)) zipped))
       (second (-unzip zipped))))))

(defun worded-ordinal-number-sequence (from &optional to inc)
  (interactive (list (read-number "from: " 1)
                     (read-number "to: " 10)
                     (read-number "inc: " 1)))
  (ifi-etv
   (let* ((nseq (number-sequence from to))
          (snums (str2lines (ntow from to t)))
          (zipped (-zip-lists nseq snums)))

     (let ((nseqstepped (number-sequence from to inc)))
       (setq zipped (-filter (lambda (e) (-elem-index (car e) nseqstepped)) zipped))
       (second (-unzip zipped))))))

(defun monotonically-increasing-tuple-permutations (input)
  (s-lines (pen-esnc "monotonically-increasing-tuple-permutations.py" input)))

;; Why is this not working [[el:(etv (ultimatelexicon-define "pesteringly"))]]

;; https://ultimatelexicon.com/definitions/p/pesteringly/
(defun ultimatelexicon-define (word)
  (interactive (list (rshi "ultimatelexicon-define: " (pen-thing-at-point))))
  (if (sor word)
      (let* ((firstchar (s-substring "^." word))
             (url (format "https://ultimatelexicon.com/definitions/%s/%s/" firstchar word)))
        (if (interactive-p)
            (w3m url)
          (pen-esnc (concat (cmd "rdrview" url) " | cat | tv"))))))

(defun dictionaryapi-define (word)
  (interactive (list (rshi "dictionaryapi-define: " (pen-word-at-point))))
  (let ((d (sor (chomp (pen-snc (pen-cmd "dictionaryapi-define" word))))))
    (if (interactive-p)
        (etv d)
      d)))

(defun google-define (word)
  (interactive (list (rshi "google-define: " (pen-word-at-point))))
  (let ((d (sor (chomp (pen-snc (pen-cmd "google-define" word))))))
    (if (interactive-p)
        (etv d)
      d)))

(defun pen-wiki-summary (term)
  (interactive (list (rshi "wiki-summary: " (pen-word-at-point))))
  (let ((s (esnc (concat "wiki-summary " term))))
    (if (interactive-p)
        (etv s)
      s)))

(defun ngram-suggest (query)
  (interactive (list (read-string-hist "ngram-suggest query: ")))

  (if (string-match "^[^*]+$" query)
      (setq query (concat query " *")))

  (let ((res (s-lines (pen-snc "ngram-complete" query))))
    (if (interactive-p)
        (xc (fz res
                nil nil "ngram-suggest copy: "))
      res)))

(defun gen-google-ngram-queries (s i)
  (-filter-not-empty-string
   (str2list
    (esnc (concat "echo " (pen-q s) " | google-ngram-query-combinations " (str i))))))

(defun ngram-query-replace-this ()
  (interactive)
  (if (not (pen-selected-p))
      (let* ((pen-str2lines (chomp (get-current-line-string)))
             (col (+ 1 (current-column)))
             (suggestions (ngram-suggest (fz (gen-google-ngram-queries line-str col)
                                             nil nil "ngram-query-replace-this query: "))))
        (if (-filter-not-empty-string suggestions)
            (let ((replacement (fz suggestions
                                   nil nil "ngram-query-replace-this replacement: ")))
              (if (sor replacement)
                  (nbfs replacement)))))))

(defun ngram-query-replace ()
  (interactive)
  (if (pen-selected-p)
      (let* ((query (if (pen-selected-p)
                        (pen-selected-text)))
             (reformulated-query (if (string-match-p "\\*" query)
                                     query
                                   (let ((wildcard-word (fz (split-string query " " t)
                                                            nil nil "ngram-query-replace wildcard-word: ")))
                                     (if wildcard-word
                                         (s-replace-regexp (eatify wildcard-word) "*" query)
                                       query))))
             (suggestions (ngram-suggest reformulated-query)))
        (if (-filter-not-empty-string suggestions)
            (let ((replacement (fz suggestions
                                   nil nil "ngram-query-replace suggestions: ")))
              (if replacement
                  (progn
                    (cua-delete-region)
                    (insert replacement))))))
    (ngram-query-replace-this)))

(defun tuple-swap (tp)
  (list (car (cdr tp)) (car tp)))

(defmacro etv-filter (cmd)
  (let* ((slug (slugify cmd))
         (sym (intern (concat "etv-" slug))))
    `(defun ,sym (&optional input)
       (interactive (list (pen-selected-text)))
       (if (not input)
           (setq input (pen-selected-text)))
       (let ((tf (pen-snc "pen-tf txt" input)))
         (pen-sps (concat "cat " (pen-q tf) " | " ,cmd " | vs"))))))

(cl-loop for s in
         '("partsofspeech"
           "entities"
           "deplacy"
           "displacy"
           "summarize"
           "spacyparsetree"
           "token-pos-dep"
           "sentiment"
           "segment-sentences"
           "noun-chunks")
         do
         (eval
          (macroexpand
           `(etv-filter ,s))))

(defun sps-play-spacy (&optional input)
  (interactive)
  (if (not input)
      (setq input (pen-selected-text)))
  (pen-sn "play-spacy" input))

(defun get-topic (&optional semantic)
  (interactive)
  (let ((topic))
    (if (interactive-p)
        (etv topic))))

(defun find-anagrams (word)
  (interactive (list
                (if (pen-selected-p)
                    (pen-selected-text)
                    (read-string-hist "find-anagrams: "
                                      (pen-thing-at-point)))))
  (xc (fz (pen-snc (pen-cmd "find-anagrams" word))
          nil
          nil
          "find-anagrams copy: "
          nil
          t)))

(defun openai-correct-word (&optional word)
  (interactive (list
                (car (flyspell-get-word))))

  (flyspell-auto-correct-word (chomp (pen-single-batch (pf-correct-word/1 word)))))

(defun pen-auto-correct-word ()
  (interactive)
  (if (>= (prefix-numeric-value current-prefix-arg) 4)
      (call-interactively 'openai-correct-word)
    (call-interactively 'flyspell-auto-correct-word)))

(defun wordincontext (&optional word)
  (interactive
   (list
    (if (selected-p)
        (pen-selection)
      (fz (snc "ocif list-words | shuf") nil nil "Wordnet word: "))))
  
  (comment
   (ifi-etv
    (pen-snc (cmd "elinks-dump" (format
                                 "https://wordincontext.com/en/%s"
                                 word)))))

  (w3m (format
        "https://wordincontext.com/en/%s"
        word)))

(define-key selected-keymap (kbd "Z n") 'ngram-query-replace)
(define-key selected-keymap (kbd "Z S") 'sps-play-spacy)
(define-key selected-keymap (kbd "Z M") 'etv-summarize)
(define-key selected-keymap (kbd "Z P") 'etv-partsofspeech)
(define-key selected-keymap (kbd "Z R") 'etv-spacyparsetree)
(define-key selected-keymap (kbd "Z E") 'etv-entities)
(define-key selected-keymap (kbd "Z L") 'etv-deplacy)
(define-key selected-keymap (kbd "Z D") 'etv-displacy)
(define-key selected-keymap (kbd "Z T") 'etv-token-pos-dep)
(define-key selected-keymap (kbd "Z N") 'etv-sentiment)
(define-key selected-keymap (kbd "Z G") 'etv-segment-sentences)
(define-key selected-keymap (kbd "Z O") 'etv-noun-chunks)
(define-key selected-keymap (kbd "Z C") 'wordincontext)
(define-key selected-keymap (kbd "Z d g") 'google-define)
(define-key global-map (kbd "H-S") 'sps-play-spacy)

(provide 'pen-nlp)
