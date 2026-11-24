;;; lf-tools.el --- Git and terminal -*- lexical-binding: t; -*-

;;; Commentary:
;; Magit, Forge, diff-hl, Eat, and secrets for tokens.

;;; Code:

;; Git: C-x g for status.
(use-package magit
  :ensure t
  :bind ("C-x g" . magit-status))

;; GitHub/GitLab issues and PRs inside Magit.  Token: see Secrets below.
(use-package forge
  :ensure t
  :after magit)

;; Changed lines in the fringe (margin in TUI).  C-x v [ / ] jump
;; between changes, C-x v n reverts one.
(use-package diff-hl
  :ensure t
  :demand t                                     ; :hook alone would defer loading
  :hook ((magit-pre-refresh  . diff-hl-magit-pre-refresh)
         (magit-post-refresh . diff-hl-magit-post-refresh)
         (dired-mode         . diff-hl-dired-mode))
  :config
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1)                      ; update while typing
  (unless (display-graphic-p)
    (diff-hl-margin-mode 1)))                   ; TTY has no fringe

;; Terminal inside Emacs.  C-c t opens one; M-x eat-project opens one
;; in the current project's root.
(use-package eat
  :ensure t
  :bind (("C-c t" . eat)))

;;;; Secrets

;; Tokens (GitHub for Forge, later Jira or AI) live in an encrypted
;; ~/.authinfo.gpg, never in this config.  GPG asks for the passphrase
;; in the minibuffer, so it works in TUI too.
(setq auth-sources '("~/.authinfo.gpg")
      epg-pinentry-mode 'loopback)

(provide 'lf-tools)
;;; lf-tools.el ends here
