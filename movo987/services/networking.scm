;;; Copyright © 2026 movo987 <me@movo987.0x0f.dev>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (movo987 services networking)
  #:use-module (gnu services)
  #:use-module (gnu services shepherd)
  #:use-module (guix gexp)
  #:use-module (guix records)
  #:use-module (movo987 packages p2p)
  #:export (easytier-configuration
            easytier-configuration?
            easytier-service-type))

(define-record-type* <easytier-configuration>
  easytier-configuration make-easytier-configuration
  easytier-configuration?
  (easytier easytier-configuration-easytier (default easytier))
  (config-file easytier-configuration-config-file)
  (extra-options easytier-configuration-extra-options (default '())))

(define (easytier-shepherd-service config)
  (let ((easytier (easytier-configuration-easytier config))
        (config-file (easytier-configuration-config-file config))
        (extra-options (easytier-configuration-extra-options config)))
    (list
     (shepherd-service
      (documentation "Run the EasyTier peer-to-peer VPN node.")
      (provision '(easytier))
      (requirement '(networking))
      (start #~(make-forkexec-constructor
                (list #$(file-append easytier "/bin/easytier-core")
                      "-c" #$config-file
                      #$@extra-options)
                #:log-file "/var/log/easytier.log"))
      (stop #~(make-kill-destructor))
      (respawn? #t)))))

(define easytier-service-type
  (service-type
   (name 'easytier)
   (extensions
    (list (service-extension shepherd-root-service-type
                             easytier-shepherd-service)))
   (description "Run the EasyTier peer-to-peer VPN node as a shepherd service.")
   (default-value (easytier-configuration
                   (config-file
                    (plain-file "easytier.toml" ""))))))
