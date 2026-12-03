(require 'comint)
(require 'comint-intercept)
(require 'comint-hyperlink)
(require 'comint-histories)
(require 'helm-comint)
(require 'comint-mime)
(require 'coterm)

(advice-add 'shell :around 'coterm-apply)

;; I don't think I really want this. I like to keep my emacs system pure
;; (require 'comint-intercept)
;; (setq comint-intercept-term-commands
;;       '("top" "less"))

(require 'ansi-color)
(setq ansi-color-for-comint-mode t)
;; Interestingly, making it nil would still present the ansi code unrendered
;; (setq ansi-color-for-comint-mode nil)

(defun pen-comint-bol ()
  (interactive)

  ;; Don't use eshell-bol in this function
  ;; or eshell-bol will become recursive
  ;; (defun eshell-bol ()
  ;; (pen-comint-bol))

  (cond
   ;; Widgets mess with j:beginning-of-line
   ;; e.g. j:widget-example
   ;; Numbers: count to three below
   ;; + - three
   ;; + - three
   ;; +
   ((widget-at-point (point))
    (let ((startpt (point)))
      (beginning-of-line)
      ;; If it hasn't moved, then move it
      (if (eq (point) startpt)

          (if (string-equal (chomp (thing-at-point 'line))
                            (str (buffer-substring (point) (pos-eol))))
              nil)
        ;; body
        )))

   ((derived-mode-p 'comint-mode)
    ;; (comint-bol)

    (let ((startpt (point))
          ;; (comint-use-prompt-regexp t)
          ;; Really need to derive this from scraping the line
          ;; (comint-prompt-regexp "^.*[»#\\$] ")
          ;; Don't use the backslash as a prompt marker.
          ;; or it will break in this instance:
          ;;  $PEN/documents/notes:master λ# sps o Music\ Data\ Base.xls
          ;; (comint-prompt-regexp "^.*[»#$] ")
          )
      ;; (call-interactively 'term-bol)
      (call-interactively 'comint-bol)
      (if (eq startpt (point))
          (beginning-of-line-force))))

   ((derived-mode-p 'vterm-mode)
    (vterm-send-C-a))

   ((derived-mode-p 'eshell-mode)

    (let ((startpt (point))
          (comint-use-prompt-regexp t)
          ;; Really need to derive this from scraping the line
          ;; (comint-prompt-regexp "^.*[»#\\$] ")
          ;; Don't use the backslash as a prompt marker.
          ;; or it will break in this instance:
          ;;  $PEN/documents/notes:master λ# sps o Music\ Data\ Base.xls
          (comint-prompt-regexp "^.*[»#$] "))
      ;; (call-interactively 'term-bol)
      (call-interactively 'comint-bol)
      (if (eq startpt (point))
          (beginning-of-line)))

    ;; (eshell-bol)
    )

   ;; ((and (derived-mode-p 'term-mode)
   ;;       (minor-mode-enabled term-char-mode)
   ;;       ;; (term-in-char-mode)
   ;;       ;; (term-in-line-mode)
   ;;       )
   ;;  (let ((pos
   ;;         (save-excursion-and-region-reliably
   ;;          (comint-bol))))
   ;;    (if (< pos (point))
   ;;        (let ((pen-mode nil))
   ;;          (execute-kbd-macro (kbd "C-a"))))))

   ((derived-mode-p 'term-mode)
    (if (term-in-line-mode)
        (let ((comint-use-prompt-regexp t)
              ;; Really need to derive this from scrraping the line
              (comint-prompt-regexp "^.*[»#\\$] "))
          ;; (call-interactively 'term-bol)
          (call-interactively 'comint-bol))
      (term-send-raw)))

   ((lispy--major-mode-lisp-p)
    (call-interactively 'lispy-move-beginning-of-line))

   (t
    (call-interactively 'beginning-of-line-or-indentation))))

(advice-add 'pen-comint-bol :around #'shut-up-around-advice)

(defun pen-comint-eol ()
  (interactive)

  (cond
   ((not visual-line-mode)
    (end-of-line))
   (t
    (call-interactively 'mwim-end-of-line-or-code))))

(defun comint-delchar ()
  (interactive)
  (let ((pos
         (save-excursion-and-region-reliably
          (comint-bol))))
    (if (< pos (point))
        (delete-backward-char 1))))

(defun pen-comint-del ()
  (interactive)

  (cond
   ((derived-mode-p 'calc-mode)
    (call-interactively 'calc-pop))

   ((derived-mode-p 'comint-mode)
    (comint-delchar))

   ((derived-mode-p 'eshell-mode)
    (comint-delchar))

   ((derived-mode-p 'term-mode)
    ;; (lambda () (interactive) (term-send-raw-string "?"))
    (if (term-in-line-mode)
        (let ((comint-use-prompt-regexp t)
              ;; Really need to derive this from scrraping the line
              (comint-prompt-regexp "^.*[#\\$] "))
          (comint-delchar))
      (term-send-raw)))

   (t
    (delete-backward-char 1)
    ;; (let ((pen-mode nil))
    ;;   (execute-kbd-macro (kbd "C-h")))
    )))

(defun comint-quick (cmd &optional dir prompt-regexp unique)
  (interactive (list (read-string-hist "comint-quick: ")))
  (let* ((slug (slugify cmd))
         (slug (if unique
                   (concat slug "<" (substring (uuidgen-4) 0 8) ">")
                 slug))
         (buf (make-comint slug (pen-nsfa (concat "export INSIDE_COMINT=y; " cmd) dir nil t))))
    (with-current-buffer buf
      (setq-local comint-use-prompt-regexp (if (sor prompt-regexp) t))
      (setq-local comint-prompt-regexp
                  (pen-unonelineify-safe prompt-regexp))
      (switch-to-buffer buf)
      (turn-on-comint-history (s-replace " " "-" (concat (f-join pen-nlsh-histdir (ascify slug)) ".log"))))))

(advice-add 'pen-comint-del :around #'shut-up-around-advice)
;; (advice-remove 'pen-comint-del #'shut-up-around-advice)

(define-key comint-mode-map (kbd "M-r") nil)

;; This is an attempt at getting comint buffers such as [[eshell:(comint-quick "calc")]] to quit with C-d
;; But it doesn't work.
(comment
 (add-hook 'comint-exec-hook 'setup-comint-cd-quit)
 (remove-hook 'comint-exec-hook 'setup-comint-cd-quit)

 (defun setup-comint-cd-quit ()
   (let* ((buffer (current-buffer))
          (process (get-buffer-process buffer))
          (sentinel (process-sentinel process)))
     (set-process-sentinel
      process
      `(lambda (proc event)
         (when ,sentinel
           (funcall ,sentinel proc event))
         (unless (buffer-live-p proc)
           (kill-buffer ,buffer)))))))

(provide 'pen-comint)
