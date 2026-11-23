;;; lf-housekeeping.el --- Custom file, backups, history -*- lexical-binding: t; -*-

;;; Commentary:
;; Keep generated files out of init.el and out of project folders.

;;; Code:

;; Customize writes here instead of into init.el.
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(load custom-file 'noerror 'nomessage)

;; Backups and auto-saves go to one folder each, not next to the edited file.
(let ((backup-dir    (expand-file-name "backups/" user-emacs-directory))
      (auto-save-dir (expand-file-name "auto-saves/" user-emacs-directory)))
  (make-directory auto-save-dir t)
  (setq backup-directory-alist `(("." . ,backup-dir))
        auto-save-file-name-transforms `((".*" ,auto-save-dir t))))

;; Keep minibuffer history across restarts.
(savehist-mode 1)

;; Remember recent files.
(recentf-mode 1)

(provide 'lf-housekeeping)
;;; lf-housekeeping.el ends here
