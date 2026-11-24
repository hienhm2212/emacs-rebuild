;;; lf-dired.el --- Dired file manager -*- lexical-binding: t; -*-

;;; Commentary:
;; Built-in Dired settings, icons, colors, and an in-place tree view.
;; Rename files by editing the listing: C-x C-q, edit, C-c C-c (wdired).
;; Open Dired at the current file: C-x C-j (built in).

;;; Code:

;;;; Basics

(use-package dired
  :hook (dired-mode . dired-hide-details-mode)  ; press ( to show details
  :config
  ;; macOS ls can't list folders first; use GNU ls (gls) when present.
  (when (eq system-type 'darwin)
    (when-let* ((gls (executable-find "gls")))
      (setq insert-directory-program gls)))
  (setq dired-listing-switches
        (if (or (not (eq system-type 'darwin))
                (string-suffix-p "gls" insert-directory-program))
            "-alh --group-directories-first"
          "-alh")
        dired-dwim-target t                     ; copy/move to the other Dired window
        dired-kill-when-opening-new-dired-buffer t
        dired-auto-revert-buffer t
        delete-by-moving-to-trash t
        dired-recursive-copies 'always
        dired-recursive-deletes 'top))          ; ask once per folder

;; Refresh Dired listings when files change on disk.
(setq global-auto-revert-non-file-buffers t)

;;;; Look

(use-package nerd-icons-dired
  :ensure t
  :hook (dired-mode . nerd-icons-dired-mode))

(use-package diredfl
  :ensure t
  :hook (dired-mode . diredfl-mode))

;;;; Tree view

(use-package dired-subtree
  :ensure t
  :after dired
  :bind (:map dired-mode-map
              ("TAB" . dired-subtree-toggle)
              ("<backtab>" . dired-subtree-cycle))
  :config
  ;; Give expanded folders their icons too.
  (add-hook 'dired-subtree-after-insert-hook
            (lambda ()
              (when (bound-and-true-p nerd-icons-dired-mode)
                (nerd-icons-dired--refresh)))))

(provide 'lf-dired)
;;; lf-dired.el ends here
