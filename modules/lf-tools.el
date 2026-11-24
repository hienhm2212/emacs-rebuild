;;; lf-tools.el --- Git and terminal -*- lexical-binding: t; -*-

;;; Commentary:
;; Magit and Eat.

;;; Code:

;; Git: C-x g for status.
(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

;; Terminal inside Emacs.  C-c t opens one; M-x eat-project opens one
;; in the current project's root.
(use-package eat
  :ensure t
  :bind (("C-c t" . eat)))

(provide 'lf-tools)
;;; lf-tools.el ends here
