;;; lf-lang.el --- Language extras -*- lexical-binding: t; -*-

;;; Commentary:
;; Modes come from tree-sitter (lf-prog).  This file adds what the
;; built-in modes don't cover.

;;; Code:

;; Markdown: built-in tree-sitter mode (Emacs 31) has no file mapping yet.
(add-to-list 'auto-mode-alist '("\\.md\\'" . markdown-ts-mode))

;; ERB templates.
(use-package web-mode
  :ensure t
  :mode "\\.erb\\'")

;; HTML abbreviations (div.a>p*3, then C-j).
(use-package emmet-mode
  :ensure t
  :hook (html-ts-mode web-mode))

;; Ruby REPL (irb, rails console) and RSpec runner.
(use-package inf-ruby
  :ensure t
  :hook (ruby-ts-mode . inf-ruby-minor-mode))

(use-package rspec-mode
  :ensure t
  :hook (ruby-ts-mode . rspec-enable-appropriate-mode))

;; ESLint errors next to the TypeScript server's.  Uses the project's
;; node_modules/.bin/eslint, else a global eslint; skipped if neither.
(use-package flymake-eslint
  :ensure t
  :commands flymake-eslint-enable)

(defun lf-eslint-maybe-enable ()
  "Turn on ESLint diagnostics in JS/TS buffers when eslint is available."
  (when (derived-mode-p 'typescript-ts-mode 'tsx-ts-mode 'js-ts-mode)
    (let* ((root  (locate-dominating-file default-directory "node_modules"))
           (local (and root (expand-file-name "node_modules/.bin/eslint" root)))
           (exe   (if (and local (file-executable-p local))
                      local
                    (executable-find "eslint"))))
      (when exe
        (setq-local flymake-eslint-executable-name exe)
        (flymake-eslint-enable)))))

(add-hook 'eglot-managed-mode-hook #'lf-eslint-maybe-enable)

;; HTTP requests from Org files (C-c C-r in Org).
(use-package verb
  :ensure t
  :after org
  :config
  (keymap-set org-mode-map "C-c C-r" verb-command-map))

(provide 'lf-lang)
;;; lf-lang.el ends here
