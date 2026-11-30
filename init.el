;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

;; ==========================================
;; Package management
;; ==========================================

(require 'package)

(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/")))

(setq package-archive-priorities
      '(("gnu"    . 10)
        ("nongnu" . 5)
        ("melpa"  . 1)))

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(dolist (pkg '(base16-theme
               magit
               corfu
               ligature
               multiple-cursors
               haskell-mode
               vterm))
  (unless (package-installed-p pkg)
    (package-install pkg)))

;; ==========================================
;; Load paths
;; ==========================================

(add-to-list 'load-path
             (expand-file-name
              "~/.emacs.d/site-lisp/websocket/websocket-1.16"))

(add-to-list 'load-path
             (expand-file-name
              "~/.emacs.d/site-lisp/typst-preview.el"))

;; ==========================================
;; Programming language paths
;; ==========================================

;; GHCup / Haskell
(add-to-list 'exec-path
             (expand-file-name "~/.ghcup/bin"))

;; Rust / Typst
(add-to-list 'exec-path
             (expand-file-name "~/.cargo/bin"))

;; Update PATH for Emacs subprocesses
(setenv "PATH"
        (mapconcat #'identity
                   (list
                    (expand-file-name "~/.ghcup/bin")
                    (expand-file-name "~/.cargo/bin")
                    (getenv "PATH"))
                   path-separator))

;; ==========================================
;; Load packages
;; ==========================================

(require 'websocket)
(require 'typst-preview)
(require 'magit)
(require 'eglot)
(require 'corfu)
(require 'ligature)
(require 'multiple-cursors)
(require 'haskell-mode)

;; ==========================================
;; Theme
;; ==========================================

(add-to-list 'custom-theme-load-path
             (expand-file-name "~/.emacs.d/themes/"))

(add-to-list 'load-path
             (expand-file-name "~/.emacs.d/themes/candyflip/"))

(load-theme 'base16-acid t)

;; ==========================================
;; Basic settings
;; ==========================================

(setq inhibit-startup-screen t
      inhibit-startup-message t
      warning-suppress-types '((files)))

(global-display-line-numbers-mode 1)
(show-paren-mode 1)
(global-font-lock-mode 1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(column-number-mode 1)

(setq-default indent-tabs-mode nil)
(electric-pair-mode 1)

(setq completion-ignore-case t
      read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t)

(blink-cursor-mode -1)

;; ==========================================
;; Terminal (vterm)
;; ==========================================

(with-eval-after-load 'vterm
  ;; Let the terminal handle most keys, keeping essential Emacs window commands
  (setq vterm-keymap-exceptions
        '("C-x" "C-u" "C-g" "C-h" "M-x" "M-o"
          "C-v" "M-v" "C-y" "M-y"))

  ;; Auto-close the vterm buffer when you type 'exit'
  (setq vterm-kill-buffer-on-exit t))

;; Disable line numbers and Corfu autocomplete inside vterm
(add-hook 'vterm-mode-hook
          (lambda ()
            (display-line-numbers-mode -1)
            (corfu-mode -1)))

;; ==========================================
;; Reverse indent
;; ==========================================

(defun my/backtab ()
  "Outdent the current line or selected lines."
  (interactive)
  (if (use-region-p)
      (indent-rigidly (region-beginning)
                      (region-end)
                      -4)
    (indent-rigidly (line-beginning-position)
                    (line-end-position)
                    -4)))

(global-set-key (kbd "<backtab>") #'my/backtab)
(global-set-key (kbd "S-TAB") #'my/backtab)

;; ==========================================
;; Move lines up and down with Alt + Arrow
;; ==========================================

(defun move-line-up ()
  "Move the current line up."
  (interactive)
  (transpose-lines 1)
  (forward-line -2))

(defun move-line-down ()
  "Move the current line down."
  (interactive)
  (forward-line 1)
  (transpose-lines 1)
  (forward-line -1))

(global-set-key (kbd "M-<up>") #'move-line-up)
(global-set-key (kbd "M-<down>") #'move-line-down)

;; ==========================================
;; Multiple cursors
;; ==========================================

(global-set-key (kbd "C-S-c C-S-c") #'mc/edit-lines)
(global-set-key (kbd "C->") #'mc/mark-next-like-this)
(global-set-key (kbd "C-<") #'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<") #'mc/mark-all-like-this)

;; ==========================================
;; Close all buffers and return to *scratch*
;; ==========================================

(defun close-all-buffers-and-scratch ()
  "Close all file buffers and switch to the scratch buffer."
  (interactive)
  (let ((buffers (buffer-list)))
    (dolist (buffer buffers)
      (when (and (buffer-file-name buffer)
                 (not (eq buffer (current-buffer))))
        (kill-buffer buffer))))
  (switch-to-buffer "*scratch*"))

(global-set-key (kbd "C-c C-n")
                #'close-all-buffers-and-scratch)

;; ==========================================
;; Typst preview
;; ==========================================

(setq typst-preview-executable
      (expand-file-name "~/.cargo/bin/tinymist"))

(setq typst-preview-browser "xwidget"
      typst-preview-open-browser-automatically t)

;; ==========================================
;; Corfu completion
;; ==========================================

(setq corfu-auto t
      corfu-auto-prefix 2
      corfu-auto-delay 0.2
      corfu-cycle t)

(global-corfu-mode 1)

;; ==========================================
;; Haskell configuration
;; ==========================================

;; Automatically recognise Haskell files
(add-to-list 'auto-mode-alist
             '("\\.hs\\'" . haskell-mode))

(add-to-list 'auto-mode-alist
             '("\\.lhs\\'" . haskell-mode))

;; ==========================================
;; Eglot language servers
;; ==========================================

(add-hook 'python-mode-hook #'eglot-ensure)
(add-hook 'c-mode-hook #'eglot-ensure)
(add-hook 'c++-mode-hook #'eglot-ensure)
(add-hook 'sql-mode-hook #'eglot-ensure)

;; Haskell Language Server
(add-hook 'haskell-mode-hook #'eglot-ensure)

(setq eglot-autoshutdown t
      eglot-sync-connect nil)

;; ==========================================
;; Performance
;; ==========================================

(setq gc-cons-threshold (* 100 1024 1024))
(setq gc-cons-percentage 0.6)
(setq scroll-conservatively 101)
(setq scroll-margin 3)
(setq auto-window-vscroll nil)
(setq redisplay-skip-fontification-on-input t)
(setq jit-lock-defer-time 0.25)
(setq frame-inhibit-implied-resize t)

;; ==========================================
;; Programming ligatures
;; ==========================================

(ligature-set-ligatures 'prog-mode
  '("!=" "!==" "!!" "&&" "&&&" "&=" "++"
    "+++" "+=" "--" "---" "-=" "->" "->>"
    "-<" "-<<" "-~" "==" "===" "=>"
    "=>>" "<=" "=<<" "=/=" ">>" ">>>"
    ">>=" "<<" "<<<" "<<=" "<>" "<|>"
    "<||>" "<-" "<--" "<->" "<-->"
    "</" "</>" "|>" "||" "|||" "|="
    "|-" "::" ":::" ":=" ":>" ":<"
    ":?>" "??" "???" "?=" "**" "***"
    "**=" "/*" "///"))

(global-ligature-mode 1)

;; ==========================================
;; Backups
;; ==========================================

(setq backup-directory-alist
      '(("." . "~/.emacs.d/backups/")))

(global-auto-revert-mode 1)

;; ==========================================
;; Save and restore sessions
;; ==========================================

(desktop-save-mode 1)

(setq desktop-restore-frames t
      desktop-restore-eager 5
      desktop-auto-save-timeout 30)

;; ==========================================
;; Package selections
;; ==========================================

(custom-set-variables
 '(package-selected-packages
   '(base16-theme corfu ement haskell-mode ligature magit
                  multiple-cursors vterm)))

(custom-set-faces

 )
