;; -*- lexical-binding: t; -*-
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; shells
(setq system-shells '((gnu/linux . "/bin/bash")
                      (darwin . "/opt/homebrew/bin/bash")))

;; spellcheck
(setopt ispell-program-name "aspell")

;; general editing
(defun copy-buffer-name ()
  (interactive)
  (let ((file-name (buffer-file-name)))
    (kill-new file-name)
    file-name))

(global-set-key (kbd "C-c f") #'copy-buffer-name)

;; general formatting
(setq subword-mode t)

;; tree sitting
(setq treesit-language-source-alist
   '((bash "https://github.com/tree-sitter/tree-sitter-bash" "v0.23.3")
     (cmake "https://github.com/uyha/tree-sitter-cmake")
     (css "https://github.com/tree-sitter/tree-sitter-css")
     (elisp "https://github.com/Wilfred/tree-sitter-elisp")
     (go "https://github.com/tree-sitter/tree-sitter-go" "v0.23.4")
     (gomod "https://github.com/camdencheek/tree-sitter-go-mod")
     (html "https://github.com/tree-sitter/tree-sitter-html")
     (javascript "https://github.com/tree-sitter/tree-sitter-javascript" "v0.25.0" "src")
     (jsdoc "https://github.com/tree-sitter/tree-sitter-jsdoc" "v0.25.0" "src")
     (json "https://github.com/tree-sitter/tree-sitter-json")
     (make "https://github.com/alemuller/tree-sitter-make")
     (markdown "https://github.com/tree-sitter-grammars/tree-sitter-markdown" "v0.2.3" "tree-sitter-markdown/src")
     (markdown-inline "https://github.com/tree-sitter-grammars/tree-sitter-markdown" "v0.2.3" "tree-sitter-markdown-inline/src")
     (nix "https://github.com/nix-community/tree-sitter-nix")
     (python "https://github.com/tree-sitter/tree-sitter-python")
     (rust "https://github.com/tree-sitter/tree-sitter-rust" "v0.23.3")
     (toml "https://github.com/tree-sitter/tree-sitter-toml")
     (tsx "https://github.com/tree-sitter/tree-sitter-typescript" "master" "tsx/src")
     (typescript "https://github.com/tree-sitter/tree-sitter-typescript" "master" "typescript/src")
     (yaml "https://github.com/ikatyang/tree-sitter-yaml")))

;; eglot
(setq eglot-server-programs
      '(((typescript-ts-mode tsx-ts-mode) "typescript-language-server" "--stdio")
        ((go-ts-mode) "gopls")
        ((rust-mode) "rust-analyzer")
        ((terraform-mode) "terraform-ls" "serve")))

;; org
(setq zet-file "~/org/zet.org")
(setopt org-agenda-files `(,zet-file))
(setopt org-refile-targets `((,zet-file . (:maxlevel . 5))))
(setopt org-id-link-to-org-use-id t)
(setopt org-agenda-restore-windows-after-quit t)
(setopt org-agenda-follow-indirect t)
(setopt org-agenda-start-with-follow-mode t)
(setopt org-capture-templates
        `(("a" "Analysis" entry (file+headline ,zet-file "Unfiled") "* %^{Title}\n:PROPERTIES:\n:ID: %(org-id-new)\n:TIMESTAMP: %t\n:END:\n\n%?")
          ("f" "File" entry (file+headline ,zet-file "Unfiled") "* %^{Title} (%f)\n:PROPERTIES:\n:ID: %(org-id-new)\n:TIMESTAMP: %t\n:END:\n\n%?\n\n[[%L][Source]]")
          ("l" "Link" entry (file+headline ,zet-file "Unfiled") "* %^{Title}\n:PROPERTIES:\n:ID: %(org-id-new)\n:TIMESTAMP: %t\n:END:\n\n%?\n\n[[%^{URL}][Source]]")
          ("r" "Reference" entry (file+headline ,zet-file "Unfiled") "* %^{Title}\n:PROPERTIES:\n:ID: %(org-id-new)\n:TIMESTAMP: %t\n:END:\n\n%?\n\n[[%L][Source]]")))

(use-package org
  :config
  (require 'ox-md)
  :hook
  ((org-mode . visual-line-mode))
  :bind
  (("C-c o l" . org-store-link)
   ("C-c o a" . org-agenda)
   ("C-c o c" . org-capture)))

;; citations
(use-package bibtex
  :custom
  (bibtex-maintain-sorted-entries t))

(use-package vertico
  :ensure t
  :init
  (vertico-mode))

(use-package orderless
  :ensure t
  :custom
  (completion-styles '(orderless basic partial-completion)))

(use-package citar
  :ensure t
  :custom
  (org-cite-global-bibliography '("~/bib/references.bib"))
  (org-cite-insert-processor 'citar)
  (org-cite-follow-processor 'citar)
  (org-cite-activate-processor 'citar)
  (citar-bibliography org-cite-global-bibliography)
  (citar-link-fields '((url . "%s")
                       (rfc . "https://www.rfc-editor.org/info/rfc%s")
                       (emacs . "https://www.gnu.org/software/emacs/manual/html_node/%s/")))
  ;; optional: org-cite-insert is also bound to C-c C-x C-@
  :bind
  (:map org-mode-map :package org ("C-c b" . #'org-cite-insert))
  :hook
  (org-mode . citar-capf-setup))

(setopt bibtex-entry-format '(opts-or-alts required-fields numerical-fields realign))

;; distraction
(setopt display-time-mode t)
(setopt display-battery-mode t)
(setopt display-time-24hr-format t)
(setopt tool-bar-mode nil)
(setopt menu-bar-mode nil)
(global-set-key (kbd "C-c m") #'man)

;; auth
(setq system-auth-sources '(gnu/linux ((:source (:secrets "Login")))
                            darwin ((:source (:macos-keychain-internet "default")))))
(setopt auth-sources (or (plist-get system-auth-sources system-type) '("~/.authinfo")))
(setopt auth-source-debug t)
(setopt auth-source-do-cache nil)

;; AI
(defun pilish-sandbox ()
  (let* ((proj (project-current))
         (proj-root (if proj (project-root proj) default-directory))
         (root-path (expand-file-name proj-root)))
    `("sbx"
      "env"
      "exec"
      ,root-path
      "--"
      "pi")))

(advice-add 'pilish :before
            (lambda (&rest _)
              (setopt pilish-executable (pilish-sandbox))))

;; Packages
(use-package exec-path-from-shell
  :ensure t
  :init
  (exec-path-from-shell-initialize))

(use-package project
  :config
  (setopt project-vc-extra-root-markers '("Cargo.toml" "go.mod" "tsconfig.json")))

(use-package magit
  :ensure t
  :bind
  (("C-c g l" . magit-list-repositories))
  :init
  (setopt magit-repository-directories '(("~/src/" . 4)))
  (setopt magit-repolist-columns
          '(("Name" 25 magit-repolist-column-ident nil)
            ("Branch" 25 magit-repolist-column-branch nil)
            ("F" 3 magit-repolist-column-flags nil)
            ("Path" 99 magit-repolist-column-path nil)))
  (setopt auto-revert-buffer-list-filter
          'magit-auto-revert-repository-buffer-p))

(use-package mermaid-mode
  :ensure t)

(use-package markdown-mode
  :ensure t
  :config
  (setopt markdown-command "multimarkdown")
  (setopt markdown-split-window-direction 'below)
  :hook
  ((markdown-mode . visual-line-mode)))

(use-package rfc-mode
  :ensure t)

(use-package yaml-mode
  :ensure t)

(use-package dockerfile-mode
  :ensure t)

(use-package rust-mode
  :ensure t
  :init
  (setq rust-mode-treesitter-derive t)
  (setq rust-format-on-save t)
  :hook ((rust-mode . eglot-ensure)))

(use-package terraform-mode
  :ensure t
  :init
  (setopt terraform-command "tofu"))

(use-package prettier-js
  :ensure t
  :init
  (setopt prettier-js-use-modules-bin t))

(use-package git-link
  :ensure t
  :bind (("C-c l" . git-link)))

(use-package protobuf-mode
  :ensure t)

(use-package envrc
  :ensure t
  :hook (after-init . envrc-global-mode))

(use-package go-ts-mode
  :mode "\\.go\\'"
  :ensure t
  :hook ((go-ts-mode . eglot-ensure)
         (before-save . eglot-format-buffer)))

(use-package go-mod-ts-mode
  :mode "/go.mod\\'"
  :hook
  ((go-ts-mode . eglot-ensure)
   (before-save . eglot-format-buffer)))

(use-package man
  :bind (("C-c m" . man)))

(use-package nix-ts-mode
  :mode "\\.nix\\'")

(use-package consult
  :ensure t
  :bind (("M-s g" . consult-git-grep)))

(defun maybe-use-prettier ()
  "Enable `prettier-js-mode' if an rc file is located."
  (if (locate-dominating-file default-directory ".prettierrc")
      (prettier-js-mode +1)))

(use-package typescript-ts-mode
  :mode "\\.ts\\'"
  :hook
  ((typescript-ts-mode . maybe-use-prettier)
   (typescript-ts-mode . (lambda () (setq tab-width 2)))))

(use-package tsx-ts-mode
  :mode "\\.tsx\\'"
  :hook
  ((typescript-tsx-mode . maybe-use-prettier)
   (typescript-tsx-mode . (lambda () (setq tab-width 2)))))

(use-package vterm
  :ensure t
  :bind ("C-c v" . vterm)
  :init (setopt vterm-shell (alist-get system-type system-shells "/bin/bash")))

(use-package pilish
  :ensure t)

(setopt js-indent-level 2)
(setopt indent-tabs-mode nil)
(setopt column-number-mode t)

;; mermaid
(setopt mermaid-mmdc-location "/usr/local/bin/docker")
(setopt mermaid-flags "run -u 502 --rm -v /tmp:/tmp ghcr.io/mermaid-js/mermaid-cli/mermaid-cli:11.4.0 --theme neutral")

;; set a default font size
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-enabled-themes '(kandinsky))
 '(custom-safe-themes
   '("69b3d2c69408ff11b10d694e5c6c36d4cddfa6cd7c8d810f860e82de71006a80"
     "5fae372b34cd430facfda55f43b54e6971c2aef458c455537a3f689f2b4f18c8"
     "26ea4f99a470096bfa6ada7ee97e97e713ec6c9174b37a19e1856bc863024cc5"
     "d09c75617fa7ba510c0990b0f9e477a0ae0c0791af3f1dd9f4a53ef2d7b299ac" default))
 '(package-selected-packages
   '(citar consult dockerfile-mode envrc exec-path-from-shell forge git-link lab magit markdown-mode
           mermaid-mode orderless pilish prettier-js protobuf-mode rfc-mode rust-mode terraform-mode
           vertico vterm yaml-mode))
 '(pi-coding-agent-grammar-declined-set
   '(c cpp ruby java lua dockerfile c-sharp clojure elixir haskell heex kotlin php scala))
 '(pilish-grammar-declined-set '(javascript))
 '(warning-suppress-types '((auto-save))))

(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:inherit nil :extend nil :stipple nil :background "#f7f3e9" :foreground "#242322" :inverse-video nil :box nil :strike-through nil :overline nil :underline nil :slant normal :weight regular :height 105 :width normal :foundry "IBM" :family "IBM Plex Mono")))))
