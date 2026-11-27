;;; Copyright © 2026 movo987 <me@movo987.0x0f.dev>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (movo987 packages freedesktop)
  #:use-module (guix packages)
  #:use-module (guix git-download)
  #:use-module (gnu packages freedesktop))

;; Guix ships 1.45 and wlroots needs at least 1.48.  1.49 and 1.50 cannot be
;; built here: both call dependency('wayland-scanner') and Guix's wayland is
;; 1.24, which provides no wayland-scanner.pc.  Drop this package once Guix's
;; own wayland-protocols reaches 1.48.
(define-public wayland-protocols-next
  (package
    (inherit wayland-protocols)
    (name "wayland-protocols-next")
    (version "1.48")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://gitlab.freedesktop.org/wayland/wayland-protocols")
             (commit version)))
       (file-name (git-file-name "wayland-protocols" version))
       (sha256
        (base32
         "0zqnn7bwqzifchjhclrrcqnp39cpd3nnf6nbd9bav2hwhcx92mwy"))))))
