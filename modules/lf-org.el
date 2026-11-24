;;; lf-org.el --- Org workflow -*- lexical-binding: t; -*-

;;; Commentary:
;; Capture everything into the inbox, process it every day before
;; opening Jira, work from the "Today" agenda (C-c a d).
;; Same config on macOS and Linux; ~/org on both.

;;; Code:

;;;; Files and basics

(defun lf-org-file (name)
  "Path of NAME inside `org-directory'."
  (expand-file-name name org-directory))

(use-package org
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture)
         ("C-c l" . org-store-link))
  :hook (org-mode . visual-line-mode)
  :init
  (setq org-directory (expand-file-name "~/org/"))
  :config
  (setq org-startup-indented t
        org-hide-emphasis-markers t))           ; org-appear reveals them

;; Reload files changed outside Emacs (beorg on the iPhone).
(global-auto-revert-mode 1)

;;;; Look

(use-package org-modern
  :ensure t
  :after org
  :config
  (global-org-modern-mode 1))

(use-package org-appear
  :ensure t
  :hook (org-mode . org-appear-mode))

;;;; Task states

(with-eval-after-load 'org
  (setq org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@)" "|" "DONE(d)" "CANCELLED(c@)"))
        org-log-done 'time                      ; timestamp on DONE
        org-log-into-drawer t))                 ; notes go in :LOGBOOK:

;;;; Refile

(with-eval-after-load 'org
  (setq org-refile-targets `((,(lf-org-file "tasks.org") :maxlevel . 2))
        org-refile-use-outline-path 'file       ; pick "tasks.org/DevOps/..."
        org-outline-path-complete-in-steps nil  ; one Vertico prompt
        org-refile-allow-creating-parent-nodes 'confirm))

;;;; Capture

(with-eval-after-load 'org-capture
  (setq org-capture-templates
        `(("t" "Task" entry (file ,(lf-org-file "inbox.org"))
           "* TODO %?\n:PROPERTIES:\n:CREATED: %U\n:END:\n")
          ("j" "Jira ticket" entry (file+headline ,(lf-org-file "tasks.org") "Maintainer")
           "* NEXT [[jira:%^{Jira key}]] %^{Next step}\n:PROPERTIES:\n:CREATED: %U\n:END:\n%?")
          ("d" "Devlog" entry (file+olp+datetree ,(lf-org-file "journal.org"))
           "* %<%H:%M> %?")
          ("m" "Meeting" entry (file+olp+datetree ,(lf-org-file "journal.org"))
           "* %<%H:%M> Meeting: %^{Topic} :meeting:\n%?")
          ("n" "Note (Denote)" plain (file denote-last-path)
           #'denote-org-capture
           :no-save t :immediate-finish nil :kill-buffer t :jump-to-captured t))))

;;;; Agenda

(with-eval-after-load 'org-agenda
  (setq org-agenda-files (list (lf-org-file "inbox.org")
                               (lf-org-file "tasks.org"))
        org-agenda-custom-commands
        `(("d" "Today"
           ((tags "LEVEL=1"
                  ((org-agenda-files (list ,(lf-org-file "inbox.org")))
                   (org-agenda-overriding-header "Inbox: process these")))
            (agenda ""
                    ((org-agenda-span 1)
                     (org-agenda-overriding-header "Today")))
            (todo "NEXT"
                  ((org-agenda-overriding-header "Next actions"))))))))

;;;; Inbox nudge

(defvar lf-org-nudge-hour 10
  "Hour of the day for the inbox reminder.")

(defun lf-org-inbox-count ()
  "Number of top-level entries in inbox.org."
  (let ((file (lf-org-file "inbox.org")))
    (if (file-readable-p file)
        (with-temp-buffer
          (insert-file-contents file)
          (how-many "^\\* " (point-min) (point-max)))
      0)))

(defun lf-notify (title body)
  "Show a desktop notification with TITLE and BODY (macOS or Linux)."
  (pcase system-type
    ('darwin
     (call-process "osascript" nil 0 nil "-e"
                   (format "display notification %S with title %S" body title)))
    ('gnu/linux
     (require 'notifications)
     (notifications-notify :title title :body body))
    (_ (message "%s: %s" title body))))

(defun lf-org-inbox-nudge ()
  "Notify when the inbox has items."
  (let ((n (lf-org-inbox-count)))
    (when (> n 0)
      (lf-notify "Org inbox" (format "%d item%s to process (C-c a d)"
                                     n (if (= n 1) "" "s"))))))

(defun lf-org--next-nudge-time ()
  "Next occurrence of `lf-org-nudge-hour', today or tomorrow."
  (let* ((now (decode-time))
         (today (encode-time (list 0 0 lf-org-nudge-hour
                                   (decoded-time-day now)
                                   (decoded-time-month now)
                                   (decoded-time-year now)
                                   nil -1 (decoded-time-zone now)))))
    (if (time-less-p (current-time) today)
        today
      (time-add today (* 24 60 60)))))

;; Emacs stays open all day, so a daily timer is enough.
(unless noninteractive
  (run-at-time (lf-org--next-nudge-time) (* 24 60 60) #'lf-org-inbox-nudge))

;;;; Notes

(use-package denote
  :ensure t
  :bind (("C-c n n" . denote)
         ("C-c n l" . denote-link)
         ("C-c n b" . denote-backlinks))
  :init
  (setq denote-directory (lf-org-file "notes/")
        denote-known-keywords '("runbook")))

(use-package consult-denote
  :ensure t
  :bind (("C-c n f" . consult-denote-find)
         ("C-c n g" . consult-denote-grep))
  :config
  (consult-denote-mode 1))

;;;; Jira

(defcustom lf-jira-base-url "https://CHANGE-ME.atlassian.net"
  "Jira base URL for [[jira:KEY]] links.
Set it per machine with M-x customize-variable (saved to custom.el)."
  :type 'string
  :group 'org)

(with-eval-after-load 'ol
  (org-link-set-parameters
   "jira"
   :follow (lambda (key _arg)
             (browse-url (concat (string-trim-right lf-jira-base-url "/")
                                 "/browse/" key)))))

;; Org text -> Jira markup for comments and descriptions.
(use-package ox-jira
  :ensure t
  :after ox)

;;;; Code blocks

(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((shell . t) (python . t) (ruby . t) (js . t) (sql . t))))

;;;; Export

;; HTML is on by default; add Markdown.
(with-eval-after-load 'ox
  (require 'ox-md))

;;;; Archive

(with-eval-after-load 'org
  (make-directory (lf-org-file "archive/") t)
  (setq org-archive-location (concat (lf-org-file "archive/") "%s_archive::")))

(provide 'lf-org)
;;; lf-org.el ends here
