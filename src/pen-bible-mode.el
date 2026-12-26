(require 'bible-mode)

(if (inside-docker-p)
    (require 'universal-sidecar))

;; Using:
;; e:$EMACSD/pen.el/src/pen-magit-margin.el
;; e:$EMACSD/pen.el/src/pen-universal-sidecar.el
;; j:bible-mode-show-hover-docs
;; e:$EMACSD/pen.el/src/pen-sideline.el

;; (sideline-mode)

(defsetface bible-search-match
            '((t
               :foreground "green"
               :background "darkgreen"))
            "Bible search match"
            :group 'bible-mode)

(defsetface bible-verse-ref
            '((t
               :foreground "#5555ff"))
            "Bible verse iref"
            :group 'bible-mode)

(defsetface bible-verse-ref-notes
            '((t
               :foreground "green"))
            "Bible verse iref with notes"
            :group 'bible-mode)

(defsetface bible-codes
            '((t
               ;; bright cyan - codes
               :foreground "#77ffff"
               :weight bold
               ;; :underline t
               ))
            "Strong's Code"
            :group 'bible-mode)

(defsetface bible-greek
            '((t
               ;; pink - greek words
               :foreground "#d2268b"
               :weight bold
               ;; :underline t
               ))
            "Strong's Greek"
            :group 'bible-mode)

(defsetface bible-greek-always
            '((t
               ;; light blue - always show greek words
               :foreground "#7777ff"
               :weight bold
               ;; :underline t
               ))
            "Strong's Greek (always show)"
            :group 'bible-mode)

(defsetface bible-hebrew
            '((t
               :foreground "cyan"
               :weight bold
               ;; :underline t
               ))
            "Strong's Hebrew"
            :group 'bible-mode)

(defsetface bible-lemma
            '((t
               :foreground "cyan"
               :weight bold
               ;; :underline t
               ))
            "Strong's Lemma"
            :group 'bible-mode)

(defsetface bible-jesus-words
            '((t
               :foreground "#ff3333"
               :weight bold
               ;; :underline t
               ))
            "Jesus' Words"
            :group 'bible-mode)

(defsetface bible-divine-name
            '((t
               :foreground "orange"
               :background "#552200"

               :weight bold
               ;; :underline t
               ))
            "Divine Name"
            :group 'bible-mode)

;; Can't require sqlite here or it will break bible-mode on the host
;; (require 'sqlite-mode)

;; This is a new variable, nonexistent in the original package
(defcustom default-bible-mode-book-module
  ;; "NASB"
  "RLT"
  "Default book module for Diatheke to query."
  :type '(choice (const :tag "None" nil)
                 (string :tag "Module abbreviation (e.g. \"KJV\")"))
  :group 'bible-mode)

(setq default-bible-mode-book-module "RLT")
(setq default-bible-mode-book-module "NASB")
(setq default-bible-mode-book-module "ESV")

;; The first element of each sub-tuple is the key which the xiphos database uses.
;; Don't change it.
(defset bible-book-map-names
        ;; Used to translate any of the latter elements into the first element of each tuple.
        ;; I should also make I, 1, First, 2, 3, etc part of the generic regex.
        ;; I still need to be able to translate them. So I still need this.

        ;; DISCARD Add keyword names into each list too, etc.
        ;; Is this possible?
        ;; ("Genesis" "Gen" "Ge" "Gn" :shortname "Genesis")

        ;; ("Revelation of John" "Revelation" "Rev" "Re" :shortname "Revelation")

        ;; TODO Otherwise, just use a function to select the shortname

        '(("Genesis" "Gen" "Ge" "Gn")
          ("Exodus" "Ex" "Exod" "Exo")
          ("Leviticus" "Lev" "Le" "Lv")
          ("Numbers" "Num" "Nu" "Nm" "Nb")
          ("Deuteronomy" "Deut" "De" "Dt")
          ("Joshua" "Josh" "Jos" "Jsh")
          ("Judges" "Judg" "Jdg" "Jg" "Jdgs")
          ("Ruth" "Rth" "Ru")
          ("I Samuel" "1 Samuel" "1 Sam" "1 Sm" "1 Sa" "I Sam" "I Sa" "1Sam" "1Sa" "1S" "1st Samuel" "1st Sam" "First Samuel" "First Sam")
          ("II Samuel" "2 Samuel" "2 Sam" "2 Sm" "2 Sa" "II Sam" "II Sa" "2Sam" "2Sa" "2S" "2nd Samuel" "2nd Sam" "Second Samuel" "Second Sam")
          ("I Kings" "1 Kings" "1 Kgs" "1 Ki" "1Kgs" "1Kin" "1Ki" "1K" "1st Kings" "1st Kgs" "First Kings" "First Kgs")
          ("II Kings" "2 Kings" "2 Kgs" "2 Ki" "2Kgs" "2Kin" "2Ki" "2K" "2nd Kings" "2nd Kgs" "Second Kings" "Second Kgs")
          ("I Chronicles" "1 Chronicles" "1 Chron" "1 Chr" "1 Ch" "1Chron" "1Chr" "I Chron" "I Chr" "I Ch" "1st Chronicles" "1st Chron" "First Chronicles" "First Chron")
          ("II Chronicles" "2 Chronicles" "2 Chron" "2 Chr" "2 Ch" "2Chron" "2Chr" "II Chron" "II Chr" "II Ch" "2nd Chronicles" "2nd Chron" "Second Chronicles" "Second Chron")
          ("Ezra" "Ezr" "Ez")
          ("Nehemiah" "Neh" "Ne")
          ("Esther" "Est" "Esth" "Es")
          ("Job" "Jb")
          ("Psalms" "Ps" "psalm" "Psalm" "Pslm" "Psa" "Psm" "Pss")
          ("Proverbs" "Prov" "Pro" "Prv" "Pr")
          ("Ecclesiastes" "Eccl" "Eccles" "Eccle" "Ecc" "Ec" "Qoh")
          ("Song of Solomon" "Song" "Song of Songs" "SOS" "So" "Canticle of Canticles" "Canticles" "Cant")
          ("Isaiah" "Isa" "Is")
          ("Jeremiah" "Jer" "Je" "Jr")
          ("Lamentations" "Lam" "La")
          ("Ezekiel" "Ezek" "Eze" "Ezk")
          ("Daniel" "Dan" "Da" "Dn")
          ("Hosea" "Hos" "Ho")
          ("Joel" "Jl")
          ("Amos" "Am")
          ("Obadiah" "Obad" "Ob")
          ("Jonah" "Jnh" "Jon")
          ("Micah" "Mic" "Mc")
          ("Nahum" "Nah" "Na")
          ("Habakkuk" "Hab" "Hb")
          ("Zephaniah" "Zeph" "Zep" "Zp")
          ("Haggai" "Hag" "Hg")
          ("Zechariah" "Zech" "Zec" "Zc")
          ("Malachi" "Mal" "Ml")
          ("Matthew" "Matt" "Mt")
          ("Mark" "Mrk" "Mar" "Mk" "Mr")
          ("Luke" "Luk" "Lk")
          ("John" "Joh" "Jhn" "Jn")
          ("Acts" "Act" "Ac")
          ("Romans" "Rom" "Ro" "Rm")
          ("I Corinthians" "1 Corinthians" "1 Cor" "1 Co" "I Cor" "I Co" "1Cor" "1Co" "1Corinthians" "1st Corinthians" "First Corinthians")
          ("II Corinthians" "2 Corinthians" "2 Cor" "2 Co" "II Cor" "II Co" "2Cor" "2Co" "2Corinthians" "2nd Corinthians" "Second Corinthians")
          ("Galatians" "Gal" "Ga")
          ("Ephesians" "Eph" "Ephes")
          ("Philippians" "Phil" "Php" "Pp")
          ("Colossians" "Col" "Co")
          ("I Thessalonians" "1 Thess" "1 Thes" "1 Th" "1 Thessalonians" "I Thess" "I Thes" "I Th" "1Thessalonians" "1Thess" "1Thes" "1Th" "1st Thessalonians" "1st Thess" "First Thessalonians" "First Thess")
          ("II Thessalonians" "2 Thess" "2 Thes" "2 Th" "2 Thessalonians" "II Thess" "II Thes" "II Th" "2Thessalonians" "2Thess" "2Thes" "2Th" "2nd Thessalonians" "2nd Thess" "Second Thessalonians" "Second Thess")
          ("I Timothy" "1 Timothy" "1 Tim" "1 Ti" "I Timothy" "I Tim" "I Ti" "1Timothy" "1Tim" "1Ti" "1st Timothy" "1st Tim" "First Timothy" "First Tim")
          ("II Timothy" "2 Timothy" "2 Tim" "2 Ti" "II Timothy" "II Tim" "II Ti" "2Timothy" "2Tim" "2Ti" "2nd Timothy" "2nd Tim" "Second Timothy" "Second Tim")
          ("Titus" "Tit"
           ;; "ti"
           )
          ("Philemon" "Philem" "Phlm" "Phm" "Pm")
          ("Hebrews" "Heb")
          ("James" "Jas" "Jm")
          ("I Peter" "1 Peter" "1 Pet" "1 Pe" "1 Pt" "1 P" "I Pet" "I Pt" "I Pe" "1Peter" "1Pet" "1Pe" "1Pt" "1P" "I Peter" "1st Peter" "First Peter")
          ("II Peter" "2 Peter" "2 Pet" "2 Pe" "2 Pt" "2 P" "II Pet" "II Pt" "II Pe" "2Peter" "2Pet" "2Pe" "2Pt" "2P" "II Peter" "2nd Peter" "Second Peter")
          ("I John" "1 John" "1 Jhn" "1 Jn" "1 J" "1John" "1Jhn" "1Joh" "1Jn" "1Jo" "1st John" "First John")
          ("II John" "2 John" "2 Jhn" "2 Jn" "2 J" "2John" "2Jhn" "2Joh" "2Jn" "2Jo" "2nd John" "Second John")
          ("III John" "3 John" "3 Jhn" "3 Jn" "3 J" "3John" "3Jhn" "3Joh" "3Jn" "3Jo" "3rd John" "Third John")
          ("Jude" "Jud" "Jd")
          ("Revelation of John" "Revelation" "Rev" "Re")))

;; (bible-book-tinyname "Revelation of John")
(defun bible-book-tinyname (name)
  (car (-sort (-on '< 'length) (-filter (lambda (e) (not (string-match-p " " e)))
                                        (car (-filter (lambda (e) (member name e)) bible-book-map-names))))))

(comment
 (bible-book-name-from-number 25))
(defun bible-book-name-from-number (number &optional base1-else-base0)
  (if base1-else-base0
      (setq number (- number 1)))

  (car (nth number bible-book-map-names)))

;; (bible-book-keyname "Eze")
(defun bible-book-keyname (name)
  (car (car (-filter (lambda (e) (member name e)) bible-book-map-names))))

(comment
 (bible-book-number "Eze"))
(defun bible-book-number (name &optional base1-else-base0)
  (+ (if base1-else-base0 1 0)
     (-elem-index (bible-book-keyname name)
                  (mapcar 'car bible-book-map-names))))

(defun bible-book-all-name-variants ()
  (-flatten bible-book-map-names))

(defun bible-book-make-symlinks ()
  (interactive)
  (loop for n in
        (bible-book-all-name-variants)
        do
        (pen-sn (concat "cd $EMACSD/pen.el/scripts/bible-books; ln -sf bible-book " n))))

(defun bible-book-longname (name)
  (car (-sort (-on '> 'length) (car (-filter (lambda (e) (member name e)) bible-book-map-names)))))

;; Not the tiny name, the full book name, but short version

;; (bible-book-shortname "Revelation of John")
;; (bible-book-shortname "Revelation")
(defun bible-book-shortname (name)
  (car (-sort (-on '> 'length)
              (-filter
               (lambda (e) (not (string-match-p " " e)))

               (car (-filter (lambda (e) (member name e)) bible-book-map-names))))))

;; (define-key pen-map (kbd "M-m r w") 'edit-var-elisp)
(defun bible-strongs-codes-sort (codeslist)
  (let ((lines (pen-list2str codeslist)))
    (mapcar 'str2sym (pen-str2lines (snc "bible-strongs-codes-sort" lines)))))

(define-derived-mode bible-mode special-mode "Bible"
  "Mode for reading the Bible.
\\{bible-mode-map}"
  (buffer-disable-undo)
  (font-lock-mode t)
  ;; (auto-fill-mode t)
  (use-local-map bible-mode-map)
  (setq buffer-read-only t)
  (setq word-wrap t)

  ;; Not 'current-line only
  (setq-local auto-hscroll-mode t)
  ;; (setq-local auto-hscroll-mode 'current-line)

  (make-local-variable 'magit-buffer-margin)
  (setq magit-buffer-margin '(t age 30 t 18)))

(define-derived-mode bible-search-mode special-mode "Bible Search"
  "Mode for performing Bible searches.
\\{bible-search-mode-map}"
  (buffer-disable-undo)
  (font-lock-mode t)
  ;; (auto-fill-mode t)
  (use-local-map bible-search-mode-map)
  (setq buffer-read-only t)
  (setq word-wrap t)

  ;; Not 'current-line only
  (setq-local auto-hscroll-mode t)
  ;; (setq-local auto-hscroll-mode 'current-line)
  )

;; sort
;;
(defset bible-strongs-always-show-codelist
        (bible-strongs-codes-sort
         '(G25 G859 G2983 G1431
               G1679 G5287
               G299 G26 G38 G40 G53 G76 G129 G165 G166 G169 G225
               G227 G228 G266 G281 G286 G386

               ;; https://www.sermonindex.net/modules/articles/index.php?view=article&aid=34351
               G458

               G487 G517
               G571

               ;; II Corinthians 8:2
               ;; TODO Make G572 show as = generosity
               ;; https://youtu.be/aUPSZBm1OjY?t=2797
               G572

               G721 G746 G757 G758 G907 G908 G932 G935
               G948 G1035 G1080 G1100 G1103 G1107 G1108 G1110
               G1140 G1169 G1169 G1208 G1242 G1258 G1336 G1390
               G1391 G1401 G1410 G1411 G1438 G1438 G1479 G1496
               G1497 G1504 G1515 G1680 G1781 G1785 G1799 G1849
               G1922 G2032 G2032 G2041 G2096 G2098 G2150 G2198
               G2222 G2226 G2246 G2250 G2288 G2303 G2307 G2316
               G2374 G2378 G2379 G2409 G2413 G2424 G2545 G2588
               G2730 G2809 G2839 G2842 G2889 G2919 G2937 G2962
               G3041 G3056 G3140 G3313 G3321 G3340 G3404 G3417
               G3439 G3466 G3485 G3528 G3609 G3739 G3741 G3772
               G3841 G3870 G3900 G3939 G3956 G3962 G4073 G4102
               G4103 G4138 G4151 G4178 G4190 G4202 G4203 G4205
               G4276 G4375 G4416 G4442 G4487 G4561 G4561 G4592
               G4633 G4637 G4678 G4716 G4891 G4982 G4990 G4991
               G5046 G5048 G5055 G5087 G5204 G5206 G5206 G5331
               G5333 G5360 G5368 G5399 G5406 G5426 G5457 G5479
               G5485 G5547 G5571 G5578 G5583 G5590 G3614 G4160
               G2570 G4550 G3551 G727 G154 G1097 G5429 G4160 G1857 G4655
               G1342 G2631 G1343 G4828
               H1 H410 H3068 H430 H1004 H1121 H3801 H3548 H4687 H5411 H5921 H6440 H6942
               H8034 H8130 H8544)))

(comment
 (defset bible-strongs-always-show-code-tuples
   (mapcar (lambda (e) (list e (bible-term-get-word e)))
           bible-strongs-always-show-codelist)))

(defset bible-strongs-always-show-xmllist
  (mapcar
   (lambda (e)
     (concat "strong:" (str e)))
   bible-strongs-always-show-codelist))

;; For some words, I should actually use the strongs instead, for example with 'truly' in John 5:24

;; This will turn out to be a great way of learning greek

(defun bible-open (&optional global-chapter verse module iref buffer)
  "Creates and opens a `bible-mode' buffer"
  (interactive)
  (let*
      ((buffername_ref (or iref "Genesis"))
       (slug (slugify buffername_ref))
       (buf (or buffer
                (get-buffer-create "*bible*"))))

    (bible-rename-buffer buffername_ref buf)
    (set-buffer buf)
    (setq module (or module
                     default-bible-mode-book-module
                     "NASB"))

    (bible-mode)

    (setq bible-mode-book-module module)
    (switch-to-buffer buf)

    ;; (redraw-frame)

    (if (and iref
             (sor iref))
        (bible-mode-lookup (bible-canonicalise-ref iref) module buf)
      (progn
        (bible-mode--set-global-chapter (or global-chapter 1) verse)
        (set-window-buffer (get-buffer-window (current-buffer)) buf)))
    buf))

(defun pen-current-line (&optional base1)
  (if base1
      (+ 1 (current-line))
    (current-line)))

(defun bible-mode-select-module ()
  "Queries user to select a new reading module for the current `bible-mode' buffer."
  (interactive)
  (let* (
         (cur_l (pen-current-line t))
         (module
          (fz (bible-mode--list-biblical-modules) nil nil "Module: ")
          ;; (completing-read "Module: " (bible-mode--list-biblical-modules))
          ))
    (setq bible-mode-book-module module)
    (bible-mode--display)
    (goto-line cur_l)))

(defun bible-open-version (version)
  (interactive (list
                (fz (bible-mode--list-biblical-modules) nil nil "Module: ")
                ;; (completing-read "Module: " (bible-mode--list-biblical-modules))
                ))
  (if (not version)
      (setq version (or default-bible-mode-book-module "NASB")))

  (let ((bible-mode-book-module version))
    (bible-open nil nil version)))

;; (defun bible-mode-fun-around-advice (proc &rest args)
;;   (let ((res (apply proc args)))
;;     res))
;; (advice-add 'bible-mode--exec-diatheke :around #'bible-mode-fun-around-advice)
;; (advice-remove 'bible-mode--exec-diatheke #'bible-mode-fun-around-advice)

(defun bible-mode--open-search (query searchmode &optional module range search-on-search)
  "Opens a search buffer of QUERY using SEARCHMODE."
  (let
      (
       (buf (get-buffer-create (concat "*bible-search-" (downcase (or module default-bible-mode-book-module)) "-" query "*"))))
    (set-buffer buf)
    (bible-search-mode)
    (setq bible-mode-book-module (or module default-bible-mode-book-module))
    ;; (lo module)
    (bible-mode--display-search query searchmode bible-mode-book-module range)
    (if search-on-search
        (progn
          (goto-char (point-min))
          (search-forward-regexp search-on-search nil t)))
    (pop-to-buffer buf nil t)))

(defun bible-mode--exec-diatheke (query &optional filter format searchtype module range)
  "Executes `diatheke' with specified query options, returning the output."
  (with-temp-buffer
    (let (
          (args (list "diatheke"
                      nil
                      (current-buffer)
                      t
                      "-b" (or module bible-mode-book-module))))
      (if filter (setq args (append args (list
                                          "-o" (pcase filter
                                                 ("jesus" "w"))))))
      (if searchtype (setq args (append args (list
                                              "-s" (pcase searchtype
                                                     ("lucene" "lucene")
                                                     ("phrase" "phrase"))))))
      (setq args (append args
                         (if range
                             (list
                              "-r" range)
                           nil)
                         (list
                          "-o" (pcase filter
                                 (_ "w"))
                          "-f" (pcase format
                                 ("plain" "plain")
                                 (_ "internal"))
                          "-k" query
                          )))
      (apply 'call-process args))
    (buffer-string)))

(defun pen-search-forward-regexp (pattern &optional bound noerror count)
  (interactive (list (read-string-hist "pen-re-search-forward pattern: ")))
  (re-search-forward pattern bound noerror count))

(defun bible-mode-display-final-tidy (&optional query)
  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward ":[^0-9 ]" nil t)
      (backward-char)
      (insert " ")
      ;; (replace-match ": ")
      ))

  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward "[;,.!?]" nil t)
      (insert " ")))

  ;; This must be a hack but it seems to work
  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward "  +" nil t)
      (replace-match " ")))

  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward " [’”]" nil t)
      (backward-char 1)
      (delete-backward-char 1)))

  ;; For Psalm 3 - NASB
  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward "^ " nil t)
      (delete-backward-char 1)))

  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward "[‘“] " nil t)
      (delete-backward-char 1)))

  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward " , " nil t)
      (replace-match ", ")))

  (save-excursion
    (beginning-of-buffer)
    (while (sp--with-case-sensitive (re-search-forward "[a-z][A-Z]" nil t))
      (backward-char 1)
      (insert " ")))

  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward " $" nil t)
      (delete-backward-char 1)))

  (if query
      (save-excursion
        (beginning-of-buffer)
        (while (re-search-forward query nil t)
          (put-text-property
           (- (point) (length query))
           (point) 'font-lock-face 'bible-search-match))))

  (let ((book_ref_list (-uniq (mapcar (lambda (s) (s-replace-regexp " [0-9].*" "" s)) (pen-str2lines (scrape "^.*:" (buffer-string)))))))
    (loop for bookref in book_ref_list do
          (save-excursion
            (beginning-of-buffer)
            (let* ((shortbook (bible-book-tinyname bookref)))
              (while (re-search-forward (concat "^" bookref " ") nil t)
                (replace-match (concat shortbook " ")))))))

  (save-excursion
    (beginning-of-buffer)
    (while (re-search-forward ":[0-9]+: " nil t)
      (let* ((end (- (point) 1))
             (start
              (progn
                (beginning-of-line)
                (point)))
             (iref (s-replace-regexp ": " "" (buffer-substring start (+ 1 end))))
             (fp (bible-mode-get-notes-fp-for-verse (bible-book-keyname iref))))
        (if (f-exists-p fp)
            (put-text-property start end 'font-lock-face
                               'bible-verse-ref-notes
                               ;; '(:foreground "green")
                               )

          ;; #rrggbb works with truecolor, and to get nice blues, truecolor is required
          ;; (put-text-property start end 'font-lock-face '(:foreground
          ;;                                                ;; "#443344"
          ;;                                                "#222255"))

          ;; This is a good colour on both xterm and alacritty
          (put-text-property start end 'font-lock-face
                             'bible-verse-ref
                             ;; '(:foreground
                             ;;   ;; "#443344"
                             ;;   "#5555ff")
                             )

          )
        ;; This runs once per line to produce the right purple margin
        (pen-magit-make-margin-overlay
         (concat "  "
                 (magit--propertize-face
                  (bible-verse-margin-status)
                  'pen-magit-right-margin-face))))
      ;; (message "%s" (current-line-string))
      (end-of-line)))

  (save-excursion
    (end-of-buffer)
    (while (looking-at-p "^$")
      (delete-backward-char 1)
      (end-of-buffer)))

  (if (inside-docker-p)
      (if (universal-sidecar-visible-p)
          (toggle-chrome-extras nil t))))

(defun string-match-capture (regexp string &optional start)
  (string-match regexp string start)
  (match-string ))

(defun bible-mode--display-search(query searchmode &optional module range)
  "Renders results of search QUERY from SEARHCMODE"
  (setq buffer-read-only nil)
  (erase-buffer)

  (if (catch 'no-results (let* (
                                (term query)
                                (result (string-trim (replace-regexp-in-string "Entries .+?--" "" (bible-mode--exec-diatheke query nil "plain" searchmode module range))))
                                (match 0)
                                (matchstr "")
                                (verses "")
                                fullverses)
                           (if (equal result (concat "none (" bible-mode-book-module ")"))
                               (throw 'no-results t))
                           (while match
                             (setq match (string-match ".+?:[0-9]?[0-9]?"
                                                       result (+ match (length matchstr)))
                                   matchstr (match-string 0 result))
                             (if match
                                 (setq verses (concat verses (replace-regexp-in-string ".+; " "" matchstr) ";"))))

                           (setq match 0)
                           (setq fullverses (bible-mode--exec-diatheke verses nil nil nil module))

                           (insert fullverses)
                           (let* (
                                  (html-dom-tree (libxml-parse-html-region (point-min) (point-max))))
                             (erase-buffer)
                             (bible-mode--insert-domnode-recursive
                              (dom-by-tag html-dom-tree 'body) html-dom-tree nil t
                              term)

                             (bible-mode-display-final-tidy term)

                             (goto-char (point-min))
                             (while (search-forward (concat "(" bible-mode-book-module ")") nil t)
                               (replace-match "")))))
      (insert (concat "No results found." (if (equal searchmode "lucene") " Verify index has been build with mkfastmod."))))

  (setq mode-name (concat "Bible Search (" bible-mode-book-module ")"))
  (setq buffer-read-only t)
  (setq-local bible-mode-search-query query)
  (setq-local bible-mode-search-mode searchmode)
  (goto-char (point-min)))

(defmacro defun-bible-open-version (module-name module-sym)
  `(defun ,module-sym (&rest iref)
     (interactive)
     (if (selected-p)
         (call-interactively-with-prefix-and-parameters 'bible-search-phrase (prefix-numeric-value current-prefix-arg) (pen-selection))
       ;; (bible-search-phrase (pen-selection))
       (setq iref (s-join " " (mapcar 'str iref)))
       (if (sor iref)
           (bible-mode-lookup iref ,module-name)
         (bible-open-version ,module-name)))))


;; TODO Loop over:
;; bible-module-map-names

(defun-bible-open-version "NASB" nasb-bible)
(defun-bible-open-version "KJV" kjv-bible)
(defun-bible-open-version "engbsb2020eb" bsb-bible)
(defun-bible-open-version "RLT" rlt-bible)
(defun-bible-open-version "ESV" esv-bible)

;; TODO But I also need to grep for all of these, when looking for verse references
;; https://www.logos.com/bible-book-abbreviations

;; I need to make this efficient
;; All this is for currently is to put into the book/verse format
;; to the name of the book which xiphos knows.
;; (xc (lines2str (-flatten bible-book-map-names)))



;; (member-similar "jas" '(Hi "Jas"))
(defun member-similar (elt lst &optional comparator)
  "works between floats and ints. and compares strings insensitively"

  (setq comparator (or comparator 'cl-equalp))

  (catch 'foo
    (dolist (x lst)
      (when (funcall comparator x elt)
        (throw 'foo x))))

  ;; (cl-member elt lst)
  ;; (member elt lst)
  )

(defalias 'member-caseinsensitive 'member-similar)

(defun sh-canonicalise-bible-ref (iref)
  (pen-snc "canonicalise-bible-book-title" iref))

(defun bible-canonicalise-book-title (iref &optional nilfailure)
  (setq iref (s-replace-regexp "\\(\\. \\?\\|\\.\\)" " " iref))
  (setq iref (esed "\\.$" "" iref))
  (cl-loop for tp in bible-book-map-names
           until ;; (member iref (cdr tp))
           (member-similar iref tp)
           ;; (member iref tp)
           finally return
           (if ;; (member iref (cdr tp))
               (member-similar iref tp)
               ;; (member iref tp)
               (car tp)
             (if nilfailure
                 nil
               iref))))

(defun bible-canonicalise-ref (iref &optional nilfailure)
  (let* ((booktitle (s-replace-regexp "[. ][0-9].*" "" iref))
         (chapverse (pen-snc "sed -n 's/.*[. ]\\([0-9].*\\)/\\1/p'" iref))
         (booktitle (bible-canonicalise-book-title booktitle nilfailure)))
    (if (test-n chapverse)
        (concat booktitle " " chapverse)
      booktitle)))

(defun bible-book-only-p (s)
  (member-similar
   (bible-canonicalise-ref s)
   (mapcar 'car bible-mode-book-chapters)))

;; TODO Generate this list
;; TODO Also have a map which translates into these
(defvar bible-mode-book-chapters
  '(("Genesis" 50)
    ("Exodus" 40)
    ("Leviticus" 27)
    ("Numbers" 36)
    ("Deuteronomy" 34)
    ("Joshua" 24)
    ("Judges" 21)
    ("Ruth" 4)
    ("I Samuel" 31)
    ("II Samuel" 24)
    ("I Kings" 22)
    ("II Kings" 25)
    ("I Chronicles" 29)
    ("II Chronicles" 36)
    ("Ezra" 10)
    ("Nehemiah" 13)
    ("Esther" 10)
    ("Job" 42)
    ("Psalms" 150)
    ("Proverbs" 31)
    ("Ecclesiastes" 12)
    ("Song of Solomon" 8)
    ("Isaiah" 66)
    ("Jeremiah" 52)
    ("Lamentations" 5)
    ("Ezekiel" 48)
    ("Daniel" 12)
    ("Hosea" 14)
    ("Joel" 3)
    ("Amos" 9)
    ("Obadiah" 1)
    ("Jonah" 4)
    ("Micah" 7)
    ("Nahum" 3)
    ("Habakkuk" 3)
    ("Zephaniah" 3)
    ("Haggai" 2)
    ("Zechariah" 14)
    ("Malachi" 4)
    ("Matthew" 28)
    ("Mark" 16)
    ("Luke" 24)
    ("John" 21)
    ("Acts" 28)
    ("Romans" 16)
    ("I Corinthians" 16)
    ("II Corinthians" 13)
    ("Galatians" 6)
    ("Ephesians" 6)
    ("Philippians" 4)
    ("Colossians" 4)
    ("I Thessalonians" 5)
    ("II Thessalonians" 3)
    ("I Timothy" 6)
    ("II Timothy" 4)
    ("Titus" 3)
    ("Philemon" 1)
    ("Hebrews" 13)
    ("James" 5)
    ("I Peter" 5)
    ("II Peter" 3)
    ("I John" 5)
    ("II John" 1)
    ("III John" 1)
    ("Jude" 1)
    ("Revelation of John" 22))
  "List of books in the Bible paired with their number of chapters.")

(defun bible-get-text-here ()
  ;; Here, use scrape-bible-references

  (let* ((found
          (pen-str2list (pen-snc "scrape-bible-references | pen-sort line-length-desc" (thing-at-point 'line t))))
         (matched
          (-filter 'looking-at-p found)))

    (cond
     (matched (car matched))
     (found (car found))
     (t (thing-at-point 'line t)))))

(defun bible-rename-buffer (iref &optional buffer)
  "if create-if-buf-is-nil is true then when buf is nil, a buffer is created rather than renaming the current buffer"
  (let* ((buf (or
               buffer
               (current-buffer)))
         (slug (slugify iref))
         (current_name (buffer-name buf))
         (optimal_name (concat "*bible-" slug "*"))
         (next_name (generate-new-buffer-name
                     optimal_name)))

    (if (not (string-equal current_name optimal_name))
        (with-current-buffer buf
          (rename-buffer next_name)))
    buf))

(defun bible-mode-lookup-list-history ()
  (interactive)
  (let ((l (pen-snc "uniqnosort"
                    (pen-sed "s/^.*cache://"
                             (pen-cl-sn "uq -l | tac" :stdin (pen-list2str (pen-hg "bible-mode-lookup"))
                                        :chomp t)))))
    (if (interactive-p)
        (pen-etv l)
      l)))

(defun bible-mode-fz-history ()
  (interactive)
  (if (>= (prefix-numeric-value current-prefix-arg) 4)
      (pen-he "bible-mode-lookup")
    (let ((iref (fz
                (bible-mode-lookup-list-history)
                nil
                nil
                "Bible mode verse history: ")))
      (if iref
          ;; (lg-eww iref)
          (bible-mode-lookup iref)))))

(defun bible-mode-fz-history-edit ()
  (interactive)
  (pen-he "bible-mode-lookup"))

(defun bible-search-phrase-list-history ()
  (interactive)
  (let ((l (pen-snc "uniqnosort"
                    (pen-sed "s/^.*cache://"
                             (pen-cl-sn "uq -l | tac" :stdin (pen-list2str (pen-hg "bible-search-phrase"))
                                        :chomp t)))))
    (if (interactive-p)
        (pen-etv l)
      l)))

;; TODO Make a key binding
(defun bible-search-phrase-fz-history ()
  (interactive)
  (if (>= (prefix-numeric-value current-prefix-arg) 4)
      (pen-he "bible-search-phrase")
    (let ((iref (fz
                (bible-search-phrase-list-history)
                nil
                nil
                "Bible search phrase history: ")))
      (if iref
          ;; (lg-eww iref)
          (bible-search-phrase iref)))))

;; (bible-mode-lookup "Ps.33.6")
;; (bible-mode-lookup "Ps 33:6")
(comment
 (sor (s-replace-regexp ".*(\\(.*\\))" "\\1" "John 9:1 (ESV)")))
(defun bible-mode-lookup (&optional text module buf)
  "Follows the hovered verse in a `bible-search-mode' buffer,
creating a new `bible-mode' buffer positioned at the specified verse."
  (interactive (list (bible-get-text-here)))

  ;; (setq text (s-replace "_" " " text))
  (setq text (or text (bible-get-text-here)))
  (setq text (pen-snc "canonicalise-bible-ref" text))

  (hs "bible-mode-lookup" text)

  ;; (mapcar 'car bible-mode-book-chapters)

  (let* ((module
          (or module
              (sor
               (if (string-match-p ".*(.*)" text)
                   (s-replace-regexp ".*(\\(.*\\))" "\\1" text)))
              default-bible-mode-book-module))
         (ot text)

         (maybebook
          (bible-book-only-p (bible-canonicalise-ref ot t)))

         (text
          (if maybebook
              (concat maybebook " 1")
            text)))

    (comment
     (if (and (re-match-p "[-,]" text)
              ;; (yn (concat "Also show " text " in vim?"))
              ;; (yn (concat "Show " text " in vim?"))
              )
         (sps (cmd "ebible" "-m" module "-nem"
                   text))))

    (let* (
           ;; To make refs like this work:
           ;; Lev 18-20
           (text (s-replace-regexp "-[0-9].*" "" text))
           ;; Make this one work too
           ;; Lev.19:18
           (text (s-replace-regexp "\\(\\. \\?\\|\\.\\)" " " text))
           (text (cond
                  ((re-match-p ".+ [0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:" text)
                   text)
                  ((re-match-p ".+ [0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?" text)
                   (concat (match-string 0 text) ":"))
                  ((re-match-p ".+ [0-9]?[0-9]?[0-9]?:" text)
                   (concat text "1:"))
                  ((re-match-p ".+ [0-9]?[0-9]?[0-9]?" text)
                   (concat text ":1:"))
                  ((re-match-p ".+ " text)
                   (concat text "1:1:"))
                  ((re-match-p ".+" text)
                   (concat text " 1:1:"))
                  (t text)))

           book
           chapter
           verse)

      (string-match ".+ [0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:" text)
      (setq text (match-string 0 text))

      (string-match " [0-9]?[0-9]?[0-9]?:" text)
      (setq chapter (replace-regexp-in-string "[^0-9]" "" (match-string 0 text)))

      (string-match ":[0-9]?[0-9]?[0-9]?" text)
      (setq verse (replace-regexp-in-string "[^0-9]" "" (match-string 0 text)))

      (setq book
            (bible-canonicalise-ref
             (bible-book-keyname (replace-regexp-in-string "[ ][0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:$" "" text))))

      (if (not (major-mode-p 'bible-mode))
          (setq bible-mode-book-module module))

      ;; (tv (cmd (+ (bible-mode--get-book-global-chapter book) (string-to-number chapter))
      ;;          (string-to-number verse)
      ;;          module
      ;;          nil
      ;;          buf))

      (bible-open (+ (bible-mode--get-book-global-chapter book) (string-to-number chapter))
                  (string-to-number verse)
                  module
                  nil
                  buf)
      ;; (tryelse
      ;;  (bible-open (+ (bible-mode--get-book-global-chapter book) (string-to-number chapter))
      ;;              (string-to-number verse)
      ;;              module)
      ;;  (error "Error. Incorrect Bible reference?"))
      )))

(defun scrape-bible-references (text)
  (pen-str2lines (pen-snc "scrape-bible-references" text)))
(defalias 'scrape-bible-verses 'scrape-bible-references)

(defun bible-mode-lookup-ref (text)
  (interactive (list (read-string "Bible reference: " (car (scrape-bible-references (bible-get-text-here))))))
  (bible-mode-lookup text))

(defun bible-search-mode-get-search ()
  (interactive)
  (cmd-nice
   (downcase bible-mode-book-module)
   "-s"
   bible-mode-search-query))

(defun bible-search-mode-copy-search ()
  (interactive)
  (xc (bible-search-mode-get-search)))

(defun bible-mode-get-link (&optional text just-the-ref)
  "Follows the hovered verse in a `bible-search-mode' buffer,
creating a new `bible-mode' buffer positioned at the specified verse."
  (interactive (list (thing-at-point 'line t)))

  (setq text (or text (thing-at-point 'line t)))

  (if (and
       (>= (prefix-numeric-value current-prefix-arg) 4)
       (major-mode-p 'bible-search-mode)
       (not just-the-ref))
      (bible-search-mode-copy-search)
    (progn
      (if (not (string-match ":$" text))
          (setq text (concat text ":")))
      (let* (
             book
             chapter
             verse)
        (string-match ".+ [0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:" text)
        (setq text (match-string 0 text))

        (string-match " [0-9]?[0-9]?[0-9]?:" text)
        (setq chapter (replace-regexp-in-string "[^0-9]" "" (match-string 0 text)))

        (string-match ":[0-9]?[0-9]?[0-9]?" text)
        (setq verse (replace-regexp-in-string "[^0-9]" "" (match-string 0 text)))
        (setq book (bible-book-keyname (replace-regexp-in-string "[ ][0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:$" "" text)))

        (setq-local bible-mode-ref-tuple (list book chapter verse))
        (setq-local bible-mode-chapter (concat book " " chapter))

        (if (and (>= (prefix-numeric-value current-prefix-arg) 4)
                 (not just-the-ref))
            (concat "[[bible:" (concat bible-mode-chapter ":" verse) "]]")
          (concat bible-mode-chapter ":" verse))))))

(defun bible-mode-get-ref-tuple (&optional text)
  (interactive (list (thing-at-point 'line t)))

  (setq text (or text (thing-at-point 'line t)))

  (let* ((refstring
          (ignore-errors
            (bible-mode-get-link text)))
         (verse
          (ignore-errors
            (string-to-int (s-replace-regexp ".*:" "" refstring))))
         (refstring
          (ignore-errors
            (s-replace-regexp ":[^:]*" "" refstring)))
         (book
          (ignore-errors
            (s-replace-regexp " [^ ]*$" "" refstring)))
         (chapter
          (ignore-errors
            (string-to-int
             (s-replace-regexp ".* \\([^ ]*\\)$" "\\1" refstring))))

         ;; (title
         ;;  (ignore-errors
         ;;    (bible-get-chapter-title book chapter)))
         )
    (if refstring
        (list
         book
         chapter
         verse
         ;; TODO Get VERSE title
         ;; title
         ))))

(defun bible-mode-get-book-and-chapter (&optional text)
  (interactive (list (thing-at-point 'line t)))

  (setq text (or text (thing-at-point 'line t)))

  (let ((iref (bible-mode-get-link text)))
    (setq iref (s-replace-regexp ":[^:]*" "" iref))
    iref))

(defalias 'bible-mode-get-ref 'bible-mode-get-link)
(defalias 'bible-mode-get-verse 'bible-mode-get-link)

(defun bible-mode-copy-link (&optional text)
  "Follows the hovered verse in a `bible-search-mode' buffer,
creating a new `bible-mode' buffer positioned at the specified verse."
  (interactive (list (thing-at-point 'line t)))

  (setq text (or text (thing-at-point 'line t)))

  (let ((verse
         (if (or (major-mode-p 'bible-mode)
                 (major-mode-p 'bible-search-mode))
             (if (interactive-p)
                 (xc (bible-mode-get-link text))
               (bible-mode-get-link text))
           nil)))
    verse))

(defun bible-mode-copy-link-decorated (&optional text)
  "Follows the hovered verse in a `bible-search-mode' buffer,
creating a new `bible-mode' buffer positioned at the specified verse."
  (interactive (list (thing-at-point 'line t)))

  (let ((link
         (pen-snc
          (concat
           "decorated onelined "
           (bible-mode-copy-link text)
           " | cat"))))

    (if (interactive-p)
        (xc link)
      link)))

(defun bible-mode-copy-link-decorated-strongs (&optional text)
  "Follows the hovered verse in a `bible-search-mode' buffer,
creating a new `bible-mode' buffer positioned at the specified verse."
  (interactive (list (thing-at-point 'line t)))

  (let ((link
         (pen-snc
          (concat
           "ano decorated onelined "
           (bible-mode-copy-link text)
           " | cat"))))

    (if (interactive-p)
        (xc link)
      link)))

(defun bible-mode-copy-ref-decorated-hyperlinked (&optional text)
  (interactive (list (thing-at-point 'line t)))

  (let ((link
         (pen-snc
          (concat
           "echo "
           (cmd (concat "*" (bible-mode-copy-link text) "*"))
           " | biblegateway-relinkify"))))

    (if (interactive-p)
        (xc link)
      link)))

(defun tmux-rename-current-window (name &optional win_id)
  (interactive (list (read-string "new tmux window name: ")))

  (if win_id
      (pen-snc (cmd "tmux" "renamew" "-t" (str win_id) name))
    (pen-snc (cmd "tmux" "renamew" name))))

(defun pen-highlight-line ()
  (interactive)
  ;; twice so the cursor moves past the initial whitespace
  (pen-comint-bol)
  (pen-comint-bol)
  (cua-set-mark)
  (end-of-line))

(defun spinner-start-tcp ()
  (interactive)
  (pen-snc "spinner-start-emacs &"))

(defun spinner-stop-tcp ()
  (interactive)
  (pen-snc "spinner-stop-emacs &"))

;; I disabled this because it's annoying in lein repl
(defun spinner-start-around-advice (proc &rest args)
  (if (not (display-graphic-p))
      (pen-snc "spinner-start -b advice"))
  (let ((res (apply proc args)))
    res))
;; (advice-add 'spinner-start :around #'spinner-start-around-advice)
;; (advice-remove 'spinner-start #'spinner-start-around-advice)

(defun spinner-stop-around-advice (proc &rest args)
  (if (not (display-graphic-p))
      (pen-snc "spinner-stop"))
  (let ((res (apply proc args)))
    res))
(advice-add 'spinner-stop :around #'spinner-stop-around-advice)
;; (advice-remove 'spinner-stop #'spinner-stop-around-advice)

(defun bible-mode--display (&optional verse)
  "Renders text for `bible-mode'"
  (interactive)
  (setq buffer-read-only nil)
  (erase-buffer)
  (deselect)

  (message "Rendering page...")
  (spinner-start)

  (insert (bible-mode--exec-diatheke (concat "Genesis " (number-to-string bible-mode-global-chapter)) nil nil nil bible-mode-book-module))
  ;; (insert (bible-mode--exec-diatheke (concat (bible-mode--get-current-book) " " (number-to-string bible-mode-global-chapter)) nil nil nil bible-mode-book-module))
  ;; (insert (bible-mode--exec-diatheke (concat (bible-mode--get-current-book) " " (number-to-string bible-mode-global-chapter)) nil nil nil bible-mode-book-module))
  (let* (
         (html-dom-tree (libxml-parse-html-region (point-min) (point-max)))
         (auto-hscroll-mode 'current-line))
    (erase-buffer)
    (bible-mode--insert-domnode-recursive (dom-by-tag html-dom-tree 'body) html-dom-tree)
    (message "Final tidying...")
    (bible-mode-display-final-tidy)
    (goto-char (point-min))
    (while (search-forward (concat "(" bible-mode-book-module ")") nil t)
      (replace-match ""))
    (goto-char (point-min))
    (redisplay))

  (message "Final tidying...")
  (setq mode-name (concat "Bible (" bible-mode-book-module ")"))
  (setq buffer-read-only t)
  (goto-char (point-min))
  ;; (message (concat ":" (number-to-string verse) ": "))

  (if (and verse (numberp verse))
      (progn
        ;; Can't use ": " because sometimes like with Psalms 40:1
        ;; there is no space
        ;; (goto-char (string-match (regexp-opt `(,(concat ":" (number-to-string verse) ":"))) (buffer-string)))
        (goto-char (string-match (concat ":" (str verse) ":") (buffer-string)))

        (hs "bible-mode-lookup" (concat (concat (bible-mode--get-current-book) " " (number-to-string bible-mode-global-chapter)) ":" (str verse)))
        )
    (progn
      ;; (if (yn "Remember in verse history?")
      ;;     (hs "bible-mode-lookup" (concat (bible-mode--get-current-book) " " (number-to-string bible-mode-global-chapter))))
      (goto-char (point-min))))

  (run-hooks 'bible-mode-hook)
  (spinner-stop)

  ;; I think the purpose of this being here was to clear the minibuffer using (message nil)
  ;; (pen-clear-message)
  ;; But I'm removing the function

  ;; Sometimes 'verse' is just a number
  (if (or (and
           verse
           (and verse (numberp verse)))
          (and
           verse
           (re-match-p ":" (str verse))))
      (progn
        (comment
         (pen-highlight-line))

        ;; Don't actually narrow it right now
        ;; because it's half-baked.
        ;; Instead, highlight the line.
        ;; (pen-copy-line)

        (comment
         (progn
           (beginning-of-line)
           (cua-set-mark)
           (end-of-line)
           (recursive-narrow-or-widen-dwim)
           (deselect))))))

;; Use hooks instead
;; nadvice - proc is the original function, passed in. do not modify
;; (defun bible-mode--display-around-advice (proc &rest args)
;;   (let ((res (apply proc args)))
;;     ;; (pen-generate-glossary-buttons-manually)
;;     ;; (message "%s" "Done.")

;;     res))
;; (advice-add 'bible-mode--display :around #'bible-mode--display-around-advice)
;; (advice-remove 'bible-mode--display #'bible-mode--display-around-advice)

(defset bible-mode-fast-enabled t)

(defun bible-mode-fast-toggle ()
   (interactive)
   (if bible-mode-fast-enabled
       (add-hook 'bible-mode-hook 'pen-generate-glossary-buttons-manually t)
     (remove-hook 'bible-mode-hook 'pen-generate-glossary-buttons-manually))
   (defset bible-mode-fast-enabled (not bible-mode-fast-enabled))
   (if bible-mode-fast-enabled
       (message "%s" "bible-mode-fast enabled")
     (message "%s" "bible-mode-fast disabled")))

(add-hook 'bible-mode-hook 'ov-highlight-load)


;; (defun pen-after-emacs-loaded-setup-biblemode ()
;;   (interactive)
;;   (bible-mode-fast-toggle)
;;   (bible-mode-fast-toggle))

;; (add-hook 'emacs-startup-hook 'pen-after-emacs-loaded-setup-biblemode t)


;; TODO Make it so God's names are all highlighted by passing each bit of text through a matcher?
(defun bible-mode--insert-domnode-recursive (node dom &optional iproperties notitle query)
  "Recursively parses a domnode from `libxml-parse-html-region''s usage on text
produced by `bible-mode-exec-diatheke'. Outputs text to active buffer with properties."
  ;; (lo node)
  ;; (lo (dom-tag node))
  ;; (lo (dom-text node))

  (if (equal (dom-tag node) 'divinename)
      (progn
        ;; (lo node)
        (setq iproperties (plist-put iproperties 'divinename t))))

  ;; (if (equal (dom-text node) query)
  ;;     (setq iproperties (plist-put iproperties 'jesus t)))

  (if (equal (dom-attr node 'who) "Jesus")
      (setq iproperties (plist-put iproperties 'jesus t)))

  (if (and (not notitle) (equal (dom-tag node) 'title)) ;;newline at start of title (i.e. those in Psalms)
      (insert "\n"))

  (dolist (subnode (dom-children node))
    (if (and notitle (equal (dom-tag node) 'title))
        (return))

    ;; (lo subnode)

    (if (stringp subnode)
        (progn
          (let* (
                 (is-love (string-match "love" subnode))
                 ;; (verse-start (string-match ".+?:[0-9]?[0-9]?[0-9]?:" subnode))
                 ;; verse-start-text
                 ;; verse-match
                 )
            ;; (if verse-start
            ;;     (setq verse-match (string-trim (match-string 0 subnode))
            ;;           verse-start-text (string-trim-left (substring subnode verse-start (length subnode)))
            ;;           subnode (concat (substring subnode 0 verse-start) verse-start-text)))
            ;; (insert (string-trim-right subnode))
            ;; (if (plist-get iproperties 'jesus)
            ;;     (insert (str (length (string-trim-right subnode)))))
            (insert subnode)
            ;; (lo iproperties)
            (cond
             ((plist-get iproperties 'jesus)
              ;; :background "#110000"
              ;; (put-text-property (- (point) (length (string-trim-right (s-replace-regexp "\n.*" "" subnode)))) (point) 'font-lock-face '(:foreground "#ff3333"))
              (put-text-property (- (point) (length (string-trim-right (s-replace-regexp "\n.*" "" subnode)))) (point) 'font-lock-face 'bible-jesus-words))
             ((plist-get iproperties 'divinename)
              ;; (put-text-property (- (point) (length (string-trim-right (s-replace-regexp "\n.*" "" subnode)))) (point) 'font-lock-face '(:foreground "orange" :background "#552200"))
              (put-text-property (- (point) (length (string-trim-right (s-replace-regexp "\n.*" "" subnode)))) (point) 'font-lock-face 'bible-divine-name)
              )

             ;; (verse-start
             ;;  t
             ;;  ;; (let* (
             ;;  ;;        ;; (start (- (point) (length (string-trim-right verse-start-text))))
             ;;  ;;        (start (- (point) (length verse-start-text))))
             ;;  ;;   ;; (lo verse-start-text)
             ;;  ;;   (let* ((iref (s-replace-regexp ":$" "" verse-match))
             ;;  ;;          (fp (bible-mode-get-notes-fp-for-verse iref)))
             ;;  ;;     ;; (lo iref)
             ;;  ;;     (if (f-exists-p fp)
             ;;  ;;         (put-text-property start (+ start (length (string-trim-right verse-match))) 'font-lock-face '(:foreground "green"))
             ;;  ;;       (put-text-property start (+ start (length (string-trim-right verse-match))) 'font-lock-face '(:foreground "purple")))))
             ;;  )
             )))
      (progn
        ;; This does more than just the starting space
        (if (and (not (eq (dom-tag subnode) 'p))
                 (not (eq (dom-tag subnode) 'q))
                 (not (eq "" (dom-text subnode))))
            (insert " "))

        (bible-mode--insert-domnode-recursive subnode dom iproperties notitle)

        (if (and
             (not (stringp subnode))
             (not bible-mode-fast-enabled)
             (or bible-mode-word-study-enabled
                 (member (dom-attr subnode 'savlm)
                         bible-strongs-always-show-xmllist)))
            ;; (plist-get iproperties 'jesus)
            ;; (plist-get iproperties 'divinename)

            ;;word study. Must be done after subnode is inserted recursively.

            (let* (
                   (savlm (dom-attr subnode 'savlm))

                   (iter 0)
                   floating
                   refstart
                   refend)
              (if (and (not bible-mode-fast-enabled) savlm)
                  ;; code
                  (progn
                    ;; Greek, hebrew and lemma are independant of each other

                    (let (
                          ;; used by greek only
                          (match 0)
                          (matchstrlen 0))
                      ;; (lo savlm)
                      ;; 0 is still truthy, so the thing will run
                      (while match ;;Greek
                        (if (> match 0)
                            (let* ((strongs_code (match-string 0 savlm))
                                   (strongs_word (bible-term-get-word strongs_code))
                                   (strongs_anno
                                    (if strongs_word
                                        (concat strongs_code "-" strongs_word)
                                      strongs_code))
                                   (strongs_len (length strongs_anno))
                                   (strongs_code_len (length strongs_code))
                                   (strongs_word_len (length strongs_word)))
                              (progn
                                (setq matchstrlen strongs_code_len)
                                (insert (concat " (" strongs_code " " strongs_word ")"))

                                (let ((refstart (- (point)
                                                   strongs_len
                                                   1))
                                      (refend (+ (- (point)
                                                    strongs_len
                                                    1)
                                                 strongs_code_len)))
                                  (put-text-property refstart refend 'font-lock-face 'bible-codes)
                                  (cond ((re-match-p "^G" strongs_code)
                                         (put-text-property refstart refend 'keymap bible-mode-greek-keymap))
                                        ((re-match-p "^H" strongs_code)
                                         (put-text-property refstart refend 'keymap bible-mode-hebrew-keymap))
                                        (t
                                         nil)))
                                (let ((refstart (- (point)
                                                   strongs_word_len
                                                   1
                                                   ;; matchstrlen
                                                   ))
                                      (refend (- (point)
                                                 1)))
                                  (if (member (str2sym strongs_code)
                                              bible-strongs-always-show-codelist)
                                      (progn
                                        ;; (lo (buffer-substring refstart refend))
                                        (buffer-substring refstart refend)
                                        (put-text-property refstart refend 'font-lock-face 'bible-greek-always))
                                    (put-text-property refstart refend
                                                       'font-lock-face 'bible-greek))))))
                        (setq match (string-match "[GH][0-9]+" savlm (+ match matchstrlen)))))

                    (if (string-match "lemma.TR:.*" savlm) ;;Lemma
                        (let* ((strongs_code (match-string 0 savlm))
                               (strongs_word (bible-term-get-word strongs_code)))
                          (dolist (word (split-string strongs_code " "))
                            (setq word (replace-regexp-in-string "[.:a-zA-Z0-9]+" "" word))
                            (insert " " word)
                            (setq refstart (- (point) (length word))
                                  refend (point))
                            (put-text-property refstart refend 'font-lock-face 'bible-lemma)
                            (put-text-property refstart refend 'keymap bible-mode-lemma-keymap))))

                    (comment
                     (if (string-match "strong:H.*" savlm) ;;Hebrew
                         (let* ((strongs_code (match-string 0 savlm))
                                (strongs_word (bible-term-get-word strongs_code)))
                           (dolist (word (split-string strongs_code " "))
                             (setq iter (+ iter 1))
                             (setq word (replace-regexp-in-string "strong:" "" word))
                             (insert (if (eq iter 1) "" " ") word)
                             (setq refstart (- (point) (length word))
                                   refend (point))
                             (put-text-property refstart refend 'font-lock-face 'bible-hebrew)
                             (put-text-property refstart refend 'keymap bible-mode-hebrew-keymap))))))))
          (insert)))))

  (if (equal (dom-tag node) 'title) ;;newline at end of title (i.e. those in Psalms)
      (insert "\n"))
  (if (not bible-mode-fast-enabled)
      (redisplay))
  t)

(defun bible-search (query &optional module searchtype)
  "Queries the user for a Bible search query.
'lucene' mode requires an index to be built using the `mkfastmod' program."
  (interactive  (list (pen-ask (pen-selection) "Bible Search: ")))

  (if (> (length query) 0)
      (let* ((searchmode (or
                          searchtype
                          (completing-read "Search Mode: " '("lucene" "phrase")))))
        (bible-mode--open-search query searchmode (or module default-bible-mode-book-module)))))

(defun bible-search-lucene (query &optional module)
  (interactive  (list (pen-ask (pen-selection) "Bible Search (lucene): ")))
  ;; lucene or phrase

  (bible-mode--open-search query "lucene" (or module default-bible-mode-book-module)))

(defun bible-search-phrase (query &optional module range search-on-search)
  (interactive
   (let ((current-book-and-chap
          (let* ((tup (bible-mode-get-ref-tuple))
                 (book (bible-book-tinyname (car tup)))
                 (chap (str (cadr tup)))
                 (re (concat "\\(" book " " chap ":\\|" book "\\)")))
            re)))
     (if (>= (prefix-numeric-value current-prefix-arg) 4)
         (let ((book (fz-bible-book "Bible Search (book): "))
               (query (pen-ask (pen-selection) "Bible Search: ")))
           (list query nil book current-book-and-chap))
       (list (pen-ask (pen-selection) "Bible Search: ") nil nil current-book-and-chap))))

  (hs "bible-search-phrase" query)
  (bible-mode--open-search query "phrase" (or module bible-mode-book-module default-bible-mode-book-module) range
                           search-on-search))

(defun bible-search-mode-select-book ()
  (interactive)
  (nasb-bible)
  (bible-mode-select-book))

(defun fz-bible-book (&optional prompt)
  (setq prompt (or prompt "Book: "))
  (completing-read prompt bible-mode-book-chapters nil t))

(defun fz-bible-version ()
  (completing-read "Module: " (bible-mode--list-biblical-modules)))
(defalias 'fz-bible-translation 'fz-bible-version )
(defalias 'fz-bible-module 'fz-bible-version )

(defun fz-bible-version-shorten ()
  (bible-shorten-module-name (completing-read "Module: " (bible-mode--list-biblical-modules))))

(defun bible-shorten-module-name (module &optional nilfailure)
  (s-lowercase
   (cl-loop for tp in bible-module-map-names
            until ;; (member module (cdr tp))
            (member-similar module tp)
            ;; (member module tp)
            finally return
            (if ;; (member module (cdr tp))
                (member-similar module tp)
                ;; (member module tp)
                (cadr tp)
              (if nilfailure
                  nil
                module)))))

(defset bible-module-map-names
  '(("NASB" "nasb")
    ("KJV" "kjv")
    ("engbsb2020eb" "bsb")
    ("RLT" "rlt")
    ("ESV" "esv")))

(defun bible-mode-verse-other-version (version)
  (interactive (list (fz-bible-version)))
  (cond
   ((>= (prefix-numeric-value current-prefix-arg) 16) (let ((prefix-numeric-value nil)
                                                            (current-prefix-arg nil))
                                                        (let ((ver (sor version))
                                                              (iref (sor (bible-mode-get-link))))
                                                          (if (and version
                                                                   iref)
                                                              (sps (concat "ebible -m " version " " iref " | cvs"))))))
   ((>= (prefix-numeric-value current-prefix-arg) 4) (let ((prefix-numeric-value nil)
                                                           (current-prefix-arg nil))
                                                       (let ((ver (sor version))
                                                             (iref (sor (bible-mode-get-link))))
                                                         (if (and version
                                                                  iref)
                                                             (pen-e-sps (lm (etv (snc (concat "ebible -m " version " " iref " | cat")))))))))
   (t (let ((ver (sor version))
            (iref (sor (bible-mode-get-link))))
        (if (and version
                 iref)
            (pen-e-sps (lm (bible-mode-lookup iref version))))))))

(defun bible-mode-open-notes-for-verse (text)
  (interactive (list (thing-at-point 'line t)))
  (setq text (or text (thing-at-point 'line t)))
  (let* ((iref (bible-mode-get-link text))
         (refslug (slugify (s-replace-regexp "," " " (s-replace-regexp "-" " to " (s-replace-regexp ":" " v" iref)))))
         (dp (f-join penconfdir "documents" "bible-notes" "verse"))
         (fn (concat refslug ".org"))
         (fp (f-join dp fn)))
    (f-mkdir dp)
    (find-file fp)))

(defun bible-mode-get-notes-fp-for-verse (&optional iref)
  (interactive (list (bible-mode-get-link (thing-at-point 'line t))))
  (setq iref (or iref (bible-mode-get-link (thing-at-point 'line t))))
  (let* ((refslug (slugify (s-replace-regexp "," " " (s-replace-regexp "-" " to " (s-replace-regexp ":" " v" iref)))))
         (dp (f-join penconfdir "documents" "bible-notes" "verse"))
         (fn (concat refslug ".org"))
         (fp (f-join dp fn)))
    (f-mkdir dp)
    fp))

(defun bible-mode-search-for-verse (text)
  (interactive (list (thing-at-point 'line t)))
  (setq text (or text (thing-at-point 'line t)))
  (let* ((iref (bible-mode-get-link text))
         (refslug (slugify (s-replace-regexp "," " " (s-replace-regexp "-" " to " (s-replace-regexp ":" " v" iref)))))
         (dp (f-join penconfdir "documents" "bible-notes" "verse"))
         (fn (concat refslug ".org"))
         (fp (f-join dp fn)))

    ;; (glimpse-thing-at-point "txt" "Galatians 3")
    ;; gli -F .txt -i "Galatians 3" | v
    (f-mkdir dp)
    (find-file fp)))

(defun view-notes-fp-verse (&optional iref editor)
  (interactive (list (bible-mode-get-link (thing-at-point 'line t) t)))
  (setq iref (or iref (bible-mode-get-link (thing-at-point 'line t) t)))
  ;; (tpop (cmd "less" "-rS") (cat (bible-mode-get-notes-fp-for-verse iref)))

  (if (>= (prefix-numeric-value current-prefix-arg) 4)
      (let ((current-prefix-arg nil))
        (sps (cmd "note" iref)))
    (let ((fp (bible-mode-get-notes-fp-for-verse iref)))
      (if (sor editor)
          (tpop (cmd editor (bible-mode-get-notes-fp-for-verse iref)))
        (find-file-other-window (bible-mode-get-notes-fp-for-verse iref))))))

(defun view-notes-fp-verse-v (&optional iref editor)
  (interactive (list (bible-mode-get-link (thing-at-point 'line t))))
  (setq iref (or iref (bible-mode-get-link (thing-at-point 'line t))))
  (view-notes-fp-verse iref "v"))

;; https://www.openbible.info/labs/cross-references/search?q=1+Samuel+7%3A3

;; https://www.openbible.info/labs/cross-references/search?q=Revelation+7%3A3

(defun openbible-canonicalise-ref (iref)
  (let ((iref (bible-canonicalise-ref iref)))

    (setq iref (s-replace-regexp "^III" "3" iref))
    (setq iref (s-replace-regexp "^II" "2" iref))
    (setq iref (s-replace-regexp "^I" "1" iref))
    (setq iref (s-replace-regexp "^Revelation of John" "Revelation" iref))
    iref))

(defun bible-mode-cross-references-ext (iref)
  (interactive (list (bible-mode-get-link (thing-at-point 'line t))))
  (let ((link (concat "https://www.openbible.info/labs/cross-references/search?q=" (urlencode (openbible-canonicalise-ref iref)))))
    (message "%s" (concat "Visiting: " link))
    ;; (browse-url link)
    (let ((xrefs (list2str (scrape-bible-references (curl link t)))))
      (if (sor xrefs)
          (let ((b (nbfo
                    (concat
                     "OpenBible cross references:\n\n"
                     iref "\n"
                     xrefs))))
            (with-current-buffer b
              (org-verse-mode)
              (setq buffer-read-only t)
              (rename-buffer (format "*%s crossreferences*" iref) t))
            b)
        (message "No cross references for %s" iref)))))

(defun bible-mode-cross-references (iref)
  (interactive (list
                (let ((current-prefix-arg nil))
                  (sor (bible-verse-refs-at-point)
                       (bible-mode-get-link (thing-at-point 'line t))))))

  ;; (setq iref (snc "canonicalise-bible-ref" iref))
  (if (>= (prefix-numeric-value current-prefix-arg) 4)
      (let ((current-prefix-arg nil))
        (bible-mode-cross-references-ext iref))
    ;; (etv (snc "in-pen bible-get-cross-references | wrlp cif bible-canonicalise-cross-reference" iref))
    (let ((xrefs
           ;; (snc "in-pen bible-get-cross-references | bible-canonicalise-cross-reference | bible-show-verses | cat" iref)
           (snc "in-pen bible-get-cross-references | bible-canonicalise-cross-reference" iref)))
      (if (sor xrefs)
          (let ((b (nbfo
                    (concat
                     iref "\n"
                     xrefs))))
            (with-current-buffer b
              (org-verse-mode)
              (setq buffer-read-only t)
              (rename-buffer (format "*%s crossreferences*" iref) t))
            b)
        (message "No cross references for %s" iref)))))

(defun bible-term-greek-get (term_g_num)
  "Queries user for a Strong Greek Lexicon term."
  (interactive "sTerm: ")
  (replace-regexp-in-string (regexp-opt '("(StrongsGreek)")) "" (bible-mode--exec-diatheke term_g_num nil nil nil "StrongsGreek")))

(defun bible-term-hebrew-get (term_h_num)
  "Queries user for a Strong Hebrew Lexicon term."
  (interactive "sTerm: ")
  (replace-regexp-in-string (regexp-opt '("(StrongsHebrew)")) "" (bible-mode--exec-diatheke term_h_num nil nil nil "StrongsHebrew")))

(defun bible-term-get-word (term_code)
  (interactive "sTerm: ")
  (let* ((term_code (str term_code))
         (split_code (s-replace-regexp "." "" term_code))
         (is_greek (re-match-p "^G" term_code))
         (is_hebrew (re-match-p "^H" term_code))
         (term_code (s-replace-regexp "^[GH]" "" term_code))
         (info
          (cond
           (is_greek (bible-term-greek-get term_code))
           (is_hebrew (bible-term-hebrew-get term_code))
           (t nil)))
         (word
          ;; This isn't the main bottleneck
          (if info
              ;; (snc "sed 's/ \\+/ /g' | cut -d ' ' -f 3" (car (pen-str2lines (shut-up-buffer-string info))))
              ;; (snc "sed 's/ \\+/ /g' | cut -d ' ' -f 3" (car (pen-str2lines info)))
              (nth 2 (s-split " " (s-replace-regexp " +" " " (car (pen-str2lines info))))))))

    (if (interactive-p)
        (nbfo word 'help-mode)
      word)))

(defun strongs-greek-info (term_code)
  (let ((ret))
    (with-temp-buffer
        (bible-mode--display-term-greek term_code)
      (setq ret (buffer-string))
      (kill-buffer))
    ret))

(defun strongs-hebrew-info (term_code)
  (let ((ret))
    (with-temp-buffer
        (bible-mode--display-term-hebrew term_code)
      (setq ret (buffer-string))
      (kill-buffer))
    ret))

(defun bible-term-show-word (term_code &optional force-interactive)
  (interactive "sTerm: ")
  (let* ((term_code (str term_code))
         (split_code (s-replace-regexp "." "" term_code))
         (is_greek (re-match-p "^G" term_code))
         (is_hebrew (re-match-p "^H" term_code))
         (term_code (s-replace-regexp "^[GH]" "" term_code))
         (info
          (cond
           (is_greek (strongs-greek-info term_code))
           (is_hebrew (strongs-hebrew-info term_code))
           (t nil)))
         (word
          ;; This isn't the main bottleneck
          (if info
              ;; (snc "sed 's/ \\+/ /g' | cut -d ' ' -f 3" (car (pen-str2lines (shut-up-buffer-string info))))
              (snc "sed 's/ \\+/ /g' | cut -d ' ' -f 3" (car (pen-str2lines info))))))
    (if (or (interactive-p)
            force-interactive)
        (nbfo info 'help-mode)
      (str info))))
(defalias 'strongs-lookup 'bible-term-show-word)

;; TODO Make it so it resumes the same place
(defun bible-mode-toggle-word-study()
  "Toggles the inclusion of word study for the active `bible-mode' buffer."
  (interactive)
  (setq bible-mode-word-study-enabled (not bible-mode-word-study-enabled))
  (if (equal major-mode 'bible-search-mode)
      (bible-mode--display-search bible-mode-search-query bible-mode-search-mode)
    (bible-mode--display)))

(defun bible-random-verse-ref ()
  (interactive)
  (let* ((book (pen-snc "db-bible-book-list| sort -R | head -n 1"))
         (chapter (+ 1 (random (string-to-int (pen-snc (cmd "db-bible-book-max-chapter" book))))))
         (verse (+ 1 (random (string-to-int (pen-snc (cmd "db-bible-book-chapter-max-verse" book chapter)))))))

    (bible-mode-lookup-ref (concat book " " (str chapter) ":" (str verse)))))

(defun bible-verse-get-quote-cmd (concordance_arg)
  (cmd "nem" "fast" "ebible"
       concordance_arg
       "-m" bible-mode-book-module (bible-mode-copy-link)))

(defun bible-get-quote (&optional backticks)
  (interactive)

  ;; major-mode

  (let* ((concordance_arg
          (cond
           ((>= (prefix-numeric-value current-prefix-arg) 64) "-cac")
           ((>= (prefix-numeric-value current-prefix-arg) 16) "-ca")
           ((>= (prefix-numeric-value current-prefix-arg) 4) "-c")
           (t nil)))
         (current-prefix-arg nil))

    (tpop (bible-verse-get-quote-cmd concordance_arg)
          nil
          :x_pos "M+1"
          :y_pos "M+1"
          :width_pc 50
          :height_pc 20)))

(defun count-chars (char str)
  (let ((s (char-to-string char))
        (count 0)
        (start-pos -1))
    (while (setq start-pos (string-search s str (+ 1 start-pos)))
      (setq count (+ 1 count)))
    count))

;; Sadly, vim's "set cmdheight=1" is the smallest possible
;; height for the command/ex line.
;; https://stackoverflow.com/questions/7770413/remove-vim-bottom-line-with-mode-line-column-etc
;; But it works in neovim:
;; https://superuser.com/questions/619765/hiding-vim-command-line-when-its-not-being-used
;; So maybe I should use neovim instead of vim for this.
;; But I need to compile a new neovim
;; I still need to iron out some issues with neovim before making it the default here, but "set cmdheight=0" works
(defun tpop-fit-vim-string (sval &optional use_nvim_b)
  (let* ((s (if (stringp sval)
                sval
              (pps sval)))
         (nlines
          ;; (snc "wc -l" s)
          (count-chars ?\n s))
         (lines (string2list s))
         (maxlines (tm-window-height))
         (first_line (car lines))
         (slug (slugify first_line t))
         (longest_line_length (string-to-int (snc "longest-line-length" s))))
    (tpop
     ;; (concat "pa -E \"tf -sha -X " slug " txt | xa colvs -nls -num\"")
     (if use_nvim_b
         (concat "pa -E \"tf -sha -X " slug " txt | xa v -neovim -nls\"")
       (concat "pa -E \"tf -sha -X " slug " txt | xa v -nls -num\""))
     s
     :x_pos "M+1"
     :y_pos "M+1"
     :bg 233
     ;; +7 takes into account the vim number margin
     :width_pc (+ 7 longest_line_length)
     :height_pc
     (if use_nvim_b
         (min maxlines
              (+ 3 ;; (string-to-int nlines)
                 nlines))
       (min maxlines
            (+ 4 ;; (string-to-int nlines)
               nlines)))
     ;; 20
     :style "heavy"))
  sval)

(defun bible-mode-tpop (iref)
  (interactive (list (or (bible-mode-copy-link)
                         (read-string-hist "Bible ref: "))))

  (setq iref (pen-snc "canonicalise-bible-ref" iref))

  (let* ((concordance_arg
          (cond
           ((>= (prefix-numeric-value current-prefix-arg) 64) "-cac")
           ((>= (prefix-numeric-value current-prefix-arg) 16) "-ca")
           ((>= (prefix-numeric-value current-prefix-arg) 4) "-c")
           (t (if (and
                   (major-mode-p 'bible-mode)
                   bible-mode-word-study-enabled)
                  "-ca"
                "-c"))))
         (current-prefix-arg nil)
         (s (snc (cmd "bible-tpop-lookup"
                      concordance_arg
                      "-m" bible-mode-book-module iref))))

    (tpop-fit-vim-string s)

    ;; (tpop (cmd "nem" "fast" "ebible"
    ;;            concordance_arg
    ;;            "-m" bible-mode-book-module (bible-mode-copy-link))
    ;;       nil
    ;;       :x_pos "M+1"
    ;;       :y_pos "M+1"
    ;;       :bg 233
    ;;       :width_pc 55
    ;;       :height_pc 20
    ;;       :style "heavy")
    ))

(defun bible-mode-show-definition ()
  (interactive)
  (cond
   ;; TODO Translate Maori into English, then look up word in theological dictionary
   ;; TODO Translate theological dictionary definition into Maori
   ((string-equal "Maori" bible-mode-book-module) (call-interactively 'maori-dictionary))
   ;; TODO Use theological dictionaries
   ;; https://www.swordsearcher.com/resources.html
   (t (call-interactively 'wordnut-lookup-current-word))
   ;; (t nil)
   ))

(comment
 (defmacro closure (vars &rest body)
   ""
   (let ((assignments (-zip-lists vars (mapcar 'eval vars))))
     (tv
      `(lambda ()
         (interactive)
         (let ,assignments
           ,@body)))))

 ;; This will capture a closure lambda, which I can rerun independently
 (defmacro capture (vars &rest body)
   ""
   (let* ((assignments (-zip-lists vars (mapcar 'eval vars)))
          (f `(lambda ()
                (interactive)
                (let ,assignments
                  ,@body))))
     (tv f)
     (f)))

 (defmacro memo (vars &rest body)
   ""
   (let* ((assignments (-zip-lists vars (mapcar 'eval vars)))
          (bodyform `(let ,assignments
                       ,@body))
          (form `(dff
                  (eval
                   ',bodyform)))
          (f_sym (dff-sym bodyform))
          ;; (show_form (tv form))
          ;; idempotent (I think it is)
          (f_sym
           (if (commandp f_sym)
               f_sym
             (progn
               (tv "redefining")
               (eval form)))))

     ;; (tv f_sym)
     ;; (tv f_sym)
     ;; Hopefully, this is idempotent (I think it is)
     ;; (memoize-restore f_sym)
     (if (not (memoize-exists-p f_sym))
         (memoize f_sym))
     (tv f_sym)
     ;; does this execute the memoized version? It *SHOULD*
     `(,f_sym)))

 (defmacro unmemo (vars &rest body)
   ""
   (let* ((assignments (-zip-lists vars (mapcar 'eval vars)))
          (bodyform `(let ,assignments
                       ,@body))
          (form `(dff
                  (eval
                   ',bodyform)))
          (f_sym (dff-sym bodyform))
          ;; (show_form (tv form))
          ;; idempotent (I think it is)
          (f_sym
           (if (commandp f_sym)
               f_sym
             ;; (eval form)
             )))

     ;; (tv f_sym)
     ;; Hopefully, this is idempotent (I think it is)
     (if f_sym
         (if (memoize-exists-p f_sym)
             (memoize-restore f_sym)))
     nil
     ;; (ignore-errors (memoize f_sym))
     ;; `(,f_sym)
     ))

 ;; TODO Make the memo macro
 (defun test-memo ()
   (interactive)
   (let ((info_a "about a\nstory book")
         (info_b "about a\nmystery"))
     (unmemo (info_a info_b)
             (tv "firstrun")
             (snc "tr -s a A" (car (pen-str2lines (concat info_a info_b))))))
   (let ((info_a "about a\nstory book")
         (info_b "about a\nmystery"))
     (memo (info_a info_b)
           (tv "firstrun")
           (snc "tr -s a A" (car (pen-str2lines (concat info_a info_b))))))))

(defun bible-e-chapter-titles ()
  (interactive)
  (if (interactive-p)
      (call-interactively 'dff-e-penconf-documents-notes-ws-peniel-bible-chapter-titles-txt-)
      ;; (find-file (umn "$PEN/documents/notes/ws/peniel/Bible-chapter-titles.txt"))
    (cat "$PEN/documents/notes/ws/peniel/Bible-chapter-titles.txt")))

(defun bible-e-outlines ()
  (interactive)
  (if (interactive-p)
      (call-interactively 'dff-e-penconf-documents-notes-ws-peniel-bible-outlines-txt-)
      ;; (find-file (umn "$PEN/documents/notes/ws/peniel/Bible-outlines.txt"))
    (cat "$PEN/documents/notes/ws/peniel/Bible-outlines.txt")))

;; (memoize-restore 'dff-let-nil-let-info-a-about-a-nstory-book-info-b-about-a-nmystery-tv-firstrun-snc-tr-s-a-a-car-str2lines-concat-info-a-info-b-)
;; (memoize 'dff-let-nil-let-info-a-about-a-nstory-book-info-b-about-a-nmystery-tv-firstrun-snc-tr-s-a-a-car-str2lines-concat-info-a-info-b-)

(defun bible-mode-next-book ()
  "Pages to the next book for the active `bible-mode' buffer."
  (interactive)

  ;; bible-mode-book-chapters

  (let* ((book (car bible-mode-ref-tuple))
         (chapter (cadr bible-mode-ref-tuple))
         (verse (caddr bible-mode-ref-tuple))
         (current-book-index (-find-index (lambda (e) (string-equal book (car e))) bible-mode-book-chapters))
         ;; (next-book-chapter
         ;;  (-sum))
         )

    (+ 1 (-find-index (lambda (e) (string-equal book (car e))) bible-mode-book-chapters))

    (bible-mode--set-global-chapter (+ bible-mode-global-chapter 1))))

;; Where object-orientation is useful is with getters and setters
;; to make abstractions such as 'iterable'/arraylike
(defun current-book-number ()
  (let (;; (global-chapter bible-mode-global-chapter)
        (book (car bible-mode-ref-tuple))
        (chapter (cadr bible-mode-ref-tuple))
        (verse (caddr bible-mode-ref-tuple)))

    ;; (assoc "Leviticus" bible-mode-book-chapters)
    ;; (-find (lambda (e) (string-equal "Leviticus" (car e))) bible-mode-book-chapters)
    ;; (-find-index (lambda (e) (string-equal "Leviticus" (car e))) bible-mode-book-chapters)

    ;; Interestingly, this lambda has access to book
    (+ 1 (-find-index (lambda (e) (string-equal book (car e))) bible-mode-book-chapters))
    ;; Get the index
    ;; verse
    ))

(define-key bible-mode-map (kbd "M-t") 'bible-mode-tpop)
(define-key bible-mode-map (kbd "M-e") 'view-notes-fp-verse)
(define-key bible-mode-map (kbd "M-v") nil)
(define-key bible-mode-map (kbd "M-V") 'view-notes-fp-verse-v)
(define-key bible-mode-map (kbd "e") 'bible-mode-open-notes-for-verse)
(define-key bible-mode-map (kbd "o") 'bible-mode-verse-other-version)
(define-key bible-mode-map (kbd "d") 'bible-mode-toggle-word-study)
(define-key bible-mode-map (kbd "w") 'bible-mode-copy-link)
(define-key bible-mode-map (kbd "/") 'fz-ddgr-bibleverse)
(define-key bible-mode-map (kbd "W") 'bible-mode-copy-link-decorated)
(define-key bible-mode-map (kbd "A") 'bible-mode-copy-link-decorated-strongs)
(define-key bible-mode-map (kbd "R") 'bible-mode-copy-ref-decorated-hyperlinked)
(define-key bible-mode-map (kbd "M-w") 'bible-mode-copy-link)

(define-key bible-mode-map "n" 'bible-mode-next-chapter)
;; next title / outline would also be cool
(define-key bible-mode-map "N" 'bible-mode-next-book)
(define-key bible-mode-map "p" 'bible-mode-previous-chapter)
(define-key bible-mode-map "b" 'bible-mode-select-book)
(define-key bible-mode-map "g" 'bible-mode--display)
(define-key bible-mode-map "c" 'bible-mode-select-chapter)
(define-key bible-mode-map "s" 'bible-search-phrase)
(define-key bible-mode-map "z" 'bible-mode-fuzzy-search)
(define-key bible-mode-map "S" 'bible-search-lucene)
(define-key bible-mode-map "m" 'bible-mode-select-module)
;; (define-key bible-mode-map "x" 'bible-mode-split-display)
(define-key bible-mode-map "x" 'bible-mode-cross-references)
(define-key bible-mode-map "t" 'bible-verse-at-point-tpop)
(define-key bible-mode-map "u" 'bible-verse-menu-at-point-tpop)
(define-key bible-mode-map "l" 'bible-mode-lookup-ref)

(define-key bible-search-mode-map "s" 'bible-search-phrase)
(define-key bible-search-mode-map "z" 'bible-mode-fuzzy-search)
(define-key bible-search-mode-map "S" 'bible-search-lucene)
(define-key bible-search-mode-map "b" 'bible-search-mode-select-book)
(define-key bible-search-mode-map "x" 'bible-mode-cross-references)
(define-key bible-search-mode-map "g" nil)

(define-key bible-search-mode-map (kbd "T") 'bible-interlinear-get-word-blocks)
(define-key bible-search-mode-map (kbd "I") 'bible-open-interlinear)
(define-key bible-search-mode-map (kbd "D") 'bible-mode-show-hover-docs)

(define-key bible-search-mode-map (kbd "M-t") 'bible-mode-tpop)
(define-key bible-search-mode-map (kbd "M-e") 'view-notes-fp-verse)
(define-key bible-search-mode-map (kbd "M-v") nil)
(define-key bible-search-mode-map (kbd "M-V") 'view-notes-fp-verse-v)
(define-key bible-search-mode-map (kbd "e") 'bible-mode-open-notes-for-verse)
(define-key bible-search-mode-map (kbd "o") 'bible-mode-verse-other-version)
(define-key bible-search-mode-map (kbd "d") 'bible-mode-toggle-word-study)
(define-key bible-search-mode-map (kbd "w") 'bible-mode-copy-link)
(define-key bible-search-mode-map (kbd "/") 'fz-ddgr-bibleverse)
(define-key bible-search-mode-map (kbd "M-w") 'bible-mode-copy-link)

(define-key bible-search-mode-map (kbd "RET") 'bible-search-mode-follow-verse)

(defun bible-term-greek-at-point ()
  (interactive)
  (bible-term-greek (replace-regexp-in-string "[^0-9]*" "" (thing-at-point 'word t))))

(defun bible-term-hebrew-at-point ()
  (interactive)
  (bible-term-hebrew (replace-regexp-in-string "[a-z]+" "" (thing-at-point 'word t))))

(define-key bible-mode-greek-keymap (kbd "RET") 'bible-term-greek-at-point)
(define-key bible-mode-lemma-keymap (kbd "RET") (lambda ()(interactive)))
(define-key bible-mode-hebrew-keymap (kbd "RET") 'bible-term-hebrew-at-point)

(define-key bible-mode-greek-keymap (kbd "<mouse-1>") 'bible-term-greek-at-point)
(define-key bible-mode-lemma-keymap (kbd "<mouse-1>") (lambda ()(interactive)))
(define-key bible-mode-hebrew-keymap (kbd "<mouse-1>") 'bible-term-hebrew-at-point)

(defun bible-open-default ()
  (interactive)

  (cond
   ((>= (prefix-numeric-value current-prefix-arg) 16)
    (let ((current-prefix-arg nil ))
      (call-interactively 'bible-search-phrase-fz-history)))
   ((>= (prefix-numeric-value current-prefix-arg) 4)
    (let ((current-prefix-arg nil ))
      (call-interactively 'bible-mode-fz-history))))


  (if (selected-p)
      (call-interactively-with-prefix-and-parameters 'bible-search-phrase
                                                     (prefix-numeric-value current-prefix-arg)
                                                     (pen-selection))
    (bible-open-version default-bible-mode-book-module)))

;; (define-key global-map (kbd "H-v") 'nasb-bible)
(define-key global-map (kbd "H-v") 'bible-open-default)
;; (define-key global-map (kbd "H-v") 'rlt-bible)
(define-key bible-mode-map (kbd "v") 'bible-mode-select-module)

(defun pen-bible-set-margins ()
  ;; perfect-margin-mode doesn't work for Bible-mode.
  ;; (perfect-margin-mode 1)

  ;; I have to do it manually.
  ;; (set-window-margins (selected-window) 20 20)
  ;; But there are still issues with it.
  )
;; (add-hook 'bible-mode-hook 'pen-bible-set-margins)
(remove-hook 'bible-mode-hook 'pen-bible-set-margins)

;; (bible-mode-fuzzy-search "out of my hand")
(defun bible-mode-fuzzy-search (query)
  (interactive (list (read-string-hist "Bible fuzzy phrase search:")))
  (let* ((results
          (sor
           (if (>= (prefix-numeric-value current-prefix-arg) 4)
               (pen-snc (concat "ocif diatheke-regex-search-multi -fv " default-bible-mode-book-module " " query))
             (pen-snc (concat "ocif diatheke-regex-search-multi " query)))))
         (sel
          (if results
              (fz results nil nil "Bible fuzzy phrase search results:"))))

    (if (sor sel)
        (let ((iref
               (s-replace-regexp ": $" "" (s-replace-regexp "\\(.*[0-9]: \\).*" "\\1" sel))))
          (bible-mode-lookup-ref iref)))))

(define-key bible-mode-map (kbd "F") 'bible-mode-fast-toggle)

(defdir bible-chapter-titles-fp (umn "$PEN/documents/notes/ws/peniel/Bible-chapter-titles.txt"))
(defdir bible-passage-outlines-fp (umn "$PEN/documents/notes/ws/peniel/Bible-outlines.txt"))

;; (bible-get-chapter-title "Genesis" "30")
;; (bible-get-chapter-title "Leviticus" "6")
;; e:bible-get-chapter-title.els
(defun bible-get-chapter-title (book chapter)
  (interactive (list (read-string "Book: ")
                     (read-string "Chapter: ")))
  (with-temp-buffer
    (ignore-errors (insert-file-contents bible-chapter-titles-fp))
    (search-forward-regexp (concat "^" book))
    (search-forward-regexp (concat "\\b" (str chapter) "[,.]"))
    (beginning-of-line)
    (search-forward-regexp "\\. ")
    (let ((start (point))
          (end (progn
                 (end-of-line)
                 (point))))
      (buffer-substring start end))))

(defun bible-mode-read-chapter-aloud-kjv ()
  (interactive)
  (let ((reftuple (bible-mode-get-ref-tuple)))
    (if reftuple
        (let* ((dir "/volumes/home/shane/dump/torrents/The Holy Bible - Audio Bible - King James Version - Alexander Scourby - Voice of The Bible/")
               (booknumber (str (current-book-number)))
               (book-chapter (str (cadr bible-mode-ref-tuple)))
               (regex (concat "^0*" booknumber " .* 0*" book-chapter ".mp3"))
               (fileslisting (pen-list2str (mapcar 'f-basename (f-files dir))))
               (filename (e/grep regex fileslisting 'pcre)))
          (nw (cmd "mplayer" (f-join dir filename))
              "-d"))
      (message "Open the Bible first"))))

(defun bible-verse-margin-status ()
  (chomp (pps (bible-mode-get-ref-tuple))))

;; Why is this still slow?
;; The memoization doesn't seem to work at all.
(defun nbd-ebible-m (module iref)
  ;; (pen-snc (concat (cmd "ocif" "nbd" "ebible" "-m" module iref) " | cat"))
  (pen-esnc (concat (pen-cmd "ocif" "nbd" "ebible" "-m" module iref) " | cat")))

(comment
 (nbd-ebible-m "ESV" "Genesis 8:1"))

(defun bible-mode-show-hover-docs ()
  (interactive)
  (pen-custom-lsp-ui-doc-display
   (nbd-ebible-m bible-mode-book-module (bible-mode-copy-link))
   (bible-verse-margin-status)))

(defun bible-open-interlinear ()
  (interactive)

  ;; e:to-biblehub-book-name

  (let* ((tup (bible-mode-get-ref-tuple))
         (book-lc
          (-->
           (! downcase.car tup)
           (s-replace " " "_" it)
           (s-replace "iii_" "3_" it)
           (s-replace "ii_" "2_" it)
           (s-replace "i_" "1_" it)
           (s-replace "_of_john" "" it)
           (s-replace "song_of_solomon" "songs" it)))
         (chap (! str·cadr tup))
         (verse (! str·caddr tup))
         (url (format "https://biblehub.com/interlinear/%s/%s-%s.htm" book-lc chap verse)))
    (if (interactive-p)
        (browse-url url)
      url)))

;; ocif -i curl "https://biblehub.com/interlinear/genesis/1-1.htm" | biblehub-interlinear-get-word-blocks-pipeline | sed '${/^$/d}' | ved-move-biblehub-interlinear-block-up | ved-move-biblehub-interlinear-block-up | ved-move-biblehub-interlinear-block-up | v
(defun bible-interlinear-get-word-blocks (&optional onelined)
  (interactive)
  ;; (etv (snc "biblehub-interlinear-get-word-blocks-pipeline" (curl (bible-open-interlinear) t)))

  (if (not (>= (prefix-numeric-value current-prefix-arg) 4))
      (setq onelined t))

  (let ((result
         (snc (cmd
               (if onelined
                   "ocif")
               (if onelined
                   "apply-pipe")
               (if onelined
                   "strongs-codes-relinkify")
               (if onelined
                   "onelined")
               "get-interlinear" "-refarg" (bible-mode-get-link nil t)))))

    (if onelined
        (progn
          ;; (setq result (snc "strongs-codes-relinkify" result))
          (etv result 'org-mode))
      (etv result 'text-mode))))

(defset bible-mode-commentaries
  '(
    ("Precept Austin" "austin")

    ("Barnes' Notes" "barnes")
    ("Benson Commentary" "benson")
    ("Biblical Illustrator" "illustrator")
    ("Cambridge Bible for Schools and Colleges" "cambridge")
    ("Clarke's Commentary" "clarke")
    ("Darby's Bible Synopsis" "darby")
    ("Expositor's Bible Commentary" "expositors")
    ("Expositor's Dictionary of Texts" "edt")
    ("Geneva Study Bible" "gsb")
    ("Gill's Bible Exposition" "gill")
    ("Gray's Concise Bible Commentary" "gray")
    ("Guzik Bible Commentary" "guzik")
    ("Jamieson-Fausset-Brown" "jfb")
    ("Kingcomments Bible Studies" "king-en")
    ("Lange Commentary on the Holy Scriptures" "lange")
    ("MacLaren Expositions Of Holy Scripture" "maclaren")
    ("Matthew Henry Concise" "mhc")
    ("Matthew Henry Full" "mhcw")
    ("Matthew Poole's Commentary" "poole")
    ("Pulpit Commentary" "pulpit")
    ("Pulpit Homiletics" "homiletics")
    ("Sermon Bible - Nicoll" "sermon")
    ("Scofield Reference Notes" "sco")
    ("Through the Bible Day by Day - Meyer" "ttb")
    ("Treasury of Scripture Knowledge" "tsk")
    ("Wesley's Notes" "wes")))

(defun bible-open-commentary ()
  (interactive)
  (let* ((tup (bible-mode-get-ref-tuple))
         (commentary (fz (mapcar (lambda (e) (list (second e) (first e))) bible-mode-commentaries)
                         nil nil  "commentary: "))
         (book-lc
          (-->
           (! downcase·car tup)
           (s-replace " " "_" it)
           (s-replace "iii_" "3_" it)
           (s-replace "ii_" "2_" it)
           (s-replace "i_" "1_" it)))
         (chap (! str·cadr tup))
         (verse (! str·caddr tup)))

    ;; (w3m (format "https://biblehub.com/commentaries/%s/%s/%s-%s.htm" commentary book-lc chap verse))
    (cond
     ((s-matches? "austin" commentary)
      ;; preceptaustin.org has varying formats for urls corresponding to book chapter
      ;; TODO So I need to try to encode their differences here
      (w3m (format "https://www.preceptaustin.org/%s-%s-commentary#%s:%s" book-lc chap chap verse)))
     (t (w3m (format "https://biblehub.com/commentaries/%s/%s/%s.htm" commentary book-lc chap))))))

;; TODO If I can, make it so I can fuzzy search the annotations
;; e:$EMACSD/pen.el/src/pen-completing-read.el

(defun bible-fz-chapter-titles-go ()
  (interactive)
  (! fz·pen-str2lines·e/cat bible-chapter-titles-fp))

(defun bible-fz-passage-outlines-go ()
  (interactive)
  (! fz·pen-str2lines·e/cat bible-passage-outlines-fp))

(defun bible-doc--make-request nil
  "Request the Bibl documentation."
  (and (not track-mouse) lsp-ui-doc-show-with-mouse (setq-local track-mouse t))
  (when (and lsp-ui-doc-show-with-cursor
             (not (memq this-command lsp-ui-doc--ignore-commands))

             ;; (not (bound-and-true-p lsp-ui-peek-mode))
             (if (inside-docker-p)
             (universal-sidecar-visible-p))

             ;; (lsp--capability "hoverProvider")
             )

    (-if-let (bounds (or (and (symbol-at-point) (bounds-of-thing-at-point 'symbol))
                         (and (looking-at "[[:graph:]]") (cons (point) (1+ (point))))))
        (unless (equal lsp-ui-doc--bounds bounds)
          (lsp-ui-doc--hide-frame)
          (lsp-ui-util-safe-kill-timer lsp-ui-doc--timer)
          (setq lsp-ui-doc--timer
                (run-with-idle-timer
                 lsp-ui-doc-delay nil
                 (let ((buf (current-buffer)))
                   (lambda nil
                     (when (equal buf (current-buffer))
                       (lsp-request-async
                        "textDocument/hover"
                        (lsp--text-document-position-params)
                        (lambda (hover)
                          (when (equal buf (current-buffer))
                            (lsp-ui-doc--callback hover bounds (current-buffer))))
                        :mode 'tick
                        :cancel-token :lsp-ui-doc-hover)))))))
      (lsp-ui-doc--hide-frame))))

(defun bible-mode-update-docs ()
  (interactive)
  (if (and (eq major-mode 'bible-mode)
           (not bible-mode-fast-enabled))
      (progn
        ;; This sets the variable first
        (bible-mode-get-link)

        ;; These two need to both be asynchronous
        (if (inside-docker-p)
        (universal-sidecar-refresh))
        (bible-mode-show-hover-docs))))

(defun bible-mode-sidecar-show ()
  (interactive)
  (if (and (eq major-mode 'bible-mode))
      (progn
        (universal-sidecar-on)

        ;; This sets the variable first
        (bible-mode-get-link)

        ;; These two need to both be asynchronous
        (universal-sidecar-refresh))))

(defun bible-get-verse-with-strongs ()
  (interactive)

  (let ((result
         (snc (cmd
               "ocif"
               "apply-pipe"
               "strongs-codes-relinkify"
               "apply-pipe"
               "biblegateway-relinkify"
               "onelined"
               "nod"
               "with-anno"
               "-a"
               "sout"
               ;; (s-lowercase bible-mode-book-module)
               "nasb"
               (bible-mode-get-link nil t)))))

    (progn
      ;; (setq result (snc "strongs-codes-relinkify" result))
      (etv result 'org-mode))))

(define-key bible-mode-map (kbd "O") 'bible-mode-sidecar-show)
(define-key bible-mode-map (kbd "r") 'bible-mode-update-docs)
(define-key bible-mode-map (kbd "D") 'bible-mode-show-hover-docs)
(define-key bible-mode-map (kbd "I") 'bible-open-interlinear)
(define-key bible-mode-map (kbd "Y") 'bible-open-commentary)
(define-key bible-mode-map (kbd "T") 'bible-interlinear-get-word-blocks)
(define-key bible-mode-map (kbd "C") 'bible-get-verse-with-strongs)
(define-key bible-mode-map (kbd "K") 'bible-mode-read-chapter-aloud-kjv)
(define-key bible-mode-map (kbd "M") 'magit-toggle-margin)

(add-hook 'changed-line-hook #'bible-mode-update-docs)
;; (remove-hook 'changed-line-hook #'bible-mode-update-docs)

;; nadvice - proc is the original function, passed in. do not modify
(defun bible-mode--set-global-chapter-around-advice (proc &rest args)
  (let ((res (apply proc args)))
    (bible-mode-update-docs)
    res))
(advice-add 'bible-mode--set-global-chapter :around #'bible-mode--set-global-chapter-around-advice)
;; (advice-remove 'bible-mode--set-global-chapter #'bible-mode--set-global-chapter-around-advice)

;; (add-hook 'changed-line-hook #'universal-sidecar-refresh)
;; (remove-hook 'changed-line-hook #'universal-sidecar-refresh)

(defun bible-search-mode-follow-verse ()
  "Follows the hovered verse in a `bible-search-mode' buffer,
creating a new `bible-mode' buffer positioned at the specified verse."
  (interactive)
  (let* (
         (text (thing-at-point 'line t))
         book
         chapter
         verse)

    (string-match ".+ [0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:" text)
    (setq text (match-string 0 text))

    (string-match " [0-9]?[0-9]?[0-9]?:" text)
    (setq chapter (replace-regexp-in-string "[^0-9]" "" (match-string 0 text)))

    (string-match ":[0-9]?[0-9]?[0-9]?" text)
    (setq verse (replace-regexp-in-string "[^0-9]" "" (match-string 0 text)))
    (setq book (replace-regexp-in-string "[ ][0-9]?[0-9]?[0-9]?:[0-9]?[0-9]?[0-9]?:$" "" text))

    (setq book (bible-book-keyname book))

    (bible-open (+ (bible-mode--get-book-global-chapter book) (string-to-number chapter)) (string-to-number verse))))

(define-key bible-mode-map (kbd "M-?") 'helm-regex-bible-search)
(define-key bible-search-mode-map (kbd "M-?") 'helm-regex-bible-search)

(defset bible-mode-book-chapters-visible
  (mapcar (lambda (tp) (let ((book (car tp))
                             (chaps (cadr tp)))
                         (list (concat book " (1-" (str chaps) ")")
                               chaps)))
          bible-mode-book-chapters))

;; TODO Make it so the number of chapters is visible

(defun bible-mode-select-book()
  "Queries user to select a new book and chapter for the current `bible-mode' buffer."
  (interactive)
  (let* (
         (chapterData (assoc (completing-read "Book: " bible-mode-book-chapters-visible nil t) bible-mode-book-chapters-visible))
         (chapterData (list (s-replace-regexp " (.*" "" (nth 0 chapterData))
                            (nth 1 chapterData)))
         (bookChapter (bible-mode--get-book-global-chapter (nth 0 chapterData)))
         (chapter (if bookChapter (string-to-number (completing-read "Chapter: " (bible-mode--list-number-range 1 (nth 1 chapterData)) nil t)))))
    (if chapter
        (bible-mode--set-global-chapter (+ bookChapter chapter)))))

(defset bible-mode-book-chapters-visible
  (mapcar (lambda (tp) (let ((book (car tp))
                             (chaps (cadr tp)))
                         (list (concat book " (1-" (str chaps) ")")
                               chaps)))
          bible-mode-book-chapters))

;; TODO Make it so the number of verses for each chapter is visible

(defun bible-mode-select-chapter()
  "Queries user to select a new chapter for the current `bible-mode' buffer."
  (interactive)
  (let* (
         (chapterData (assoc (bible-mode--get-current-book) bible-mode-book-chapters))
         (bookChapter (bible-mode--get-book-global-chapter (nth 0 chapterData)))
         (chapter (if bookChapter (string-to-number (completing-read "Chapter: " (bible-mode--list-number-range 1 (nth 1 chapterData)) nil t)))))
    (if chapter
        (bible-mode--set-global-chapter (+ bookChapter chapter)))))


(defun bible-mode--open-term-greek-tpop (term)
  "Opens a buffer of the Strong Greek TERM's definition"
  (let
      ((buf (get-buffer-create (concat "*bible-term-greek-" term "*")))

       (content
        (replace-regexp-in-string (regexp-opt '("(StrongsGreek)")) "" (bible-mode--exec-diatheke term nil nil nil "StrongsGreek"))))
    (tpop-fit-vim-string content)
    nil))

;; (defalias 'bible-mode--open-term-greek 'bible-mode--open-term-greek-tpop)

(defun bible-mode--open-term-hebrew-tpop (term)
  "Opens a buffer of the Strong Hebrew TERM's definition"

  (let ((gparg (prefix-numeric-value current-prefix-arg))
        (current-prefix-arg nil))
    (if (>= gparg 4)
        (bible-mode--open-term-hebrew term)

      (let
          ((buf (get-buffer-create (concat "*bible-term-hebrew-" term "*")))

           (content
            (replace-regexp-in-string (regexp-opt '("(StrongsHebrew)")) "" (bible-mode--exec-diatheke term nil nil nil "StrongsHebrew"))))
        (tpop-fit-vim-string content))))
  nil)

(defun listify-string (s)
  (pen-eval-string
   (concat
    "'("
    s
    ")")))

(defun extract-john-refs ()
  (listify-string
   (snc "cat /volumes/home/shane/var/smulliga/source/git/semiosis/thoughts-on-theology/README.org | rosie-bibleverseref-grep \"( { bibleverseref.john_name \\\" \\\" bibleverseref.chapter_verses } / { bibleverseref.john_name \\\" \\\" bibleverseref.chapter_set } )\" -o sexp")))

(defun extract-john-refs-mix-str ()
  (interactive)
  (snc
   "ocif run-twice-and-mix-stdout-and-stderr-vanilla.bb \"$(nsfa bash -c 'cat /volumes/home/shane/var/smulliga/source/git/semiosis/thoughts-on-theology/README.org | catnap 0 | rosie-bibleverseref-grep \"( { bibleverseref.john_name \\\" \\\" bibleverseref.chapter_verses } / { bibleverseref.john_name \\\" \\\" bibleverseref.chapter_set } )\" -a -o sexp')\""))

(defun extract-john-refs-out ()
  (listify-string
   (snc
    "ocif run-twice-and-mix-stdout-and-stderr-vanilla.bb \"$(nsfa bash -c 'cat /volumes/home/shane/var/smulliga/source/git/semiosis/thoughts-on-theology/README.org | catnap 0 | rosie-bibleverseref-grep \"( { bibleverseref.john_name \\\" \\\" bibleverseref.chapter_verses } / { bibleverseref.john_name \\\" \\\" bibleverseref.chapter_set } )\" -a -o sexp')\" | grep OUT: | sed \"s/^OUT://\"")))

(defun get-haystacks-and-findstrs-from-rosie-grep-sexp (s)
  (let* ((sexps (if (stringp s)
                    (listify-string s)
                  s))
         (sexps
          (mapcar (lambda (e)
                    (let ((haystack
                           (cadddr e))
                          (findstr
                           (cadddr (car (cddddr e)))))
                      (list haystack findstr)))
                  sexps)))
    (pen-list2str (-flatten sexps))))

;; Rather than use the rosie byte positions, I think I'll just remove the length of the match/findstr from the end of the haystack
(defun substring-bytes (s from to)
  "Substring but counts in bytes rather than chars"
  (with-temp-buffer
    (insert s)
    (let ((frompos (progn
                     (goto-byte from)
                     (point)))
          (topos (progn
                   (goto-byte to)
                   (point))))
      (buffer-substring frompos topos))))

(defun get-pretext-and-findstrs-from-rosie-grep-sexp (s)
  (let* ((sexps (if (stringp s)
                    (listify-string s)
                  s))
         (sexps
          (mapcar (lambda (e)
                    (let ((haystack
                           (cadddr e))
                          ;; (findloc
                          ;;  (cadr (car (cddddr e))))
                          (findstr
                           (cadddr (car (cddddr e)))))
                      ;; The bytes stuff is still not perfect
                      ;; (list (substring-bytes haystack 0 findloc) findstr)
                      (list
                       (substring haystack 0 (- (length haystack)
                                                (length findstr)))
                       findstr)))
                  sexps)))
    (pen-list2str (-flatten sexps))))

(defun test-extract-john-refs ()
  (interactive)
  (nbfs (get-haystacks-and-findstrs-from-rosie-grep-sexp (extract-john-refs-out)) "RPL refs John" 'emacs-lisp-mode))

(defun test-extract-john-refs-pretext-findstr ()
  (interactive)
  (nbfs (get-pretext-and-findstrs-from-rosie-grep-sexp (extract-john-refs-out)) "RPL refs John" 'emacs-lisp-mode))

(defun test-extract-john-refs-for-grep ()
  (interactive)
  (let* ((linenums
          (mapcar 'string-to-int
                  (str2lines
                   (snc "cat -n | erase-starting-whitespace | grep -P \"^[0-9]+\\tOUT:\" | sed \"s/^\\([0-9]\\+\\)\\t.*/\\1/\"" (extract-john-refs-mix-str)))))
         ;; (numbered (str2lines mix))
         )
    (tv (pps linenums))
    (nbfs (get-pretext-and-findstrs-from-rosie-grep-sexp (extract-john-refs-out)) "RPL refs John" 'emacs-lisp-mode)))

;; Once I get the grep results, put them into `ead -j`
;; ead -j

;; ead :type | grep -v ":type '" | ead -j

(defun test-extract-john-sexps ()
  (interactive)
  (etv
   (pps
    (extract-john-refs-out))))

;; (substring"  *[[https://www.biblegateway.com/passage/?search=1%20John%205%3A1-2&version=ESV][I John 5:1-2" 0 83)

;; TODO Produce a bunch of sexps
;; I want for each tuple:
;; - Line number
;;   - Get this from output of e:run-twice-and-mix-stdout-and-stderr-vanilla.bb
;; - Haystack
;; - Match/findstr
;; - Column number

;; (bible-verse-ref-p "John 1:1")
(defun bible-verse-book-p (s &optional anywhere)
  (if anywhere
      (pen-snq "bible-verse-book-p -anywhere" s)
    (pen-snq "bible-verse-book-p" s)))

;; (bible-verse-book-p "John")
(defun bible-verse-ref-p (s &optional anywhere)
  (if anywhere
      (pen-snq "bible-verse-ref-p -anywhere" s)
    (pen-snq "bible-verse-ref-p" s)))

(defun bible-verse-refs-on-line ()
  (let* ((line (current-line-string)))
    (str2lines (snc "scrape-bible-references" line))))

;; TODO Make line permutations first
(defun bible-verse-refs-at-point (&optional or-from-line)
  (let* (
         ;;  | pen-sort line-length
         (refs (bible-verse-refs-on-line))
         (found nil))
    (dolist (iref refs)
      (setq found (or found (regex-at-point iref t))))

    (if found
        found
      (if or-from-line (car refs)))))

(defun bible-verse-ref-at-point-p (&optional anywhere)
  (let* ((line (current-line-string)))
    (bible-verse-ref-p line anywhere)))

(defun bible-verse-at-point-tpop ()
  (interactive)
  (bible-mode-tpop (or (bible-verse-refs-at-point)
                       (bible-verse-refs-at-point t))))

(defun go-tobible-verse-at-point ()
  (interactive)
  (bible-mode-tpop (bible-verse-refs-at-point)))

;; I want to be able to choose what to do with a verse reference
;; e.g. bring up cross references
(defun bible-verse-menu-at-point-tpop ()
  (interactive)
  ;; For the time being, just use fzf
  (let* ((iref (bible-verse-refs-at-point))
         ;; It would be nicer to expand the list of verses,
         ;; rather than simply try to get the first one
         (iref (s-replace-regexp "[-,].*" "" iref))
         (command
          (fz '(bible-mode-cross-references
                bible-mode-cross-references-ext)
              nil nil (concat iref ":"))))
    (if (sor command)
        (apply (intern command) (list (bible-verse-refs-at-point))))))

(defun fz-ddgr-bibleverse (query)
  (interactive (list (read-string-hist "fz-ddgr-bibleverse: " nil nil nil nil t)))

  (let* ((results ;; (ddgr (pen-cmd-f "site:https://biblegateway.com/passage/?search" query))
          (ddgr (pen-cmd-f "bible gateway passage" query)))
         (urls (mapcar 'car results))

         ;; Before working on the cache, make sure pen-snc etc is working properly
         (pagerefs
          (eval
           (cache
            `(-flatten (mapcar (lambda (url) (! str2lines·pen-snc (concat (pen-cmd "ocif" "curl" "-s" url) " | scrape-bible-references -v"))) ',urls))))
          ;; (-flatten (mapcar (lambda (url) (str2lines (pen-snc (concat (pen-cmd "ocif" "curl" "-s" url) " | scrape-bible-references -v")))) urls))
          )

         ;; (pagerefs
         ;;  (tv (cache
         ;;       `(-flatten (mapcar (lambda (url) (str2lines (pen-snc (concat (pen-cmd "ocif" "curl" "-s" url) " | scrape-bible-references -v")))) ',urls))))
         ;;  ;; (-flatten (mapcar (lambda (url) (str2lines (pen-snc (concat (pen-cmd "ocif" "curl" "-s" url) " | scrape-bible-references -v")))) urls))
         ;;  )

         (refs
          ;; (eval
          ;;  (cache
          ;;   `(str2lines (pen-snc "scrape-bible-references -v | wrlp canonicalise-bible-ref"
          ;;                        (list2str
          ;;                         (-flatten
          ;;                          (mapcar (lambda (e)
          ;;                                    (list
          ;;                                     (urldecode (first e))
          ;;                                     (second e)))
          ;;                                  ',results)))))))
          (str2lines (pen-snc "scrape-bible-references -v | wrlp canonicalise-bible-ref"
                              (! list2str·-flatten
                                (mapcar (lambda (e)
                                          (list
                                           (! urldecode·first e)
                                           (second e)))
                                        results)))))
         ;; Extract the verse references from the page titles? from the results or from the urls? or from the pages?
         ;; Start with the page titles and urls.
         (iref (fz (append (mapcar (lambda (iref) (list iref "from search results")) refs)
                          (-filter (lambda (e) (car e))
                                   (mapcar (lambda (pgref) (list (sor pgref) "from page contents"))
                                           ;; (tv pagerefs :pp 'list2str)
                                           pagerefs)))
                  nil nil "fz-ddgr-bibleverse: ")))
    (if (not (string-blank-p iref))
        (bible-mode-lookup-ref iref))))

(define-derived-mode interlinear-org-mode org-strippeddown-mode "InterlinearOrg")

;; Like scanf, I guess
(comment
 (format-extract "%s %d:%d" "Genesis 1:1"))
(defun format-extract (format data)
  "Like the opposite of printf. Extract data from a string based on a pattern."

  
  )

(defun interlinear-org-viewer (&optional iref)
  (interactive)
  (setq iref (sor iref "Genesis 1:1"))
  (let ((cb (new-buffer (snc (format "int %s | cat" iref)) "*InterlinarOrg*" 'interlinear-org-mode)))
    (with-current-buffer cb
      (read-only-mode t)
      (make-local-variable 'book)
      (make-local-variable 'chapter)
      (make-local-variable 'verse)

      (setq bible-intl-book "Genesis")
      (setq bible-intl-chapter 1)
      (setq bible-intl-verse 1))))

(defun bible-intl-next-chapter ()
  (interactive)
  (setq bible-intl-chapter (+ 1 bible-intl-chapter))
  ;; bible-mode-book-chapters
  )

(defun bible-intl-next-verse ()
  (interactive)
  (bible-intl-goto-verse bible-intl-book bible-intl-chapter (+ 1 bible-intl-verse)))

(defun bible-intl-prev-verse ()
  (interactive)
  (bible-intl-goto-verse bible-intl-book bible-intl-chapter (- bible-intl-verse 1)))
  
  ;; bible-mode-book-chapters)

(defun bible-intl-goto-verse (book chapter verse)
  (interactive (list (fz-bible-book)
                     (read-number "Chapter: ")
                     (read-number "Verse: ")))
  ;; bible-mode-book-chapters

  (let* ((ref (format "%s %d:%d" book chapter verse)))
    (if (not (major-mode-p 'interlinear-org-mode))
        (interlinear-org-viewer ref)
      (progn
        (setq bible-intl-book book)
        (setq bible-intl-chapter chapter)
        (setq bible-intl-verse verse)
        (read-only-mode -1)
        (erase-buffer)
        (insert (snc (format "int %s | cat" ref)))
        (read-only-mode t)
        (beginning-of-buffer)))))

(defun bible-intl-update ()
  (interactive)

  (if (major-mode-p 'interlinear-org-mode)
      (let* ((ref (format "%s %d:%d" bible-intl-book bible-intl-chapter bible-intl-verse)))
        (snc (format "upd int %s | cat" ref))
        (interlinear-org-viewer ref))))

(defun bible-intl-quit ()
  (interactive)

  (if (major-mode-p 'interlinear-org-mode)
      (kill-buffer)))

(define-key interlinear-org-mode-map (kbd "n") 'bible-intl-next-verse)
(define-key interlinear-org-mode-map (kbd "p") 'bible-intl-prev-verse)
(define-key interlinear-org-mode-map (kbd "u") 'bible-intl-update)
(define-key interlinear-org-mode-map (kbd "q") 'bible-intl-quit)

(provide 'pen-bible-mode)
