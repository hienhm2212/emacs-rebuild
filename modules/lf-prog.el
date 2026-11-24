;;; lf-prog.el --- Programming: tree-sitter, completion, LSP, tools -*- lexical-binding: t; -*-

;;; Commentary:
;; Tree-sitter, Corfu, Eglot, xref, docs, diagnostics, formatting,
;; debugging, projects.

;;; Code:

;;;; Tree-sitter (Emacs 31)

;; Use tree-sitter modes everywhere; ask before installing a grammar.
(setopt treesit-enabled-modes t
        treesit-auto-install-grammar 'ask)

;;;; Code completion

(setq tab-always-indent 'complete              ; TAB indents, then completes
      text-mode-ispell-word-completion nil)    ; no dictionary words in popup

(use-package corfu
  :ensure t
  :config
  (setq corfu-auto t                            ; popup while typing
        corfu-auto-delay 0.2
        corfu-auto-prefix 2
        corfu-cycle t)
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1)                      ; doc popup next to candidate
  (corfu-history-mode 1))

(use-package cape
  :ensure t
  :config
  (add-hook 'completion-at-point-functions #'cape-file)
  (add-hook 'completion-at-point-functions #'cape-dabbrev t))

(use-package nerd-icons-corfu
  :ensure t
  :after corfu
  :config
  (add-to-list 'corfu-margin-formatters #'nerd-icons-corfu-formatter))

;;;; LSP

(use-package eglot
  :hook ((go-ts-mode
          ruby-ts-mode
          typescript-ts-mode tsx-ts-mode js-ts-mode
          csharp-ts-mode
          html-ts-mode css-ts-mode json-ts-mode
          yaml-ts-mode bash-ts-mode rust-ts-mode
          python-ts-mode terraform-mode)
         . eglot-ensure)
  :config
  (setq eglot-autoshutdown t)                   ; stop server with last buffer
  ;; Pin the servers from the spec where Eglot would offer a choice.
  (add-to-list 'eglot-server-programs '((ruby-mode ruby-ts-mode) "ruby-lsp"))
  (add-to-list 'eglot-server-programs '((csharp-mode csharp-ts-mode) "csharp-ls"))
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) "basedpyright-langserver" "--stdio"))
  (add-to-list 'eglot-server-programs '(terraform-mode "terraform-ls" "serve"))
  ;; YAML: schemas from SchemaStore (GitHub Actions, compose, ...), and
  ;; Kubernetes for manifests in k8s/ or kubernetes/ folders or *.k8s.yaml.
  (setq-default eglot-workspace-configuration
                '(:yaml (:schemaStore (:enable t)
                         :schemas (:kubernetes ["**/k8s/**/*.yaml"
                                                "**/kubernetes/**/*.yaml"
                                                "*.k8s.yaml"]))))
  ;; Emacs 31 opens .html in mhtml-ts-mode (derived from html-ts-mode).
  (add-to-list 'eglot-server-programs
               '(((html-ts-mode :language-id "html")
                  (mhtml-ts-mode :language-id "html"))
                 "vscode-html-language-server" "--stdio"))
  (let ((map eglot-mode-map)
        (prefix (concat lf-leader-key " e ")))
    (keymap-set map (concat prefix "r") #'eglot-rename)
    (keymap-set map (concat prefix "a") #'eglot-code-actions)
    (keymap-set map (concat prefix "f") #'eglot-format-buffer)
    (keymap-set map "C-h ." #'eldoc-doc-buffer)))   ; full doc at point

;;;; Jump to definition

;; xref is fed by Eglot: M-. definition, M-? references, M-, back.
(setq xref-show-xrefs-function #'consult-xref
      xref-show-definitions-function #'consult-xref)

;;;; Docs

;; ElDoc is on by default.  Helpful gives richer Emacs help pages.
(use-package helpful
  :ensure t
  :bind (("C-h f" . helpful-callable)
         ("C-h v" . helpful-variable)
         ("C-h k" . helpful-key)
         ("C-h x" . helpful-command)))

;;;; Diagnostics

;; Flymake is fed by Eglot.  Move between errors and list them.
(with-eval-after-load 'flymake
  (let ((prefix (concat lf-leader-key " e ")))
    (keymap-set flymake-mode-map (concat prefix "n") #'flymake-goto-next-error)
    (keymap-set flymake-mode-map (concat prefix "p") #'flymake-goto-prev-error)
    (keymap-set flymake-mode-map (concat prefix "l") #'flymake-show-buffer-diagnostics)))

;;;; Formatting

(use-package apheleia
  :ensure t
  :config
  (setf (alist-get 'ruby-mode apheleia-mode-alist) 'rubocop
        (alist-get 'ruby-ts-mode apheleia-mode-alist) 'rubocop
        (alist-get 'python-mode apheleia-mode-alist) 'ruff
        (alist-get 'python-ts-mode apheleia-mode-alist) 'ruff)
  (apheleia-global-mode 1))

;;;; Debugging

;; Commands under C-x C-a (dape's default prefix).
(use-package dape
  :ensure t
  :commands dape)

;;;; Projects

;; project.el is built in: C-x p.

(provide 'lf-prog)
;;; lf-prog.el ends here
