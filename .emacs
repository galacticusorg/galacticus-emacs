(modify-frame-parameters nil '((wait-for-wm . nil)))
;; .emacs

;;; uncomment this line to disable loading of "default.el" at startup
;; (setq inhibit-default-init t)

;; turn on font-lock mode
(global-font-lock-mode t)

(add-to-list 'load-path "~/.emacs.d/progmodes/")
(require 'f90plus)
(require 'outline-f90)
(require 'galacticus-docs)
;; C-c C-g opens the documentation for the functionClass at point, in both
;; source files and parameter files.
(galacticus-docs-setup)
(require 'package)
(setq package-archives
      '(("melpa" . "https://melpa.org/packages/")
        ("gnu" . "https://elpa.gnu.org/packages/")
        ("org" . "http://orgmode.org/elpa/")))

;; enable visual feedback on selections
(setq transient-mark-mode t)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(diff-hl-async-inhibit-functions '(diff-hl-with-editor-p file-remote-p))
 '(diff-hl-disable-on-remote nil)
 '(diff-hl-update-async t)
 '(f90-break-delimiters "[-+\\*/><=, \11]")
 '(fill-column 130)
 '(fortran-continuation-indent 1)
 '(fortran-do-indent 1)
 '(fortran-if-indent 1)
 '(fortran-structure-indent 1)
 '(global-diff-hl-mode t)
 '(org-agenda-files '("~/Orgzly/ToDo.org"))
 '(package-selected-packages
   '(diff-hl apache-mode async bar-cursor bm boxquote browse-kill-ring company csv-mode diminish eproject folding graphviz-dot-mode helm helm-core htmlize initsplit session tabbar org texfrag melpa-upstream-visit lsp-mode yaml-mode fringe-helper use-package polymode fortpy f90-interface-browser dockerfile-mode color-theme-modern))
 '(preview-gs-command "/home/abensonca/Galacticus/Tools/bin/gs-9540-linux-x86_64")
 '(preview-pdf-color-adjust-method t)
 '(texfrag-setup-alist
   '((texfrag-html html-mode)
     (texfrag-eww eww-mode)
     (texfrag-sx sx-question-mode)
     (texfrag-prog prog-mode)
     (texfrag-trac-wiki trac-wiki-mode)
     (texfrag-markdown markdown-mode)
     (texfrag-org org-mode)
     (galacticus-texfrag-rst rst-mode sgml-mode)))
 '(texfrag-subdir "/home/abensonca/Scratch/texfrag")
 '(tramp-ssh-controlmaster-options
   "-o ControlPath=~/.ssh/control:%%h:%%p:%%r -o ControlMaster=auto -o ControlPersist=yes" t)
 '(vc-follow-symlinks t)
 '(warning-suppress-log-types '((org-element-cache)))
 '(warning-suppress-types '((comp))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(preview-face ((t (:background "black" :foreground "white"))))
 '(preview-reference-face ((t nil))))

(setq vc-ignore-dir-regexp
      (format "\\(%s\\)\\|\\(%s\\)"
	      vc-ignore-dir-regexp
	      tramp-file-name-regexp))

(setq load-path
      (append '("~/.emacs.d/polymode")
              load-path))
(require 'polymode)
;; move polymode's prefix off M-n (used for diff-hl-next-hunk) to C-c n
(define-key polymode-minor-mode-map (kbd "M-n") nil)
(define-key polymode-minor-mode-map (kbd "C-c n") 'polymode-map)

(define-hostmode poly-f90plus-hostmode :mode 'f90plus-mode)

;; Modified XML match that works with a proposed block comment form
(define-innermode poly-xml-f90plus-innermode
  :mode 'sgml-mode
  :head-matcher (rx line-start (* (any space)) "!![")
  :tail-matcher (rx "!!]" (* (any space)) line-end)
  :head-mode 'host
  :tail-mode 'host
  )

;; reStructuredText documentation blocks, delimited by !!{RST ... !!}
(define-innermode poly-rst-f90plus-innermode
  :mode 'rst-mode
  :head-matcher (rx line-start (* (any space)) "!!{RST")
  :tail-matcher (rx "!!}" (* (any space)) line-end)
  :head-mode 'host
  :tail-mode 'host
  )

(define-polymode poly-f90plus-xml-mode
  :hostmode 'poly-f90plus-hostmode
  :innermodes '(poly-xml-f90plus-innermode poly-rst-f90plus-innermode))

;; Fill paragraphs within the current span only. Otherwise filling the last
;; paragraph of a block joins the block's opening delimiter (e.g. "!!{RST") onto
;; the Fortran line above it. Polymode provides this advice but leaves it off.
(pm-around-advice 'fill-paragraph #'pm-execute-narrowed-to-span)

;; Render reStructuredText math with texfrag: inline :math:`...` roles, and
;; ".. math::" directives, whose body runs to the next blank line (or to the
;; end of the enclosing block). Used in the RST blocks and also in the XML
;; blocks, whose <description> elements are RST too; there the text is
;; XML-escaped, so entities are decoded before LaTeX sees it.
(defun galacticus-texfrag-rst-filter (text)
  "Decode the XML entities that can appear in math inside XML blocks."
  (dolist (entity '(("&lt;" . "<") ("&gt;" . ">") ("&quot;" . "\"") ("&amp;" . "&")) text)
    (setq text (replace-regexp-in-string (car entity) (cdr entity) text t t))))

(defun galacticus-texfrag-rst ()
  "Texfrag setup for reStructuredText math in Galacticus sources."
  (setq texfrag-comments-only nil
        texfrag-frag-alist
        `((":math:`" "`" "$" "$" :filter galacticus-texfrag-rst-filter)
          (,(concat "^[ \t]*\\.\\. math::[ \t]*\n"
                    "\\(?:[ \t]+:[a-z]+:.*\n\\)*"      ; options such as :label:
                    "\\(?:[ \t]*\n\\)?")               ; the blank line before the body
           "\\(\\)\n[ \t]*\\(?:$\\|</\\|!!}\\)"
           "\\\\begin{equation*}\\\\begin{split}" "\\\\end{split}\\\\end{equation*}"
           :display t :end-group-number 1 :filter galacticus-texfrag-rst-filter))))

(setq max-lisp-eval-depth 10000)
(setq max-specpdl-size 10000)

(setq auto-mode-alist
      (append auto-mode-alist
              '(("\\.inc$" . f90plus-mode)
              ("\\.Inc$" . f90plus-mode)
              ("\\.inc90$" . f90plus-mode)
              ("\\.Inc90$" . f90plus-mode)
              ("\\.F90$" . f90plus-mode)
              ("\\.f90t$" . f90plus-mode)
              ("\\.F90t$" . f90plus-mode))))

(add-to-list 'auto-mode-alist '("\\.F90$" . poly-f90plus-xml-mode))

;; Make F5 refresh the current buffer.
(defun refresh-file ()
  (interactive)
  (revert-buffer t t t)
  )

(global-set-key [f5] 'refresh-file)
;; single-key shortcut for C-x r k
(global-set-key [f6] 'kill-rectangle)

(global-set-key (kbd "s-|") (kbd "¦"))

;; (customize-set-variable
;;  'tramp-ssh-controlmaster-options
;;  (concat
;;   "-o ControlPath=~/.ssh/control:%%h:%%p:%%r "
;;   "-o ControlMaster=auto -o ControlPersist=yes"))

(require 'package)
(let* ((no-ssl (and (memq system-type '(windows-nt ms-dos))
                    (not (gnutls-available-p))))
       (proto (if no-ssl "http" "https")))
  (when no-ssl (warn "\
Your version of Emacs does not support SSL connections,
which is unsafe because it allows man-in-the-middle attacks.
There are two things you can do about this warning:
1. Install an Emacs version that does support SSL and be safe.
2. Remove this warning from your init file so you won't see it again."))
  (add-to-list 'package-archives (cons "melpa" (concat proto "://melpa.org/packages/")) t)
  ;; Comment/uncomment this line to enable MELPA Stable if desired.  See `package-archive-priorities`
  ;; and `package-pinned-packages`. Most users will not need or want to do this.
  (add-to-list 'package-archives (cons "melpa-stable" (concat proto "://stable.melpa.org/packages/")) t)
  )
(package-initialize)

;; Please set your themes directory to 'custom-theme-load-path
(add-to-list 'custom-theme-load-path
	     (file-name-as-directory "~/.emacs-themes"))

;; load your favorite theme
(load-theme 'dark-laptop t t)
(enable-theme 'dark-laptop)

;; org mode todo statuses
(setq org-todo-keywords
      '((sequence "TODO" "ONHOLD" "INPROGRESS" "|" "DONE")))

;; org mode priority typefaces
(setq org-priority-faces '((?A . (:foreground "green" :weight 'bold))
                           (?B . (:foreground "yellow"))
                           (?C . (:foreground "red"))))

;; Set texfrag-mode to be on globally in buffers that support it
(texfrag-global-mode)

;; Load the diff-hl package
(global-diff-hl-mode)
;; easier-to-type hunk navigation than C-x v ] / C-x v [
(global-set-key (kbd "M-n") 'diff-hl-next-hunk)
(global-set-key (kbd "M-p") 'diff-hl-previous-hunk)
;; because I just use git
(setq vc-handled-backends '(Git)) 
;; this would allow diff-hl to work over Tramp, but it causes freezes
(setq vc-ignore-dir-regexp "\\`\\(?:[\\/][\\/][^\\/]+[\\/]\\|/\\(?:net\\|afs\\|\\.\\.\\.\\)/\\)\\'")

;; Ignore tramp reentrant errors.
(setq debug-ignored-errors
      (cons 'remote-file-error debug-ignored-errors))

(put 'narrow-to-region 'disabled nil)
