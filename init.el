;;; init.el --- Little Fox Emacs config -*- lexical-binding: t; -*-

;;; Commentary:
;; Entry point.  Config lives in modules/lf-*.el.

;;; Code:

(add-to-list 'load-path (expand-file-name "modules" user-emacs-directory))

(require 'lf-package)
(require 'lf-basics)
(require 'lf-housekeeping)
(require 'lf-ui)
(require 'lf-completion)
(require 'lf-navigation)
(require 'lf-editing)

(provide 'init)
;;; init.el ends here
