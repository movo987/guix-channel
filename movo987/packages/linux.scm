;;; Copyright © 2026 movo987 <me@movo987.0x0f.dev>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (movo987 packages linux)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module (guix utils)
  #:use-module ((guix licenses) #:prefix license:)
  #:use-module (gnu packages linux)
  #:use-module (gnu packages llvm)
  #:export (linux-zako
            linux-zako-headers))

(define %linux-zako-version "7.3.8")

(define %linux-zako-commit
  "2a0bbb9f5911c9895dc18f811cd344faf78da84b")

(define %linux-zako-zen-patch
  (origin
    (method url-fetch)
    (uri (string-append
          "https://git.0x0f.dev/movo987/linux-libre-zen-bore/plain/"
          "releases/v7.3.8-zen.bore1/patches/0001-zen-7.3.8-zen1.patch"))
    (file-name "linux-zako-0001-zen.patch")
    (sha256
     (base32 "1pwrcvr8xwdmpi91rf04zlhxic5v0rjnrjmr1jlvj8yqh0k9ww7i"))))

(define %linux-zako-bore-patch
  (origin
    (method url-fetch)
    (uri (string-append
          "https://git.0x0f.dev/movo987/linux-libre-zen-bore/plain/"
          "releases/v7.3.8-zen.bore1/patches/0002-sched-bore-7.0.0.patch"))
    (file-name "linux-zako-0002-bore.patch")
    (sha256
     (base32 "0139782ja1ziq8cb9hyhc4pgxs1a6z6109c97mva9c8l72dr4bbd"))))

(define %linux-zako-source
  (origin
    (method url-fetch)
    (uri (string-append
          "https://www.linux-libre.fsfla.org/pub/linux-libre/releases/"
          %linux-zako-version "-gnu/linux-libre-"
          %linux-zako-version "-gnu.tar.xz"))
    (sha256
     (base32 "0s4ssk92zmyn01yydk34ykaymv8ci9hwasqpcyyhrcs9zhh6822i"))
    (patches (list %linux-zako-zen-patch
                   %linux-zako-bore-patch))))

(define %linux-zako-defconfig
  (origin
    (method url-fetch)
    (uri (string-append
          "https://git.0x0f.dev/movo987/linux-zako/plain/defconfig?id="
          %linux-zako-commit))
    (file-name "linux-zako-defconfig")
    (sha256
     (base32 "18ab9ynsmyyaaza2p1m09983pka8hf6cwqnn18nb5ym9v7r5l8gp"))))

(define %linux-zako-base
  (customize-linux
   #:name "linux-zako"
   #:linux (package
             (inherit linux-libre)
             (version %linux-zako-version)
             (source %linux-zako-source))
   #:defconfig %linux-zako-defconfig))

(define-public linux-zako
  (package
    (inherit %linux-zako-base)
    (native-inputs
     (modify-inputs (package-native-inputs %linux-zako-base)
       (prepend clang lld llvm)))
    (arguments
     (substitute-keyword-arguments (package-arguments %linux-zako-base)
       ((#:phases phases)
        #~(modify-phases #$phases
            (add-before 'configure 'set-llvm
              (lambda _ (setenv "LLVM" "1")))
            (add-before 'build 'set-ld-library-path
              (lambda* (#:key inputs native-inputs #:allow-other-keys)
                (let ((openssl (assoc-ref (or native-inputs inputs)
                                          "openssl")))
                  (when openssl
                    (setenv "LD_LIBRARY_PATH"
                            (string-append openssl "/lib"))))))))
       ((#:make-flags make-flags '())
        #~(list "LLVM=1"))))
    (synopsis "Linux-libre kernel with Zen patches and BORE")
    (description
     "Linux-libre kernel with the Zen patchset and the BORE scheduler,
configured for ShinKouyo's desktop system.")
    (home-page "https://git.0x0f.dev/movo987/linux-zako.git")
    (license license:gpl2)))

(define-public linux-zako-headers
  (package
    (inherit linux-libre-headers)
    (name "linux-zako-headers")
    (version %linux-zako-version)
    (source (origin
              (inherit %linux-zako-source)
              (patches '())))
    (synopsis "Linux-zako kernel headers")
    (description "Headers of the Linux-zako kernel.")))
