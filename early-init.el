;;; early-init.el --- Early startup settings -*- lexical-binding: t; -*-

;; Elpaca manages packages itself; do not activate package.el at startup.
(setq package-enable-at-startup nil)

;; Avoid repeated garbage collections while the init file and packages load.
;; Restore Emacs' original values once startup has completed.
(defvar my/initial-gc-cons-threshold gc-cons-threshold)
(defvar my/initial-gc-cons-percentage gc-cons-percentage)

(setq gc-cons-threshold (* 64 1024 1024)
      gc-cons-percentage 0.6)

(defun my/restore-gc-settings ()
  "Restore the garbage-collection settings saved before startup."
  (setq gc-cons-threshold my/initial-gc-cons-threshold
        gc-cons-percentage my/initial-gc-percentage))

(add-hook 'emacs-startup-hook #'my/restore-gc-settings)

;;; early-init.el ends here
