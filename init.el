;;; init.el --- Main Emacs entry point -*- lexical-binding: t; -*-

;; Keep config.org as the source of truth.  Tangle only when the Org source
;; changed or config.el is missing.
(let* ((default-directory user-emacs-directory)
       (org-file (expand-file-name "config.org" user-emacs-directory))
       (el-file (expand-file-name "config.el" user-emacs-directory)))
  (unless (file-readable-p org-file)
    (error "Emacs config source not found or unreadable: %s" org-file))

  (when (or (not (file-readable-p el-file))
            (file-newer-than-file-p org-file el-file))
    (require 'org)
    (require 'ob-tangle)
    (message "Tangling %s to %s..." org-file el-file)
    (org-babel-tangle-file org-file)
    (unless (file-readable-p el-file)
      (error (concat "Tangling did not create %s. Check that config.org contains "
                     "#+PROPERTY: header-args:emacs-lisp :tangle config.el "
                     "and that its source blocks are emacs-lisp.")
             el-file)))

  (load el-file nil nil t))

;;; init.el ends here
