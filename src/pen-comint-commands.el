;; ** TODO Make a system for text-adventure games
;; - Set up for each game a set of default commands which are generally understood by the game at any point.
;;   - Display them in a hyper-convenient way.
;;     - Perhaps with universal-sidecaar.
;;     - Click them as buttons which should send the command to the terminal.
;;     - Consider also letting it prompt the user to complete parameters for the command, like in Apple's commando.


;; Perhaps also make rules for providing buttons.
;; For example, if asked a yes/no question provide buttons for yes and no
;; (defset pen-comint-common-commands '(("bsdgames-adventure" .
;;                                       ("score" "save" "quit" "help" "info"
;;                                        "nw" "ne" "se" "sw"))))
;; This works the same way
;; (defset pen-comint-common-commands '(("bsdgames-adventure" 
;;                                       "score" "save" "quit" "help" "info"
;;                                       "nw" "ne" "se" "sw")))
;; It's still an alist
(defset pen-comint-common-commands '(("bsdgames-adventure"
                                      "score" "save" "quit" "help" "info"
                                      "nw" "ne" "se" "sw"
                                      "yes" "no")

                                     ;; 1979 game
                                     ;; ssh-host man battlestar
                                     ("battlestar"
                                      "score" "inven"
                                      "save" "quit"
                                      "take" "drop"
                                      ("wear" "wear an object you are holding")
                                      ("draw" "carry an object you are wearing")
                                      ("put on" "take an object and wear it")
                                      ("take off" "draw an object and drop it")
                                      ("eat" nil nil)
                                      ;; TODO Make it so I can prompt the user for arguments based on the description from the 3rd element
                                      ("throw" nil "<object> <direction>")
                                      "n" "s" "e" "w"
                                      ;; without compass:
                                      "r" "l" "a" "b"
                                      "up" "down")))

(defun pen-match-current-buffer-name (pattern)
  (let ((bn (current-buffer-name)))
    (if bn
        (s-matches-p pattern bn))))

(defun list-coms-for-comint ()
  (mapcar
   (lambda (tp) (cons (first tp) (second tp)))
   (-filter 'identity
            (flatten-once
             (loop for c in pen-comint-common-commands
                   if (pen-match-current-buffer-name (car c))
                   collect (mapcar
                            (lambda (e) (list (car c)
                                              (cond
                                               ((listp e) (car e))
                                               ((stringp e) e))))
                            (cdr c))
                   else collect nil)))))

(defun fz-comint-command ()
  (interactive)
  (let* ((coms (or (list-coms-for-comint)
                   (error "No commands")))
         (com (fz coms nil nil "Comint command: "))
         (game (buffer-name)))

    (comint-smart-insert game com)))


(provide 'pen-comint-commands)
