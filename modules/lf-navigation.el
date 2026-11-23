;;; lf-navigation.el --- Jump around -*- lexical-binding: t; -*-

;;; Commentary:
;; Avy for visible text, imenu (through Consult) for definitions.

;;; Code:

(use-package avy
  :ensure t
  :config
  (keymap-global-set (concat lf-leader-key " j") #'avy-goto-char-timer))

;; imenu is built in; consult-imenu gives it a searchable list.
(keymap-global-set "M-g i" #'consult-imenu)

(provide 'lf-navigation)
;;; lf-navigation.el ends here
