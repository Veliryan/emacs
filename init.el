;; -*- lexical-binding: t; -*-

(defvar my/config-org-file
  (expand-file-name "README.org" user-emacs-directory))

(defvar my/config-el-file
  (expand-file-name "README.el" user-emacs-directory))

(defun my/config-load ()
  (unless (file-readable-p my/config-org-file)
    (error "Cannot read configuration source: %s" my/config-org-file))
  (when (or (not (file-exists-p my/config-el-file))
            (file-newer-than-file-p my/config-org-file my/config-el-file))
    ;; Org is loaded only on first start or after README.org has been edited.
    (require 'org)
    (require 'ob-tangle)
    (org-babel-tangle-file my/config-org-file my/config-el-file "emacs-lisp")
    ;; Match org-babel-load-file: avoid repeating work when no Lisp changed.
    (when (file-exists-p my/config-el-file)
      (set-file-times my/config-el-file)))
  ;; Load this exact file, rather than a potentially stale .elc sibling.
  (load my/config-el-file nil 'nomessage t))

(my/config-load)
