;;; lf-editing.el --- Editing aids -*- lexical-binding: t; -*-

;;; Commentary:
;; Indent guides, rainbow delimiters, whitespace, multiple cursors.

;;; Code:

;; Indent guides in code.
(use-package indent-bars
  :ensure t
  :hook (prog-mode . indent-bars-mode))

;; Color brackets by nesting depth.
(use-package rainbow-delimiters
  :ensure t
  :hook (prog-mode . rainbow-delimiters-mode))

;; Show only trailing whitespace and tabs.
(setq whitespace-style '(face trailing tabs))
(add-hook 'prog-mode-hook #'whitespace-mode)
(add-hook 'text-mode-hook #'whitespace-mode)

;; Multiple cursors, under the leader so they work in TUI too.
(use-package multiple-cursors
  :ensure t
  :config
  (keymap-global-set (concat lf-leader-key " m l") #'mc/edit-lines)
  (keymap-global-set (concat lf-leader-key " m n") #'mc/mark-next-like-this)
  (keymap-global-set (concat lf-leader-key " m p") #'mc/mark-previous-like-this)
  (keymap-global-set (concat lf-leader-key " m a") #'mc/mark-all-like-this))

(provide 'lf-editing)
;;; lf-editing.el ends here
