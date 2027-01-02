(require 'calc)
(calc-load-everything)

;; (setq calc-show-banner nil)
(setq calc-show-banner t)

;; The prefix "C-x *" is actually a real pain. It disrupts the chord progression.
;; M-8 M-3 q - quick-calc
(global-set-key (kbd "M-8 M-3") 'calc-dispatch)

(defun calc-full-help ()
  (interactive)
  (tpop-fit-vim-string
   (with-output-to-string
     (princ "GNU Emacs Calculator.\n")
     (princ "  By Dave Gillespie.\n")
     (princ (format "  %s\n\n" emacs-copyright))
     (princ (format-message "Type `h s' for a more detailed summary.\n"))
     (princ (format-message
             "Or type `h i' to read the full Calc manual on-line.\n\n"))
     (princ "Basic keys:\n")
     (let* ((calc-full-help-flag t))
       (mapc (lambda (x)
               (princ (format
                       "  %s\n"
                       (substitute-command-keys x))))
	         (nreverse (cdr (reverse (cdr (calc-help))))))
       (mapc (lambda (prefix)
               (let ((msgs (ignore-errors (funcall prefix))))
                 (if (car msgs)
                     (princ
                      (if (eq (nth 2 msgs) ?v)
                          (format-message
                           "\n`v' or `V' prefix (vector/matrix) keys: \n")
                        (if (nth 2 msgs)
                            (format-message
                             "\n`%c' prefix (%s) keys:\n"
                             (nth 2 msgs)
                             (or (cdr (assq (nth 2 msgs)
                                            calc-help-long-names))
                                 (nth 1 msgs)))
                          (format "\n%s-modified keys:\n"
                                  (capitalize (nth 1 msgs)))))))
                 (mapcar (lambda (x)
                           (princ (format
                                   "  %s\n"
                                   (substitute-command-keys x))))
                         (car msgs))))
	         '(calc-inverse-prefix-help
	           calc-hyperbolic-prefix-help
	           calc-inv-hyp-prefix-help
               calc-option-prefix-help
	           calc-a-prefix-help
	           calc-b-prefix-help
	           calc-c-prefix-help
	           calc-d-prefix-help
	           calc-f-prefix-help
	           calc-g-prefix-help
	           calc-h-prefix-help
	           calc-j-prefix-help
	           calc-k-prefix-help
	           calc-l-prefix-help
	           calc-m-prefix-help
	           calc-r-prefix-help
	           calc-s-prefix-help
	           calc-t-prefix-help
	           calc-u-prefix-help
	           calc-v-prefix-help
	           calc-shift-Y-prefix-help
	           calc-shift-Z-prefix-help
	           calc-z-prefix-help)))
     (help-print-return-message))))

(defun calc-help-for-help (arg)
  "You have typed \\`h', the Calc help character.  Type a Help option:

\\`B'  calc-describe-bindings.  Display a table of all key bindings.
\\`H'  calc-full-help.  Display all \\`?' key messages at once.

\\`I'  calc-info.  Read the Calc manual using the Info system.
\\`T'  calc-tutorial.  Read the Calc tutorial using the Info system.
\\`S'  calc-info-summary.  Read the Calc summary using the Info system.

\\`C'  calc-describe-key-briefly.  Look up the command name for a given key.
\\`K'  calc-describe-key.  Look up a key's documentation in the manual.
\\`F'  calc-describe-function.  Look up a function's documentation in the manual.
\\`V'  calc-describe-variable.  Look up a variable's documentation in the manual.

\\`N'  calc-view-news.  Display Calc history of changes.

\\`C-c'  Describe conditions for copying Calc.
\\`C-d'  Describe how you can get a new copy of Calc or report a bug.
\\`C-w'  Describe how there is no warranty for Calc."
  (interactive "P")
  (if calc-dispatch-help
      (let (key)
	(save-window-excursion
	  (describe-function 'calc-help-for-help)
	  (select-window (get-buffer-window "*Help*"))
      (tpop-fit-vim-string (buffer-string))
      (kill-buffer)
	  (while (progn
		       (message "Calc Help options: Help, Info, ...  press SPC, DEL to scroll, C-g to cancel")
		       (memq (setq key (read-event))
			         '(?  ?\C-h ?\C-? ?\C-v ?\M-v)))
	    (condition-case nil
		    (if (memq key '(? ?\C-v))
		        (scroll-up)
		      (scroll-down))
	      (error (beep)))))
	(calc-unread-command key)
	(calc-help-prefix nil))
    (let ((calc-dispatch-help t))
      (calc-help-prefix arg))))


(defun calc-edit-scratch ()
  (interactive)
  (if (>= (prefix-numeric-value current-prefix-arg) 4)
      (calc)
    (progn
      (if (f-exists-p "/root/notes/ws/emacs-calc/scratch.org")
          (find-file "/root/notes/ws/emacs-calc/scratch.org")
        (scratch-buffer))
      (calc))))

(defun calc-dispatch-around-advice (proc &rest args)
  (setq current-prefix-arg '(4))        ; C-u
  (let ((res (apply proc args)))
    res))
(advice-add 'calc-dispatch :around #'calc-dispatch-around-advice)
(advice-remove 'calc-dispatch #'calc-dispatch-around-advice)

(defun pen-calc-clear-stack ()
  (interactive)
  (calc-pop 0))

(defun calc-refresh (&optional align)
  (interactive)
  (and (derived-mode-p 'calc-mode)
       (not calc-executing-macro)
       (let* ((inhibit-read-only t)
              (save-point (point))
              (save-mark (ignore-errors (mark)))
              (save-aligned (looking-at "\\.$"))
              (thing calc-stack)
              (calc-any-evaltos nil))
         (setq calc-any-selections nil)
         (erase-buffer)
         (when calc-show-banner
           (calc--header-line "Calc" "Ca"
                              (* 2 (/ (window-width) 3)) -3))
         (while thing
           (goto-char (point-min))
           (insert (math-format-stack-value (car thing)) "\n")
           (setq thing (cdr thing)))
         (calc-renumber-stack)
         (if calc-display-dirty
             (calc-wrapper (setq calc-display-dirty nil)))
         (and calc-any-evaltos calc-auto-recompute
              (calc-wrapper (calc-refresh-evaltos)))
         (if (or align save-aligned)
             (calc-align-stack-window)
           (goto-char save-point))
         (if save-mark (set-mark save-mark))))
  (and calc-embedded-info (not (derived-mode-p 'calc-mode))
       (with-current-buffer (aref calc-embedded-info 1)
         (calc-refresh align)))
  (setq calc-refresh-count (1+ calc-refresh-count)))

(define-derived-mode calc-trail-mode fundamental-mode "Calc Trail"
  "Calc Trail mode.
This mode is used by the *Calc Trail* buffer, which records all results
obtained by the GNU Emacs Calculator.

Calculator commands beginning with the t key are used to manipulate
the Trail.

This buffer uses the same key map as the *Calculator* buffer; calculator
commands given here will actually operate on the *Calculator* stack."
  (setq truncate-lines t)
  (setq buffer-read-only t)
  (make-local-variable 'overlay-arrow-position)
  (make-local-variable 'overlay-arrow-string)
  (when calc-show-banner
    (calc--header-line "Trail" "Tr"
                       (/ (window-width) 3) -3)))

(define-key calc-mode-map (kbd "d k") 'pen-calc-clear-stack)


(comment
 ;; [[info:calc#Lisp Definitions][Emacs Info: calc#Lisp Definitions]]
 (defmath dayssince (d)
   (pen-snc (cmd "days-since" "2022-04-02"))
   ;; (if (> n 0)
   ;;     (* n (myfact (1- n)))
   ;;   1)
   )

 (defun calcFunc-incmonth (date &optional step)
   (or step (setq step 1))
   (and (math-messy-integerp step) (setq step (math-trunc step)))
   (or (math-integerp step) (math-reject-arg step 'integerp))
   (let* ((dt (math-date-to-dt date))
          (year (car dt))
          (month (math-add (1- (nth 1 dt)) step))
          (extra (calcFunc-idiv month 12))
          (day (nth 2 dt)))
     (setq month (1+ (math-sub month (math-mul extra 12)))
           year (math-add year extra)
           day (min day (math-days-in-month year month)))
     (and (math-posp (car dt)) (not (math-posp year))
          (setq year (math-sub year 1))) ; did we go past the year zero?
     (and (math-negp (car dt)) (not (math-negp year))
          (setq year (math-add year 1)))
     (list 'date (math-dt-to-date
                  (cons year (cons month (cons day (cdr (cdr (cdr dt)))))))))))

(provide 'pen-calc)
