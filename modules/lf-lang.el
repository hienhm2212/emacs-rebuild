;;; lf-lang.el --- Language extras -*- lexical-binding: t; -*-

;;; Commentary:
;; Modes come from tree-sitter (lf-prog).  This file adds what the
;; built-in modes don't cover.

;;; Code:

;; Markdown.  Not Emacs 31's markdown-ts-mode: it's experimental, isn't
;; autoloaded, and its grammar can crash Emacs (see its Commentary).
(use-package markdown-mode
  :ensure t
  ;; Entries are prepended, so the README rule goes last to win.
  :mode (("\\.md\\'" . markdown-mode)
         ("README\\.md\\'" . gfm-mode)))     ; GitHub-flavored for READMEs

;; Makefiles: GNU make syntax (macOS defaults to BSD make mode).
(add-to-list 'auto-mode-alist '("[Mm]akefile\\'" . makefile-gmake-mode))
(add-to-list 'auto-mode-alist '("\\.mk\\'" . makefile-gmake-mode))

;; Terraform / HCL (no built-in mode).
(use-package terraform-mode
  :ensure t)

;; Ruff lint errors next to basedpyright's (Eglot runs one server per
;; buffer).  Skipped when ruff isn't installed.
(use-package flymake-ruff
  :ensure t
  :commands flymake-ruff-load)

(defun lf-ruff-maybe-enable ()
  "Turn on Ruff diagnostics in Python buffers when ruff is available."
  (when (and (derived-mode-p 'python-base-mode) (executable-find "ruff"))
    (flymake-ruff-load)))

(add-hook 'eglot-managed-mode-hook #'lf-ruff-maybe-enable)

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
