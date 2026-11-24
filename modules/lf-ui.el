;;; lf-ui.el --- Theme and font -*- lexical-binding: t; -*-

;;; Commentary:
;; Look and feel.

;;; Code:

(use-package ef-themes
  :ensure t
  :config
  (load-theme 'ef-autumn :no-confirm))

;; Icons.  Uses the installed "Symbols Nerd Font Mono" by default.
(use-package nerd-icons
  :ensure t)

;; GUI font.  Ignored in TUI, which uses the terminal's font.
(set-face-attribute 'default nil
                    :family "JetBrainsMono Nerd Font"
                    :height 140)

;;;; Buffer look

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(global-hl-line-mode 1)
(show-paren-mode 1)                     ; highlight matching paren
(electric-pair-mode 1)                  ; auto-insert closing paren
(column-number-mode 1)

;;;; Scrolling (feel like nvim)

(setq scroll-conservatively 101         ; scroll line by line, never recenter
      scroll-margin 8)                  ; like nvim `scrolloff'

;; Smooth trackpad/mouse scrolling.  GUI only; no effect in TUI.
(pixel-scroll-precision-mode 1)

(defun lf--scroll-half-page (direction)
  "Scroll half a window in DIRECTION (1 down, -1 up), like nvim C-d / C-u.
The cursor moves by the same number of lines, keeping its screen row.
Animated in the GUI, instant in TUI."
  (let* ((lines  (max 1 (/ (window-body-height) 2)))
         (column (current-column))
         (target (save-excursion (forward-line (* direction lines)) (point))))
    (condition-case nil
        (if (and (display-graphic-p) pixel-scroll-precision-mode)
            (pixel-scroll-precision-interpolate
             (* -1 direction lines (frame-char-height)) nil 1)
          (scroll-up (* direction lines)))
      ((beginning-of-buffer end-of-buffer) nil))
    (goto-char target)
    (move-to-column column)))

(defun lf-scroll-half-page-down ()
  "Scroll down half a page."
  (interactive)
  (lf--scroll-half-page 1))

(defun lf-scroll-half-page-up ()
  "Scroll up half a page."
  (interactive)
  (lf--scroll-half-page -1))

(keymap-global-set "C-v" #'lf-scroll-half-page-down)
(keymap-global-set "M-v" #'lf-scroll-half-page-up)

;;;; Modeline

;; Emacs 31: collapse all minor-mode lighters into one button.
(setq mode-line-collapse-minor-modes t)

;;;; Tab bar

(tab-bar-mode 1)

(defun lf-close-tab-or-buffer ()
  "Close the current tab; with only one tab, close the current buffer."
  (interactive)
  (if (> (length (tab-bar-tabs)) 1)
      (tab-bar-close-tab)
    (kill-current-buffer)))

;; macOS: Cmd-W closes a tab like in a browser, instead of the whole frame.
(when (eq system-type 'darwin)
  (keymap-global-set "s-w" #'lf-close-tab-or-buffer))

;;;; Dim inactive windows

(use-package dimmer
  :ensure t
  :config
  (dimmer-mode 1))

;;;; Key hints

;; Built in since Emacs 30.
(which-key-mode 1)

;;;; Dashboard

(use-package enlight
  :ensure t
  :config
  (require 'enlight-menu)
  (setq enlight-content
        (concat
         (propertize "Little Fox Emacs" 'face 'bold)
         "\n\n"
         (enlight-menu
          '(("Files"
             ("Recent files" consult-recent-file "r")
             ("Find file"    find-file           "f"))
            ("Projects"
             ("Switch project"       project-switch-project "p")
             ("Find file in project" project-find-file      "F"))
            ("Config"
             ("Open config" (find-file (expand-file-name "init.el" user-emacs-directory)) "c"))))))
  (setq initial-buffer-choice #'enlight))

(provide 'lf-ui)
;;; lf-ui.el ends here
