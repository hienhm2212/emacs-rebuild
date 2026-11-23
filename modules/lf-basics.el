;;; lf-basics.el --- Leader key and editing basics -*- lexical-binding: t; -*-

;;; Commentary:
;; Leader key and indentation defaults.

;;; Code:

(defconst lf-leader-key "C-c"
  "Leader prefix for personal keybindings.")

;; Indent with 2 spaces, never tabs.
(setq-default indent-tabs-mode nil
              tab-width 2
              standard-indent 2)

(provide 'lf-basics)
;;; lf-basics.el ends here
