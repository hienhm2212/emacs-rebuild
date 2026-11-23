;;; lf-package.el --- Package archives and use-package -*- lexical-binding: t; -*-

;;; Commentary:
;; package.el + use-package, both built in.  Packages are declared per
;; module with (use-package NAME :ensure t).

;;; Code:

(require 'package)

(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))

(require 'use-package)

(provide 'lf-package)
;;; lf-package.el ends here
