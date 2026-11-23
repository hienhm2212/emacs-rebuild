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

(provide 'lf-completion)
;;; lf-completion.el ends here
