;;; early-init.el --- Loaded before init.el -*- lexical-binding: t; -*-

;;; Commentary:
;; Runs before the package system and the first frame are set up.

;;; Code:

;; No menu bar, tool bar or scroll bars.  Set here, before the first
;; frame is drawn, so they never flash on screen.
(push '(menu-bar-lines . 0) default-frame-alist)
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)
(push '(horizontal-scroll-bars) default-frame-alist)
(setq menu-bar-mode nil
      tool-bar-mode nil
      scroll-bar-mode nil)

(provide 'early-init)
;;; early-init.el ends here
