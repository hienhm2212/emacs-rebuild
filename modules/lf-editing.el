;;; lf-editing.el --- Editing aids -*- lexical-binding: t; -*-

;;; Commentary:
;; Indent guides, rainbow delimiters, whitespace, multiple cursors,
;; move/duplicate lines, snippets, spell check.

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

;; Move the line or region with M-<up> / M-<down>.
(use-package move-text
  :ensure t
  :config
  (move-text-default-bindings))

;; Duplicate the line or region (built in).
(keymap-global-set (concat lf-leader-key " d") #'duplicate-dwim)

;; Snippets.  Eglot also uses yasnippet to expand LSP snippets.
(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode 1))

(use-package yasnippet-snippets
  :ensure t
  :after yasnippet)

;; Spell check with aspell.  Code: only comments and strings.
;; Skipped when aspell isn't installed.
(when (executable-find "aspell")
  (setq ispell-program-name "aspell"
        flyspell-use-meta-tab nil)      ; keep C-M-i for completion
  (add-hook 'text-mode-hook #'flyspell-mode)
  (add-hook 'prog-mode-hook #'flyspell-prog-mode)
  ;; Leave C-. and C-; to Embark.  Correct a word with M-$ instead.
  (with-eval-after-load 'flyspell
    (keymap-unset flyspell-mode-map "C-." t)
    (keymap-unset flyspell-mode-map "C-;" t)))

(provide 'lf-editing)
;;; lf-editing.el ends here
