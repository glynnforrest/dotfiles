;; -*- lexical-binding: t; -*-

(eval-when-compile (require 'use-package))

(require 'lib-core)
(require 'lib-vendor)

(use-package general :ensure (:wait t))

(defvar gf/leader-key "SPC"
  "Leader key prefix to use for key bindings.")

(defvar gf/non-normal-leader-key "M-SPC"
  "Leader key prefix to use for key bindings in non-normal evil modes.")

(defvar gf/major-mode-leader-key "SPC m"
  "Leader key prefix to use for major mode key bindings.")

(defvar gf/major-mode-non-normal-leader-key "M-SPC m"
  "Leader key prefix to use for major mode key bindings in non-normal evil modes.")

(defmacro gf/key (cmd &rest args)
  "Helper macro to add an argument to a key binding.

(general-define-key
  \"a\" (gf/key 'command-name \"arg1\" \"arg2\"))

or if using plists

(general-define-key
  \"a\" `(,(gf/key 'command-name \"arg1\" \"arg2\") :which-key \"run command-name\"))
"
  `(lambda () (interactive) ,(append (cdr cmd) args)))

(use-package diminish)

(use-package which-key
  :diminish ""
  :config
  (setq which-key-idle-delay 0.4
        which-key-sort-order 'which-key-key-order-alpha)
  (which-key-mode t))

(use-package dracula-theme
  :config
  (load-theme 'dracula t))

(use-package kaolin-themes)


(defun gf/trim-ui ()
  (dolist (mode '(menu-bar-mode tool-bar-mode scroll-bar-mode fringe-mode))
    (when (fboundp mode) (funcall mode -1))))

(gf/trim-ui)
(add-hook 'after-make-frame-functions (lambda(frame)
                                        (gf/trim-ui)))

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package rainbow-mode
  :diminish ""
  :config
  (setq rainbow-html-colors nil)
  :hook (css-mode emacs-lisp-mode haskell-mode))

(use-package spaceline-config
  :ensure spaceline
  :config

  (setq spaceline-highlight-face-func 'spaceline-highlight-face-evil-state
        spaceline-evil-state-faces (append spaceline-evil-state-faces
                                           '((lisp . spaceline-evil-motion))))

  (spaceline-spacemacs-theme))

(use-package server
  :ensure nil
  :config
  (setq server-socket-dir "/tmp/emacs")
  (unless (server-running-p)
    (server-start)))

(use-package hydra)

;; enable/disable built-in modes
(blink-cursor-mode -1)
(column-number-mode t)
(delete-selection-mode t)
(global-hl-line-mode t)
(recentf-mode t)
(savehist-mode t)
(show-paren-mode t)
(tooltip-mode -1)
(winner-mode t)
(xterm-mouse-mode -1)

(use-package autorevert
  :ensure nil
  :diminish ""
  :config
  (global-auto-revert-mode t))

;; sensible defaults 
(fset 'yes-or-no-p 'y-or-n-p)
(setq
 auto-revert-verbose nil
 auto-save-default nil
 create-lockfiles nil
 echo-keystrokes 0.1
 global-auto-revert-non-file-buffers t
 history-length 1000
 hl-line-sticky-flag t
 inhibit-startup-message t
 line-spacing 0
 make-backup-files nil
 mouse-wheel-progressive-speed nil
 recentf-max-saved-items 2000
 ring-bell-function #'ignore
 scroll-conservatively 10000
 scroll-step 1
 select-enable-clipboard t
 shift-select-mode nil
 undo-tree-visualizer-timestamps 1
 undo-tree-auto-save-history nil
 vc-follow-symlinks t)

;; https://stackoverflow.com/a/2903256
(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)
(setq-default buffer-file-coding-system 'utf-8)

;; enable normally disabled functions
(put 'narrow-to-region 'disabled nil)

(use-package restart-emacs)

(use-package envrc
  :hook (after-init . envrc-global-mode))

(use-package s)

(use-package undo-tree
  :config
  (global-undo-tree-mode t)
  :diminish "")

(use-package evil
  :ensure (:wait t)
  :init
  (setq-default
   evil-want-keybinding nil
   evil-want-integration t
   evil-want-C-d-scroll t
   evil-want-C-u-scroll t
   evil-want-C-w-delete nil
   evil-want-C-w-in-emacs-state t
   evil-undo-system 'undo-tree)

  :config
  (evil-mode 1)

  ;; Centre screen around a search
  (defadvice
      evil-search-forward
      (after evil-search-forward-recenter activate)
    (recenter))
  (ad-activate 'evil-search-forward)

  (defadvice
      evil-search-next
      (after evil-search-next-recenter activate)
    (recenter))
  (ad-activate 'evil-search-next)

  (defadvice
      evil-search-previous
      (after evil-search-previous-recenter activate)
    (recenter))
  (ad-activate 'evil-search-previous)

  (defun gf/visual-shift-left ()
    "Shift left and keep the region active."
    (interactive)
    (call-interactively 'evil-shift-left)
    (evil-normal-state)
    (evil-visual-restore))

  (defun gf/visual-shift-right ()
    "Shift right and keep the region active."
    (interactive)
    (call-interactively 'evil-shift-right)
    (evil-normal-state)
    (evil-visual-restore)))

(use-package evil-numbers
  :after evil)

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

;; Save point position between sessions
(use-package saveplace
  :ensure nil
  :config
  (setq-default save-place t))

;; To not miss surround mode
(use-package evil-surround
  :after evil
  :config
  (global-evil-surround-mode t))

(use-package evil-lisp-state
  :init (setq evil-lisp-state-global t
              evil-lisp-state-enter-lisp-state-on-command nil))

(use-package expand-region
  :commands er/expand-region
  :config
  (setq expand-region-contract-fast-key "V"
        expand-region-reset-fast-key "0"))

(use-package evil-args
  :config
  (define-key evil-inner-text-objects-map "a" 'evil-inner-arg)
  (define-key evil-outer-text-objects-map "a" 'evil-outer-arg))

;; exchange two regions or motions with gx. gX cancels a pending swap
(use-package evil-exchange
  :config
  (evil-exchange-install))

(use-package evil-nerd-commenter
  :defer t
  :commands (evilnc-comment-operator)
  :init
  (general-define-key
   :states '(normal visual)
   "gc" 'evilnc-comment-operator))

(defvar gf/is-mac (equal system-type 'darwin))
(defvar gf/is-linux (equal system-type 'gnu/linux))

(use-package exec-path-from-shell
  :commands (exec-path-from-shell-initialize)
  :init
  (when (memq window-system '(mac ns))
    (exec-path-from-shell-initialize)))

(use-package project
  :ensure nil
  :config
  (setq project-switch-commands #'project-find-file)
  (require 'lib-projects))

(use-package vertico
  :init
  (vertico-mode)

  :config
  (general-define-key
   :keymaps 'vertico-map
   "M-RET" 'embark-export
   "C-l" 'vertico-insert
   "C-j" 'vertico-next
   "M-j" 'vertico-next-group
   "C-k" 'vertico-previous
   "M-k" 'vertico-previous-group)

  (setq vertico-cycle t))

(use-package vertico-directory
  :ensure nil
  :after vertico
  :config
  (general-define-key :keymaps 'vertico-map
                      "C-l" 'vertico-directory-enter
                      "C-h" 'vertico-directory-delete-word)

  ;; Tidy shadowed file names
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

(use-package orderless
  :init
  (setq completion-styles '(orderless)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package emacs
  :ensure nil
  :init
  ;; Add prompt indicator to `completing-read-multiple'.
  ;; Alternatively try `consult-completing-read-multiple'.
  (defun crm-indicator (args)
    (cons (concat "[CRM] " (car args)) (cdr args)))
  (advice-add #'completing-read-multiple :filter-args #'crm-indicator)

  ;; Do not allow the cursor in the minibuffer prompt
  (setq minibuffer-prompt-properties
        '(read-only t cursor-intangible t face minibuffer-prompt))
  (add-hook 'minibuffer-setup-hook #'cursor-intangible-mode)

  ;; Emacs 28: Hide commands in M-x which do not work in the current mode.
  ;; Vertico commands are hidden in normal buffers.
  (setq read-extended-command-predicate
        #'command-completion-default-include-p)

  ;; Enable recursive minibuffers
  (setq enable-recursive-minibuffers t))

(use-package marginalia
  :config
  (marginalia-mode))

(use-package embark)

(use-package embark-consult
  :hook
  (embark-collect-mode . consult-preview-at-point-mode))

(use-package consult
  :config
  (setq consult-preview-key nil))

(use-package wgrep
  :config
  (setq wgrep-auto-save-buffer t)
  (general-define-key
   :keymaps 'grep-mode-map
   "M-e" 'wgrep-change-to-wgrep-mode))

(use-package corfu
  :init
  (setq corfu-auto t
        corfu-auto-delay 0
        corfu-auto-prefix 2
        corfu-count 10
        corfu-quit-at-boundary 'separator
        corfu-quit-no-match 'separator)
  :config
  (global-corfu-mode)

  (general-define-key
   :keymaps 'corfu-map
   "C-j" #'corfu-next
   "C-k" #'corfu-previous
   "C-h" #'corfu-info-documentation
   "TAB" nil))

;; Word and file completion when no language server is managing the
;; buffer. Eglot's capf runs first; these only run if it returns nil.
(use-package cape
  :config
  (setq dabbrev-case-fold-search nil
        dabbrev-case-replace nil)
  (add-hook 'completion-at-point-functions #'cape-dabbrev)
  (add-hook 'completion-at-point-functions #'cape-file))

;; Corfu's child-frame popup doesn't work in a terminal. corfu-terminal
;; draws it with overlays instead. Only enable it for non-graphical
;; frames, so GUI frames keep child frames. In a daemon, enable it when
;; a terminal client frame is created.
(use-package corfu-terminal
  :config
  (defun gf/corfu-terminal-enable (&optional _frame)
    "Enable `corfu-terminal-mode' when the selected frame is a terminal."
    (unless (display-graphic-p)
      (corfu-terminal-mode +1)))

  (if (daemonp)
      (add-hook 'server-after-make-frame-hook #'gf/corfu-terminal-enable)
    (gf/corfu-terminal-enable)))

(use-package eglot
  :ensure nil
  :init
  (defun gf/eglot-toggle ()
    "Start Eglot in the current buffer, or shut it down."
    (interactive)
    (if (eglot-managed-p)
        (eglot-shutdown (eglot-current-server))
      (call-interactively #'eglot)))
  :hook ((go-mode . eglot-ensure)
         (go-ts-mode . eglot-ensure)
         (php-mode . eglot-ensure))
  :config
  ;; Don't block while the language server starts, and don't keep a
  ;; JSON event log or a server alive after its last buffer is gone.
  (setq eglot-sync-connect nil
        eglot-autoshutdown t
        eglot-events-buffer-config '(:size 0))

  (add-to-list 'eglot-server-programs
               '((go-mode go-ts-mode) . ("gopls")))
  (add-to-list 'eglot-server-programs
               '((php-mode php-ts-mode) . ("intelephense" "--stdio")))

  ;; usePlaceholders is the gopls equivalent of snippet completion.
  (setq-default eglot-workspace-configuration
                '(:gopls (:usePlaceholders :json-false
                          :staticcheck t)))


  ;; Inlay hints and semantic tokens are turned on for every managed
  ;; buffer. Keep font-lock and a quiet buffer instead.
  (add-hook 'eglot-managed-mode-hook
            (lambda ()
              (when (eglot-managed-p)
                (eglot-inlay-hints-mode -1)
                (eglot-semantic-tokens-mode -1)))))

(setq gc-cons-threshold 100000000)

(add-hook 'find-file-hook 'gf/maybe-smerge)

(use-package tramp
  :defer t
  :config
  (setq tramp-default-method "ssh"))

(use-package move-text)

(use-package smartparens
  :commands (sp-split-sexp sp-newline sp-up-sexp)
  :hook ((prog-mode comint-mode) . smartparens-mode)
  :config
  (progn
    (require 'smartparens-config)
    (setq sp-show-pair-delay 0.2
          ;; fix paren highlighting in normal mode
          sp-show-pair-from-inside t
          sp-cancel-autoskip-on-backward-movement nil
          sp-highlight-pair-overlay nil
          sp-highlight-wrap-overlay nil
          sp-highlight-wrap-tag-overlay nil)))

(use-package rotate-text
  :ensure nil
  :after hydra
  :commands (gf/clever-rotate-text gf/clever-rotate-text-backward)
  :init
  (defhydra hydra-rotate-text ()
    "Rotate text"
    ("n" gf/clever-rotate-text "Next")
    ("p" gf/clever-rotate-text-backward "Previous")
    ("q" nil "Quit"))

  :config
  (defun gf/clever-rotate-text ()
    "Wrapper to rotate-text that will try the start of the line as well
as the current word."
    (interactive)
    (if (not (condition-case nil
                 (rotate-text 1)
               (error nil)))
        (save-excursion
          (evil-first-non-blank)
          (rotate-text 1))))

  (defun gf/clever-rotate-text-backward ()
    "Wrapper to rotate-text-backward that will try the start of the
line as well as the current word."
    (interactive)
    (if (not (condition-case nil
                 (rotate-text-backward 1)
               (error nil)))
        (save-excursion
          (evil-first-non-blank)
          (rotate-text-backward 1)))))

(use-package yasnippet
  :diminish yas-minor-mode
  :config
  ;; Don't use bundled snippets
  (setq yas-snippet-dirs '("~/.emacs.d/snippets"))
  ;; don't expand part of words
  (setq yas-key-syntaxes '("w_" "w_." "^ "))
  (yas-global-mode 1)

  (general-define-key
   :states '(normal visual insert emacs)
   :prefix gf/major-mode-leader-key
   :non-normal-prefix gf/major-mode-non-normal-leader-key
   :keymaps 'snippet-mode-map
   "t" 'yas-tryout-snippet))

(use-package ws-butler
  :config
  ;; Use spaces by default, override in individual modes with hooks.
  ;; The general rule of thumb is 4 spaces, with some mode-specific
  ;; exceptions.
  (setq-default
   c-basic-offset 4
   tab-width 4
   indent-tabs-mode nil)

  ;; Final newline is important
  ;; http://robots.thoughtbot.com/no-newline-at-end-of-file
  (setq require-final-newline t)
  (setq mode-require-final-newline t)
  (ws-butler-global-mode t))

(use-package editorconfig
  :diminish ""
  :config
  (editorconfig-mode 1)
  (setq editorconfig-trim-whitespaces-mode 'ws-butler-mode))

(defun gf/indent-buffer ()
  "Indent the entire buffer."
  (interactive)
  (indent-region (point-min) (point-max)))

(defun gf/untabify-buffer ()
  (interactive)
  (untabify (point-min) (point-max)))

(defun gf/indent-cleanup-buffer ()
  "Indent and cleanup the whitespace of the entire buffer."
  (interactive)
  (gf/indent-buffer)
  (ws-butler-clean-region (point-min) (point-max))
  (gf/untabify-buffer))

;; Change to unix line endings when loading a DOS file
;; http://www.emacswiki.org/emacs/DosToUnix
(defun gf/dos2unix ()
  "Not exactly but it's easier to remember"
  (interactive)
  (set-buffer-file-coding-system 'unix 't))

(use-package try-code
  :ensure nil
  :defer t
  :commands try-code)

(use-package ace-link)

(use-package flymake
  :ensure nil
  :diminish ""
  :config
  (set-face-attribute 'flymake-error nil
                      :foreground "#ffffff"
                      :background "#671232"
                      :underline nil)

  (set-face-attribute 'flymake-warning nil
                      :foreground "#ceb4e2"
                      :background nil
                      :underline nil)

  ;; Byte-compile Emacs Lisp, but skip checkdoc. Inherit load-path so
  ;; (require) forms resolve the same way a normal load does.
  (defun gf/emacs-lisp-flymake-setup ()
    (remove-hook 'flymake-diagnostic-functions #'elisp-flymake-checkdoc t)
    (setq-local elisp-flymake-byte-compile-load-path load-path))
  (add-hook 'emacs-lisp-mode-hook #'gf/emacs-lisp-flymake-setup)
  (add-hook 'lisp-interaction-mode-hook #'gf/emacs-lisp-flymake-setup))

(use-package flyspell
  :ensure nil
  :diminish "spell"
  :hook ((prog-mode . flyspell-prog-mode)
         ((org-mode with-editor-mode rst-mode). flyspell-mode))
  :config
  (setq flyspell-issue-message-flag nil))

(use-package flyspell-correct
  :after flyspell
  :config
  (general-define-key
   :states '(normal)
   "z=" 'flyspell-correct-wrapper))

(use-package emmet-mode
  :hook (html-mode web-mode css-mode)
  :config
  (setq emmet-move-cursor-between-quotes t)
  (setq emmet-move-cursor-after-expanding t))

(provide 'setup-core)
