;;; lf-remote.el --- Remote files with TRAMP -*- lexical-binding: t; -*-

;;; Commentary:
;; Open /ssh:host:/path, /sudo::/etc/hosts, or /ssh:host|sudo::/etc/x.
;; Emacs 31: C-x x @ re-opens the current file as root.

;;; Code:

(with-eval-after-load 'tramp
  (setq tramp-default-method "ssh"
        tramp-verbose 1)                        ; errors only
  ;; Faster remote processes (Eglot, Magit, grep) over ssh.
  (connection-local-set-profile-variables
   'lf-tramp-direct-async '((tramp-direct-async-process . t)))
  (connection-local-set-profiles
   '(:application tramp :protocol "ssh") 'lf-tramp-direct-async))

;; No lock files on remote hosts.
(setq remote-file-name-inhibit-locks t)

;; Skip VC (git status in the modeline, diff-hl) on remote files: each
;; check is a round trip.  Magit still works when you open it.
(with-eval-after-load 'tramp
  (setq vc-ignore-dir-regexp
        (format "\\(?:%s\\)\\|\\(?:%s\\)"
                vc-ignore-dir-regexp tramp-file-name-regexp)))

(provide 'lf-remote)
;;; lf-remote.el ends here
