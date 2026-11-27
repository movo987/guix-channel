;;; Copyright © 2026 movo987 <me@movo987.0x0f.dev>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (movo987 packages xorg)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (gnu packages xdisorg))

(define-public libdrm-next
  (package
    (inherit libdrm)
    (version "2.4.134")
    (source
     (origin
       (method url-fetch)
       (uri (string-append "https://dri.freedesktop.org/libdrm/libdrm-"
                           version ".tar.xz"))
       (sha256
        (base32
         "159anl407wm8fjnvswiavpq4wxs9mprnnsjcwjzbh3l3az8p8pmc"))))))
