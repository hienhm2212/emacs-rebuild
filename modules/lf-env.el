;;; lf-env.el --- Shell environment -*- lexical-binding: t; -*-

;;; Commentary:
;; GUI Emacs doesn't inherit the shell's PATH; envrc loads per-project
;; environments from direnv (mise works through direnv).

;;; Code:

(use-package exec-path-from-shell
  :ensure t
  :if (memq window-system '(mac ns x pgtk))
  :config
  (setq exec-path-from-shell-arguments '("-l"))   ; login shell, skip rc noise
  (exec-path-from-shell-initialize))

;; Enable late so it wraps other modes' hooks.  Skipped without direnv.
(use-package envrc
  :ensure t
  :if (executable-find "direnv")
  :hook (after-init . envrc-global-mode))

(provide 'lf-env)
;;; lf-env.el ends here
