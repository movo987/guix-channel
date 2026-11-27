;;; Copyright © 2026 movo987 <me@movo987.0x0f.dev>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (movo987 packages window-management)
  #:use-module (guix packages)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix git-download)
  #:use-module (guix build-system meson)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages ghostscript)
  #:use-module (gnu packages gl)
  #:use-module (gnu packages gtk)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages lua)
  #:use-module (gnu packages man)
  #:use-module (gnu packages pciutils)
  #:use-module (gnu packages pcre)
  #:use-module (gnu packages pkg-config)
  #:use-module (gnu packages readline)
  #:use-module (gnu packages vulkan)
  #:use-module (gnu packages web)
  #:use-module (gnu packages wm)
  #:use-module (gnu packages xdisorg)
  #:use-module (gnu packages xorg)
  #:use-module (movo987 packages freedesktop)
  #:use-module (movo987 packages xorg))

;; The source bundles a modified wlroots 0.21, statically linked.  No packaged
;; wlroots matches that version, so the bundled copy stays.
(define-public sway-scroll
  (package
    (name "sway-scroll")
    (version "1.12.21")
    (source
     (origin
       (method git-fetch)
       (uri (git-reference
             (url "https://github.com/dawsers/scroll")
             (commit version)))
       (file-name (git-file-name name version))
       (sha256
        (base32
         "1hh20bmcmzdc03kgffz5jwkc5wd4spj7ywqywjmp4qwz1px8ql2s"))))
    (build-system meson-build-system)
    (arguments
     (list
      #:configure-flags
      #~(list "-Dsd-bus-provider=basu"
              "-Dtray=enabled"
              "-Dgdk-pixbuf=enabled"
              "-Dman-pages=enabled")
      #:phases
      #~(modify-phases %standard-phases
          (add-after 'unpack 'adjust-build-metadata
            (lambda _
              (substitute* "meson.build"
                (("version: '1.13-dev'")
                 (string-append "version: '" #$version "'"))
                (("dependency\\('lua', version: '>=5.4'\\)")
                 "dependency('lua-5.4', version: '>=5.4')"))))
          (add-after 'install 'install-portals-conf
            (lambda* (#:key outputs #:allow-other-keys)
              (let ((out (assoc-ref outputs "out")))
                (call-with-output-file "scroll-portals.conf"
                  (lambda (port)
                    (display "[preferred]
default=gtk
org.freedesktop.impl.portal.ScreenCast=wlr
org.freedesktop.impl.portal.Screenshot=wlr
org.freedesktop.impl.portal.Inhibit=none
"
                             port)))
                (install-file "scroll-portals.conf"
                              (string-append out
                                             "/share/xdg-desktop-portal"))))))))
    (inputs
     (list basu
           cairo
           eudev
           gdk-pixbuf
           json-c
           lcms
           libdisplay-info
           libdrm-next
           libevdev
           libinput
           libliftoff
           libseat
           libxkbcommon
           lua-5.4
           mesa
           pango
           pcre2
           pixman
           readline
           vulkan-loader
           wayland
           wayland-protocols-next))
    (native-inputs
     (list glslang
           hwdata
           pkg-config
           scdoc
           vulkan-headers
           wayland-protocols-next))
    (home-page "https://github.com/dawsers/scroll")
    (synopsis "Wayland compositor with a scrolling layout")
    (description
     "Scroll is a Wayland compositor forked from Sway.  It supports only a
scrolling layout, similar to PaperWM and niri, and keeps Sway's configuration
language, IPC and Lua scripting.")
    (license license:expat)))
