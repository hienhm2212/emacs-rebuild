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
(require 'lf-env)
(require 'lf-prog)
(require 'lf-lang)
(require 'lf-remote)
(require 'lf-tools)
(require 'lf-dired)
(require 'lf-org)

(provide 'init)
;;; init.el ends here
