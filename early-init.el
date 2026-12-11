;;; -*- lexical-binding: t; -*-

;;; early-init.el
;;; Startup optimizations

;; Prevent automatic package activation before init.el.
(setq package-enable-at-startup nil)

;; Reduce garbage collection during startup.
(setq gc-cons-threshold most-positive-fixnum
      gc-cons-percentage 0.6)

;; Avoid unnecessary frame resizing.
(setq frame-inhibit-implied-resize t)

;; Disable unnecessary graphical elements early.
(push '(tool-bar-lines . 0) default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; Restore reasonable GC settings after startup.
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 64 1024 1024)
                  gc-cons-percentage 0.1)))
