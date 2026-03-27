;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(setq doom-theme 'doom-solarized-dark) ;; previously doom-one
(defvar my-preferred-font-size 11)
(setq! doom-font (font-spec :family "Comic Mono" :weight 'normal :size my-preferred-font-size)
       doom-variable-pitch-font (font-spec :family "Comic Mono" :weight 'normal :size my-preferred-font-size)
       doom-big-font (font-spec :family "Comic Mono" :weight 'normal :size 50))
(setq! doom-unicode-font (font-spec :family "MesloLGS NF" :weight 'bold))

(set-fontset-font "fontset-default" '(#xf000 . #xf23a) "all-the-icons")

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/org/")


;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.

;;; C++ LSP Configuration with clangd
(after! lsp-clangd
  (setq lsp-clients-clangd-args
        '("--header-insertion=never"
          "--background-index"
          "--clang-tidy"
          "--completion-style=detailed"
          "--pch-storage=memory"
          "--log=error"
          "--enable-config"  ; This enables .clangd config file
          "-j=4")))

;;; LSP UI enhancements for better code navigation
(after! lsp-ui
  (setq lsp-ui-doc-enable t
        lsp-ui-doc-show-with-cursor t        ; Show docs on hover
        lsp-ui-doc-delay 0.5                  ; Delay before showing
        lsp-ui-doc-position 'at-point         ; Show doc at point
        lsp-ui-sideline-enable t              ; Show info on sideline
        lsp-ui-sideline-show-hover t          ; Show hover info
        lsp-ui-sideline-show-code-actions t   ; Show code actions
        lsp-ui-peek-enable t                  ; Enable peek feature
        lsp-ui-peek-show-directory t))        ; Show directory in peek

;;; LSP-Treemacs for symbol hierarchies
(after! lsp-treemacs
  (setq lsp-treemacs-sync-mode 1))

;;; Enhanced code completion with Cape
(after! cape
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)
  (add-to-list 'completion-at-point-functions #'cape-file))

;;; Keybindings for code navigation
(map! :after lsp-mode
      :map lsp-mode-map
      :leader
      :desc "Show type hierarchy" "c h" #'lsp-treemacs-type-hierarchy
      :desc "Show call hierarchy" "c H" #'lsp-treemacs-call-hierarchy
      :desc "Show methods/members" "c m" #'lsp-ui-imenu
      :desc "Peek definition" "c p" #'lsp-ui-peek-find-definitions
      :desc "Peek references" "c r" #'lsp-ui-peek-find-references
      :desc "Show documentation" "c d" #'lsp-ui-doc-glance)

;;; Keybindings for cycling through LSP/flycheck errors
(map! :leader
      :desc "Next error" "l ]" #'flycheck-next-error
      :desc "Previous error" "l [" #'flycheck-previous-error
      :desc "List errors" "l l" #'flycheck-list-errors)

(require 'evil-escape)
(setq-default evil-escape-key-sequence "jj")
(evil-escape-mode 1)

;;; Custom toggle keybindings with SPC v prefix

;; Custom function to toggle magit as a sidebar on the right
(defun my/toggle-magit-sidebar ()
  "Toggle magit status in a sidebar window on the right."
  (interactive)
  (let ((magit-buffer (get-buffer "*magit*")))
    (if (and magit-buffer (get-buffer-window magit-buffer))
        (delete-window (get-buffer-window magit-buffer))
      (progn
        (magit-status)
        (when (get-buffer "*magit: *")
          (display-buffer-in-side-window
           (get-buffer "*magit: *")
           '((side . right) (slot . 0) (window-width . 0.35))))))))

;; Custom function to toggle agent-shell as a sidebar on the left
(defun my/toggle-agent-shell-sidebar ()
  "Toggle agent-shell in a sidebar window on the left."
  (interactive)
  (let ((agent-buffer (get-buffer "*agent-shell*")))
    (if (and agent-buffer (get-buffer-window agent-buffer))
        (delete-window (get-buffer-window agent-buffer))
      (progn
        (if (fboundp 'agent-shell)
            (progn
              (agent-shell)
              (when (get-buffer "*agent-shell*")
                (display-buffer-in-side-window
                 (get-buffer "*agent-shell*")
                 '((side . left) (slot . 0) (window-width . 0.35)))))
          (message "agent-shell is not available"))))))

(map! :leader
      :prefix ("v" . "view/toggle")
      :desc "Toggle vterm" "v" #'+vterm/toggle
      :desc "Toggle magit sidebar" "m" #'my/toggle-magit-sidebar
      :desc "Toggle treemacs" "t" #'treemacs
      :desc "Toggle agent-shell sidebar" "a" #'my/toggle-agent-shell-sidebar)
