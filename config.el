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
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; (map! :leader                                                ;;
;;       :desc "Next error" "l ]" #'flycheck-next-error         ;;
;;       :desc "Previous error" "l [" #'flycheck-previous-error ;;
;;       :desc "List errors" "l l" #'flycheck-list-errors)      ;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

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
      :desc "Toggle treemacs" "t" #'treemacs)


;; evil

(defun my-evilem-motion-previous-line ()
  (interactive)
  (better-jumper-set-jump)
  (evilem-motion-previous-line))

(defun my-evilem-motion-next-line ()
  (interactive)
  (better-jumper-set-jump)
  (evilem-motion-next-line))

(map! :n "g s k" 'my-evilem-motion-previous-line
      :n "g s j" 'my-evilem-motion-next-line)

;; buffermove
(use-package! buffer-move
  :bind (("H-K" . buf-move-up)
         ("H-J" . buf-move-down)
         ("H-H" . buf-move-left)
         ("H-L" . buf-move-right)))

(after! magit
  (setq transient-display-buffer-action '(display-buffer-in-side-window (side . bottom))))

(after! pr-review
  (map! :map pr-review-mode-map
        "M-RET" #'magit-diff-visit-worktree-file-other-window))
(setq auth-sources '("~/.authinfo.gpg" "~/.authinfo"))

(use-package! consult-gh
  :after consult
  :custom
  (consult-gh-default-clone-directory "~/source")
  (consult-gh-show-preview t)
  (consult-gh-preview-key "C-o")
  (consult-gh-repo-action #'consult-gh--repo-browse-files-action)
  (consult-gh-large-file-warning-threshold 2500000)
  (consult-gh-confirm-name-before-fork nil)
  (consult-gh-confirm-before-clone t)
  (consult-gh-notifications-show-unread-only nil)
  (consult-gh-default-interactive-command #'consult-gh-transient)
  (consult-gh-prioritize-local-folder nil)
  (consult-gh-group-dashboard-by :reason)
  (consult-gh-repo-preview-major-mode nil)
  (consult-gh-preview-major-mode 'org-mode)
  :config
  (require 'consult-gh-transient)
  (consult-gh-enable-default-keybindings)
  (consult-gh-with-pr-review-mode +1))

;; Install `consult-gh-embark' for embark actions
(use-package! consult-gh-embark
  :config
  (consult-gh-embark-mode +1))


;; Install `consult-gh-forge' for forge actions
(use-package! consult-gh-forge
  :config
  (consult-gh-forge-mode +1)
  (setq consult-gh-forge-timeout-seconds 20))


(use-package! code-review
  :config
  (map! :map code-review-mode-map
        "M-RET" #'magit-diff-visit-worktree-file-other-window)
  (setq code-review-auth-login-marker 'forge)
  (add-hook 'code-review-mode-hook #'emojify-mode))

;; window-rules

(setq switch-to-buffer-obey-display-actions t)
(setq-default switch-to-buffer-in-dedicated-window 'pop)

(setq
 display-buffer-alist
 `(
   ("\\*Buffer List\\*"
    (display-buffer-reuse-window display-buffer-in-side-window)
    (side . top) (slot . 1) (preserve-size . (nil . t)) (window-height . 0.15) (dedicated . side))

   ("\\*\\(?:Tag List\\)\\*\\|^*julia" display-buffer-in-side-window
    (side . right) (slot . 0) (window-width . 0.2) (dedicated . side)
    (preserve-size . (t . nil)))

   ("^\\*magit:\\|^magit-diff" display-buffer-in-side-window
    (side . left) (slot . 3) (window-width . 0.2) (dedicated . side)
    (preserve-size . (t . nil)))

   ("COMMIT_EDITMSG" display-buffer-in-side-window
    (side . left) (slot . 2) (window-width . 0.2) (dedicated . side)
    (preserve-size . (t . nil)))
   ("\\*\\(?:help\\|grep\\|Completions\\|org-python-session\\|Python\\)\\*\\|^*leetcode\\|^*compilation\\|^*Flutter\\|^*pytest\\|^*docker-build-output\\|^*ein\\|^*MATLAB\\|^* docker container" display-buffer-in-side-window
    (side . top) (slot . 4) (preserve-size . (t . nil)) (window-height . 0.15) (dedicated . side))

   ;;("\\*\\(?:shell\\|vterm\\)\\*" display-buffer-in-side-window
   ;;(side . top) (slot . 5) (preserve-size . (nil . t)) (window-height . 0.15) (dedicated . side))

   )
 )

(map! :leader "w x" #'window-toggle-side-windows)

(add-hook 'ediff-before-setup-hook (lambda () (select-frame (make-frame))))

;;
;; Python
;; ---------------------------------------
;; GLOBAL KEYBINDINGS (use only once)
;; ---------------------------------------
;; Normal mode 'g' keys:
;; (map! :n "g d" #'my-lsp-find-definition
;;       :n "g D" #'my-lsp-find-declaration
;;       :n "g r" #'my-lsp-find-references
;;       :n "g i" #'my-lsp-find-implementations)

;; (map! :leader
;;       "c r" #'my-lsp-rename
;;       "c a" #'my-lsp-code-actions
;;       "c d" #'my-lsp-describe-thing-at-point
;;       "c r" #'my-lsp-rename
;;       "c x" #'my-lsp-show-project-diagnostics)

;; ruff
(use-package lazy-ruff
  :defer t
  :hook (python-mode . lazy-ruff-mode)
  :config
  (after! python
    (map! :map python-mode-map
          "C-c f" 'lazy-ruff-lint-format-buffer)
    )
  (defun lazy-ruff-lint-format-buffer ()
    "Format the current Python buffer using ruff before saving."
    (interactive)
    (unless (derived-mode-p 'python-mode 'python-base-mode)
      (user-error "Only python buffers can be linted with ruff"))
    (let ((temp-file (make-temp-file "ruff-tmp" nil ".py")))
      ;; Write buffer to temporary file, format it, and replace buffer contents.
      (write-region nil nil temp-file)
      (lazy-ruff-run-commands temp-file
                              (eq lazy-ruff-only-format-buffer t)
                              (eq lazy-ruff-only-check-buffer t))

      (let ((tmp-buf (generate-new-buffer " *temp*")))
        (with-current-buffer tmp-buf (insert-file-contents temp-file))
        (replace-buffer-contents tmp-buf)
        (kill-buffer tmp-buf))
      ;; Clean up temporary file.
      (delete-file temp-file)
      )
    )
  )

;;; Python LSP Configuration
;;; ========================================
;;; Configure Python LSP with pyright for intelligent code completion,
;;; type checking, and code navigation.

;; (after! lsp-pyright
;;   Use pyright as the primary Python LSP server
;;   (setq lsp-pyright-auto-import-completions t
;;         lsp-pyright-auto-search-paths t
;;         lsp-pyright-use-library-code-for-types t
;;         lsp-pyright-diagnostic-mode "workspace"
;;         lsp-pyright-typechecking-mode "basic"  options: "off", "basic", "strict"
;;         lsp-pyright-multi-root t
;;         lsp-pyright-venv-path "~/.virtualenvs"))  Adjust to your virtualenv location

;; (after! python
;;   ;; Python-specific LSP settings
;;   (setq lsp-pylsp-plugins-pylint-enabled nil  ; Disable pylint if using ruff
;;         lsp-pylsp-plugins-flake8-enabled nil  ; Disable flake8 if using ruff
;;         lsp-pylsp-plugins-pycodestyle-enabled nil
;;         lsp-pylsp-plugins-mccabe-enabled nil
;;         lsp-pylsp-plugins-pyflakes-enabled nil
;;         lsp-pylsp-plugins-autopep8-enabled nil
;;         lsp-pylsp-plugins-yapf-enabled nil)

;; Python interpreter settings
(setq python-shell-interpreter "python3"
      python-indent-guess-indent-offset-verbose nil)

;; Enable LSP automatically in python-mode
(add-hook 'python-mode-hook #'lsp-deferred)

;; Enable which-function-mode to show current function in modeline
(add-hook 'python-mode-hook #'which-function-mode)

;; Python-specific keybindings
;; (map! :map python-mode-map
;;       :localleader
;;       :desc "Format buffer with ruff" "f" #'lazy-ruff-lint-format-buffer
;;       :desc "Execute buffer/region" "e" #'python-shell-send-buffer
;;       :desc "Execute region" "r" #'python-shell-send-region
;;       :desc "Execute function" "d" #'python-shell-send-defun
;;       :desc "Start Python REPL" "p" #'run-python
;;       :desc "Sort imports" "i" #'lsp-organize-imports))

;;; Enhanced completion with corfu for Python
;; (after! corfu
;;   (setq corfu-auto t                  ; Enable auto completion
;;         corfu-auto-delay 0.1          ; Faster completion popup
;;         corfu-auto-prefix 2           ; Minimum prefix length
;;         corfu-cycle t                 ; Enable cycling through candidates
;;         corfu-preselect 'prompt))     ; Preselect first candidate

;;; LSP performance tuning for Python projects
;; (after! lsp-mode
;;   (setq lsp-idle-delay 0.5              ; Delay before updating LSP info
;;         lsp-log-io nil                  ; Disable logging for performance
;;         lsp-enable-file-watchers t      ; Watch file changes
;;         lsp-file-watch-threshold 5000)) ; Increase file watch limit
