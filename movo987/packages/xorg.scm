;;; Copyright © 2026 movo987 <me@movo987.0x0f.dev>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (movo987 packages xorg)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (gnu packages xdisorg))

;; Guix ships 2.4.124 and wlroots needs at least 2.4.134.  Drop this package
;; once Guix's own libdrm reaches that version.
(define-public libdrm-next
  (package
    (inherit libdrm)
    (name "libdrm-next")
    (version "2.4.134")
    (properties '((upstream-name . "libdrm")))
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://dri.freedesktop.org/libdrm/libdrm-"
                           version ".tar.xz"))
       (sha256
        (base32
         "159anl407wm8fjnvswiavpq4wxs9mprnnsjcwjzbh3l3az8p8pmc"))))))
