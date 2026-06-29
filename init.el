;;; init.el --- Emacs configuration -*- lexical-binding: t; -*-

(setq custom-file "~/.emacs.d/.emacs.custom.el")

(setq inhibit-startup-screen t)
(setq initial-scratch-message nil)
(setq ring-bell-function 'ignore)

(setq backup-directory-alist
      `(("." . "~/.emacs.d/backups")))

;;;(setq auto-save-default nil)

(global-hl-line-mode 1)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)

(pixel-scroll-precision-mode 1)

(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

;;;(dolist (mode '(org-mode-hook
;;;                term-mode-hook
;;;                shell-mode-hook
;;;                eshell-mode-hook))
;;;  (add-hook mode
;;;            (lambda ()
;;;              (display-line-numbers-mode 0))))

(setq-default indent-tabs-mode nil)

(setq c-ts-mode-indent-offset 4)

(setq whitespace-style
      '(face trailing tabs lines-tail))

(global-whitespace-mode)

;;;(add-hook 'prog-mode-hook #'whitespace-mode)



(set-face-attribute 'default nil
                    :font "JetBrains Mono"
                    :height 120)

(set-face-attribute 'fixed-pitch nil
                    :font "JetBrains Mono"
                    :height 120)

;;;straight
(defvar bootstrap-version)
(let ((bootstrap-file
       (expand-file-name
        "straight/repos/straight.el/bootstrap.el"
        (or (bound-and-true-p straight-base-dir)
            user-emacs-directory)))
      (bootstrap-version 7))
  (unless (file-exists-p bootstrap-file)
    (with-current-buffer
        (url-retrieve-synchronously
         "https://raw.githubusercontent.com/radian-software/straight.el/develop/install.el"
         'silent 'inhibit-cookies)
      (goto-char (point-max))
      (eval-print-last-sexp)))
  (load bootstrap-file nil 'nomessage))

(setq straight-use-package-by-default t)
(straight-use-package 'use-package)
;;/straight

;;;savehist
;; Persist history over Emacs restarts. Vertico sorts by history position.
(use-package savehist
  :init

  (setq history-length 1000)
  (setq savehist-additional-variables
        '(kill-ring
          search-ring
          regexp-search-ring))

  (savehist-mode))
;;/savehist

;;;Vertico
(straight-use-package '( vertico :files (:defaults "extensions/*")
                         :includes (vertico-buffer
                                    vertico-directory
                                    vertico-flat
                                    vertico-indexed
                                    vertico-mouse
                                    vertico-quick
                                    vertico-repeat
                                    vertico-reverse)))

(use-package vertico
  :custom
  ;; (vertico-scroll-margin 0) ;; Different scroll margin
  (vertico-count 10) ;; Show more candidates
  (vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  :init
  (vertico-mode))

;; Emacs minibuffer configurations.
(use-package emacs
  :ensure nil
  :custom
  ;; Enable context menu. `vertico-multiform-mode' adds a menu in the minibuffer
  ;; to switch display modes.
  (context-menu-mode t)
  ;; Support opening new minibuffers from inside existing minibuffers.
  (enable-recursive-minibuffers t)
  ;; Hide commands in M-x which do not work in the current mode.  Vertico
  ;; commands are hidden in normal buffers. This setting is useful beyond
  ;; Vertico.
  (read-extended-command-predicate #'command-completion-default-include-p)
  ;; Do not allow the cursor in the minibuffer prompt
  (minibuffer-prompt-properties
   '(read-only t cursor-intangible t face minibuffer-prompt)))

;; Configure directory extension.
(use-package vertico-directory
  :straight nil
  :after vertico
  :ensure nil
  ;; More convenient directory navigation commands
  :bind (:map vertico-map
              ("RET" . vertico-directory-enter)
              ("DEL" . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  ;; Tidy shadowed file names
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))
;;/vertico

;;;marginlia
(use-package marginalia
  :init
  (marginalia-mode))
;;/marginalia

;;;orderless
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-defaults nil)
  (completion-category-overrides
   '((file (styles partial-completion))
     (command (styles orderless))
     (variable (styles orderless))
     (symbol (styles orderless)))))

(setq completion-ignore-case t
      read-file-name-completion-ignore-case t
      read-buffer-completion-ignore-case t)
;;/orderless

;;;consult
(use-package consult
  :bind (("C-s"     . consult-line)
         ("C-c h"   . consult-history)
         ("C-x b"   . consult-buffer)
         ("M-y"     . consult-yank-pop)
         ("C-c m"   . consult-mode-command)
         ("C-c k"   . consult-keep-lines)
         ("C-c f"   . consult-focus-lines)
         ("M-g g"   . consult-goto-line)
         ("M-g i"   . consult-imenu)
         ("M-g o"   . consult-outline)))
;;/consult

;;;embark
(use-package embark
  :bind (("C-." . embark-act)
         ("C-;" . embark-dwim)
         ("C-h B" . embark-bindings))

  :init
  (setq prefix-help-command #'embark-prefix-help-command))
;;/embarck

;;;embark-consult
(use-package embark-consult
  :after (embark consult))
;;/embark-consult

;;;corfu
(use-package corfu

  :custom

  (corfu-cycle t)
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-preview-current t)
  (corfu-preselect 'prompt)
  (corfu-scroll-margin 2)
  (corfu-max-width 80)
  (corfu-min-width 30)
  (corfu-quit-at-boundary nil)
  (corfu-quit-no-match 'separator)

  :init

  (global-corfu-mode)

  :config
  (corfu-popupinfo-mode))
(setq tab-always-indent 'complete)
;;/corfu

;;;cape
;;(use-package cape
;;  :init
;;  (setq completion-at-point-functions
;;        (append completion-at-point-functions
;;                '(cape-file
;;                  cape-dabbrev
;;                  cape-keyword
;;                  cape-symbol))))

;;; CAPE - Completamento avanzato
(use-package cape
;;;  :straight t
  :after corfu  ; Carica dopo corfu
  :config
  ;; Aggiungi le funzioni di completamento in modo sicuro
  (dolist (func '(cape-file
                  cape-dabbrev
                  cape-keyword
                  cape-symbol
                  cape-elisp-block))
    (when (functionp func)  ; Verifica che la funzione esista
      (add-hook 'completion-at-point-functions func)))

  ;; Configurazioni aggiuntive
  (setq cape-dabbrev-min-length 2)
  (setq cape-file-ignore-extensions nil))
;;/cape

;;;wich-key
(use-package which-key

  :config

  (which-key-mode)

  (setq which-key-idle-delay 0.3))
;;/wich-key

;;;magit
(use-package magit
  :bind (("C-x g" . magit-status))

  :custom
  (magit-display-buffer-function
   #'magit-display-buffer-same-window-except-diff-v1))
;;/magit


;;;treesit
(use-package treesit-auto
  :custom
  (treesit-auto-install 'prompt)

  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))
;;/treesit

(use-package modus-themes
  :config

  ;; Your customizations here.  All customizations must be evaluated
  ;; BEFORE loading the theme.  Reload the theme for new customizations
  ;; to take effect.
  (setq modus-themes-italic-constructs t
        modus-themes-bold-constructs nil)

  (modus-themes-load-theme 'modus-vivendi-deuteranopia)

  (define-key global-map (kbd "<f5>") #'modus-themes-toggle))

;;;TREE-SITTER
;;(straight-use-package 'tree-sitter)
;;(straight-use-package 'tree-sitter-langs)

;;(require 'tree-sitter)
;;(require 'tree-sitter-langs)

(repeat-mode 1)

(when (file-exists-p custom-file)
  (load custom-file))
