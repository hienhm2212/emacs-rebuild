;;; lf-completion.el --- Minibuffer completion -*- lexical-binding: t; -*-

;;; Commentary:
;; Vertico + Orderless + Marginalia + Consult.

;;; Code:

;; Vertical completion UI in the minibuffer.
(use-package vertico
  :ensure t
  :config
  (vertico-mode 1))

;; Match space-separated words in any order.  Files keep partial
;; completion so "~/.e/m/lf" expands path segments.
(use-package orderless
  :ensure t
  :config
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

;; Notes next to candidates (docstrings, file sizes, ...).
(use-package marginalia
  :ensure t
  :config
  (marginalia-mode 1))

;; Search and navigation commands.  Replace the built-in keys they improve.
(use-package consult
  :ensure t
  :bind (("C-x b"   . consult-buffer)       ; buffers + recent files
         ("C-x p b" . consult-project-buffer)
         ("M-y"     . consult-yank-pop)
         ("M-g g"   . consult-goto-line)
         ("M-g M-g" . consult-goto-line)
         ("M-s l"   . consult-line)         ; search in buffer
         ("M-s r"   . consult-ripgrep)))    ; search in project

;;;; Act on results, bulk edit

;; Actions on the thing at point or the current candidate.  C-. is not
;; sent by most terminals, so C-c x does the same in TUI.
(use-package embark
  :ensure t
  :bind (("C-."   . embark-act)
         ("C-c x" . embark-act)
         ("C-;"   . embark-dwim)
         ("C-h B" . embark-bindings)))

;; Export Consult results to a buffer: M-s r, then C-. E.
(use-package embark-consult
  :ensure t
  :after (embark consult)
  :hook (embark-collect-mode . consult-preview-at-point-mode))

;; In the exported grep buffer: C-c C-p to edit, C-c C-c to save all files.
(use-package wgrep
  :ensure t
  :config
  (setq wgrep-auto-save-buffer t))

(provide 'lf-completion)
;;; lf-completion.el ends here
