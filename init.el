;;; -*- lexical-binding: t; -*-

;;; ---------------------------------------------------------------------------
;;; 1. Package management
;;; ---------------------------------------------------------------------------

(require 'package)

(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://melpa.org/packages/"))
      package-archive-priorities
      '(("gnu"    . 10)
        ("nongnu" . 5)
        ("melpa"  . 1)))

(package-initialize)

(unless package-archive-contents
  (package-refresh-contents))

(dolist (pkg '(base16-theme
               magit
               corfu
               sly
               ligature
               multiple-cursors
               haskell-mode
               vterm
               which-key
               avy
               vertico
               vertico-posframe
               golden-ratio
               orderless
               marginalia
               consult
               embark
               embark-consult
               helpful
               treemacs
               treemacs-magit
               all-the-icons
               treemacs-all-the-icons
               all-the-icons-completion
               solaire-mode
               drag-stuff))
  
  (unless (package-installed-p pkg)
    (package-install pkg)))


;;; ---------------------------------------------------------------------------
;;; 2. External tools and load paths
;;; ---------------------------------------------------------------------------

;; Additional Lisp libraries.
(add-to-list 'load-path
             (expand-file-name "~/.emacs.d/site-lisp/websocket/websocket-1.16"))
(add-to-list 'load-path
             (expand-file-name "~/.emacs.d/site-lisp/typst-preview.el"))

;; Ensure Haskell and Rust/Typst tools are available to Emacs subprocesses.
(let ((extra-paths (list (expand-file-name "~/.ghcup/bin")
                         (expand-file-name "~/.cargo/bin"))))
  (dolist (path extra-paths)
    (add-to-list 'exec-path path))
  (setenv "PATH"
          (mapconcat #'identity
                     (append extra-paths (list (getenv "PATH")))
                     path-separator)))


;;; ---------------------------------------------------------------------------
;;; 3. Load packages
;;; ---------------------------------------------------------------------------

(require 'websocket)
(require 'typst-preview)
(require 'magit)
(require 'eglot)
(require 'corfu)
(require 'ligature)
(require 'multiple-cursors)
(require 'haskell-mode)

(require 'which-key)
(require 'avy)
(require 'vertico)
(require 'vertico-posframe)
(require 'vertico-multiform)
(require 'golden-ratio)
(require 'orderless)
(require 'marginalia)
(require 'consult)
(require 'embark)
(require 'embark-consult)
(require 'helpful)
(require 'drag-stuff)


;;; ---------------------------------------------------------------------------
;;; 4. Appearance and theme
;;; ---------------------------------------------------------------------------

(add-to-list 'custom-theme-load-path
             (expand-file-name "~/.emacs.d/themes/"))
(add-to-list 'load-path
             (expand-file-name "~/.emacs.d/themes/candyflip/"))

(load-theme 'base16-acid t)

(setq inhibit-startup-screen t
      inhibit-startup-message t
      warning-suppress-types '((files)))

(tool-bar-mode -1)
(scroll-bar-mode -1)
(menu-bar-mode -1)

(blink-cursor-mode -1)
(show-paren-mode 1)
(setq show-paren-delay 0)

(column-number-mode 1)
(global-font-lock-mode 1)
(global-hl-line-mode 1)

(custom-theme-set-faces
 'base16-acid
 '(solaire-default-face ((t (:inherit default :background "#111111"))))
 '(solaire-fringe-face ((t (:inherit fringe :background "#111111")))))

(require 'solaire-mode)
(solaire-global-mode 1)


;;; ---------------------------------------------------------------------------
;;; 5. General editing behaviour
;;; ---------------------------------------------------------------------------

(setq-default indent-tabs-mode nil)

(setq auto-save-interval 20)

(setq auto-save-timeout 1)

(electric-pair-mode 1)
(delete-selection-mode 1)
(global-subword-mode 1)

(setq completion-ignore-case t
      read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t)

;; Display line numbers in programming buffers.
(add-hook 'prog-mode-hook
          (lambda ()
            (display-line-numbers-mode 1)))

;; Use y/n rather than yes/no for yes-or-no prompts.
(defalias 'yes-or-no-p 'y-or-n-p)


;;; ---------------------------------------------------------------------------
;;; 6. Built-in quality-of-life features
;;; ---------------------------------------------------------------------------

;; Remember cursor positions and recently opened files.
(save-place-mode 1)
(recentf-mode 1)
(setq recentf-max-saved-items 100
      recentf-max-menu-items 25)

;; Persist minibuffer history and restore window configurations.
(savehist-mode 1)
(winner-mode 1)

;; Automatically refresh buffers when files change outside Emacs.
(global-auto-revert-mode 1)

;; Give duplicate filenames distinct, path-based buffer names.
(require 'uniquify)
(setq uniquify-buffer-name-style 'forward
      uniquify-separator "/")

;; Handle files containing extremely long lines more gracefully.
(global-so-long-mode 1)

;; Subtle parenthesis matching
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(show-paren-match ((t (:background "#3a3a3a" :foreground "#aaaaaa" :weight normal :underline nil)))))

;;; ---------------------------------------------------------------------------
;;; 7. Window management and scrolling
;;; ---------------------------------------------------------------------------

;; Restore window layouts with winner-mode (enabled above).
;; Smooth pixel-level mouse/touchpad scrolling when supported.
(when (fboundp 'pixel-scroll-precision-mode)
  (pixel-scroll-precision-mode 1))

(setq scroll-conservatively 101
      scroll-margin 3
      auto-window-vscroll nil
      mouse-wheel-scroll-amount '(1 ((shift) . 1))
      mouse-wheel-progressive-speed nil
      mouse-wheel-follow-mouse t)

(golden-ratio-mode 1)

;;; ---------------------------------------------------------------------------
;;; 8. Completion and minibuffer
;;; ---------------------------------------------------------------------------

;; In-buffer completion with Corfu.
(setq corfu-auto t
      corfu-auto-prefix 2
      corfu-auto-delay 0.2
      corfu-cycle t)

;; Suppress automatic completion inside comments and strings.
(defun my/corfu-in-comment-or-string ()
  "Return non-nil when point is inside a comment or string."
  (let ((state (syntax-ppss)))
    (or (nth 4 state)    ; Inside a comment.
        (nth 8 state)))) ; Inside a string.

(defun my/corfu-complete-in-code-only (original-function &rest args)
  "Run ORIGINAL-FUNCTION only outside comments and strings."
  (unless (my/corfu-in-comment-or-string)
    (apply original-function args)))

(advice-add 'corfu--auto-complete-deferred
            :around #'my/corfu-complete-in-code-only)

(global-corfu-mode 1)


;; Minibuffer completion with Vertico.
(vertico-mode 1)
(setq vertico-cycle t)

;; Vertico posframe setup
(setq vertico-multiform-commands
      '((eval-expression posframe)
        (t posframe)))

(vertico-multiform-mode 1)

;; TAB inserts the currently selected Vertico candidate.
(with-eval-after-load 'vertico
  (define-key vertico-map (kbd "TAB") #'vertico-insert)
  (define-key vertico-map (kbd "<tab>") #'vertico-insert))


;; Flexible matching with Orderless.
(setq completion-styles '(orderless basic)
      completion-category-defaults nil
      completion-category-overrides
      '((file (styles partial-completion))))


;; Candidate annotations.
(marginalia-mode 1)
(when (display-graphic-p)
  (require 'all-the-icons-completion)
  (all-the-icons-completion-mode 1)
  (add-hook 'marginalia-mode-hook #'all-the-icons-completion-marginalia-setup))

;;; ---------------------------------------------------------------------------
;;; 9. Consult search and navigation
;;; -----------------------------------#----------------------------------------

(global-set-key (kbd "C-x b") #'consult-buffer)
(global-set-key (kbd "C-c s") #'consult-line)
(global-set-key (kbd "C-c f") #'consult-find)
(global-set-key (kbd "C-c g") #'consult-ripgrep)
(global-set-key (kbd "C-c e") 'treemacs)
(global-set-key (kbd "M-0") 'treemacs-select-window)
(global-set-key (kbd "C-c t f") 'treemacs-find-file)

(with-eval-after-load 'treemacs
  (when (display-graphic-p)
    (require 'treemacs-all-the-icons)
    (treemacs-load-theme "all-the-icons"))
  (with-eval-after-load 'magit
    (require 'treemacs-magit)))


;;; ---------------------------------------------------------------------------
;;; 10. Embark actions and Helpful documentation
;;; ---------------------------------------------------------------------------

(global-set-key (kbd "C-.") #'embark-act)
(global-set-key (kbd "C-;") #'embark-dwim)

(global-set-key (kbd "C-h f") #'helpful-callable)
(global-set-key (kbd "C-h v") #'helpful-variable)
(global-set-key (kbd "C-h k") #'helpful-key)
(global-set-key (kbd "C-h x") #'helpful-command)

(with-eval-after-load 'treemacs
  (with-eval-after-load 'magit
    (require 'treemacs-magit)))


;;; ---------------------------------------------------------------------------
;;; 11. Navigation and editing commands
;;; ---------------------------------------------------------------------------

;; Which-key: show available keybindings after a short pause.
(which-key-mode 1)
(setq which-key-idle-delay 0.3
      which-key-separator " → ")

;; Avy: jump to visible characters.
(global-set-key (kbd "M-j") #'avy-goto-char-timer)

;; Indent/outdent the current line or selected region.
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

;; drag-stuff package

(drag-stuff-global-mode 1)
(drag-stuff-define-keys)

;; Multiple cursors.
(global-set-key (kbd "C-S-c C-S-c") #'mc/edit-lines)
(global-set-key (kbd "C->") #'mc/mark-next-like-this)
(global-set-key (kbd "C-<") #'mc/mark-previous-like-this)
(global-set-key (kbd "C-c C-<") #'mc/mark-all-like-this)

;; Close file-visiting buffers and return to *scratch*.
(defun close-all-buffers-and-scratch ()
  "Close all file buffers and switch to the scratch buffer."
  (interactive)
  (let ((buffers (buffer-list)))
    (dolist (buffer buffers)
      (when (and (buffer-file-name buffer)
                 (not (eq buffer (current-buffer))))
        (kill-buffer buffer)))
    (switch-to-buffer "*scratch*")))

(global-set-key (kbd "C-c C-n")
                #'close-all-buffers-and-scratch)


;;; ---------------------------------------------------------------------------
;;; 12. Programming language support
;;; ---------------------------------------------------------------------------

;; Show line numbers in programming buffers (configured above).
;; Eglot language-server setup and shared performance settings.
(setq eglot-autoshutdown t
      eglot-sync-connect nil
      read-process-output-max (* 1024 1024)
      process-adaptive-read-buffering nil)

(add-hook 'python-mode-hook #'eglot-ensure)
(add-hook 'c-mode-hook #'eglot-ensure)
(add-hook 'c++-mode-hook #'eglot-ensure)
(add-hook 'sql-mode-hook #'eglot-ensure)

;; Use Pyright for Python.
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '(python-mode . ("pyright-langserver" "--stdio"))))

;; Eldoc: function signatures and documentation in the minibuffer.
(global-eldoc-mode 1)
(setq eldoc-idle-delay 0.2
      eldoc-echo-area-use-multiline-p t)

(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (eldoc-mode 1)))

(with-eval-after-load 'desktop
  (add-to-list 'desktop-minor-mode-handlers
               '(eglot--managed-mode . ignore))
  (add-to-list 'desktop-minor-mode-handlers
               '(eglot-inlay-hints-mode . ignore)))

(setq inferior-lisp-program "sbcl")
(add-hook 'lisp-mode-hook #'sly-mode)

;;; ---------------------------------------------------------------------------
;;; 13. Haskell, C and Eldoc
;;; ---------------------------------------------------------------------------

;; Haskell file associations.

(add-to-list 'auto-mode-alist '("\\.hs\\'" . haskell-mode))
(add-to-list 'auto-mode-alist '("\\.lhs\\'" . haskell-mode))

;; Start Eglot for Haskell and C.
(add-hook 'haskell-mode-hook #'eglot-ensure)
(add-hook 'c-mode-hook #'eglot-ensure)

;; Eldoc configuration.
(global-eldoc-mode 1)

(setq eldoc-idle-delay 0.2
      eldoc-echo-area-use-multiline-p t)

(with-eval-after-load 'eglot

  ;; Show diagnostics and documentation in the minibuffer.
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (setq-local eldoc-documentation-functions
                          '(flymake-eldoc-function
                            eglot-signature-eldoc-function
                            eglot-hover-eldoc-function))
              (setq-local eldoc-documentation-strategy
                          #'eldoc-documentation-compose)))

  ;; Enable HLS typed-hole filling suggestions.
  (setq-default eglot-workspace-configuration
                '(:haskell
                  (:plugin
                   (:ghcide-code-actions-fill-holes
                    (:globalOn t)))))

  ;; Show available code actions with M-RET.
  (define-key eglot-mode-map
              (kbd "M-RET")
              #'eglot-code-actions)

  ;; Manually request Eldoc information with C-c h.
  (define-key eglot-mode-map
              (kbd "C-c h")
              #'eldoc)

  (setq eglot-documentation-renderer nil))


;;; ---------------------------------------------------------------------------
;;; 14. Typst preview
;;; ---------------------------------------------------------------------------

(setq typst-preview-executable
      (expand-file-name "~/.cargo/bin/tinymist")
      typst-preview-browser "xwidget"
      typst-preview-open-browser-automatically nil)


;;; ---------------------------------------------------------------------------
;;; 15. Terminal (vterm)
;;; ---------------------------------------------------------------------------

(with-eval-after-load 'vterm
  ;; Let the terminal handle most keys, while retaining selected Emacs keys.
  (setq vterm-keymap-exceptions
        '("C-x" "C-u" "C-g" "C-h" "M-x" "M-o"
          "C-v" "M-v" "C-y" "M-y"))

  ;; Kill the vterm buffer after the shell exits.
  (setq vterm-kill-buffer-on-exit t))

;; Disable UI features that are not useful inside the terminal.
(add-hook 'vterm-mode-hook
          (lambda ()
            (display-line-numbers-mode -1)
            (corfu-mode -1)
            (hl-line-mode -1)))


;;; ---------------------------------------------------------------------------
;;; 16. Programming ligatures
;;; ---------------------------------------------------------------------------

(ligature-set-ligatures
 'prog-mode
 '("!=" "!==" "!!" "&&" "&&&" "&=" "++"
   "+++" "+=" "--" "---" "-=" "->" "->>"
   "-<" "-<<" "-~" "==" "===" "=>"
   "=>>" "<=" "=<<" "=/=" ">>" ">>>"
   ">>=" "<<" "<<<" "<<=" "<>" "<|>"
   "<||>" "<-" "<--" "<->" "<-->"
   "</" "</>" "|>" "||" "|||" "|="
   "|-" "::" ":::" ":=" ":>" ":<"
   ":?>" "??" "???" "?=" "**" "***"
   "**=" "/*" "///" "//="))

(global-ligature-mode 1)


;;; ---------------------------------------------------------------------------
;;; 17. Performance and responsiveness
;;; ---------------------------------------------------------------------------

(setq gc-cons-threshold (* 100 1024 1024)
      gc-cons-percentage 0.6
      redisplay-skip-fontification-on-input t
      jit-lock-defer-time 0.25
      frame-inhibit-implied-resize t)


;;; ---------------------------------------------------------------------------
;;; 18. Backups and autosaving
;;; ---------------------------------------------------------------------------

(setq backup-directory-alist
      '(("." . "~/.emacs.d/backups/"))
      backup-by-copying t
      delete-old-versions t
      kept-new-versions 6
      kept-old-versions 2
      version-control t)

(setq auto-save-file-name-transforms
      `((".*" "~/.emacs.d/auto-save-list/" t)))


;;; ---------------------------------------------------------------------------
;;; 19. Session persistence
;;; ---------------------------------------------------------------------------

(desktop-save-mode 1)

(setq desktop-restore-frames t
      desktop-restore-eager 5
      desktop-auto-save-timeout 30)


;;; ---------------------------------------------------------------------------
;;; 20. Startup diagnostics
;;; ---------------------------------------------------------------------------

(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs started in %.2f seconds"
                     (float-time
                      (time-subtract after-init-time
                                     before-init-time)))))


;;; ---------------------------------------------------------------------------
;;; 21. Custom package selections
;;; ---------------------------------------------------------------------------

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("3f53ad0bbd87ae101ef9626be9409a5338ac4e6e901ad84b7556f82ad983b3f8"
     "02ed43720a0cd2428886a319811648b388f61098b520fff78fe95235bd657d73"
     "ca74e35b2faf7b7216141960790394975b1cb5b2165046c56491502c346e91a0"
     default))
 '(package-selected-packages
   '(all-the-icons all-the-icons-completion base16-theme corfu drag-stuff
                   ement golden-ratio haskell-mode ligature magit
                   markdown-mode multiple-cursors pdf-tools sly
                   solaire-mode sweeprolog treemacs
                   treemacs-all-the-icons treemacs-magit
                   vertico-posframe vterm)))

;;; ---------------------------------------------------------------------------
;;; 22. Miscellaneous
;;; ---------------------------------------------------------------------------

;; Enable pdf-view major mode by default when viewing .pdf files
(add-hook 'pdf-view-mode-hook #'pdf-view-roll-minor-mode)
