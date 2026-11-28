(in-package #:autolith-www)

(defparameter *edit-panel* nil
  "A function rendering the editing panel, installed by the editing server.")

(defun ink-threshold-filter ()
  "Render the shared one-bit filter without reading pixels back from a canvas."
  (flet ((channel (tag paper)
           ;; The discrete table switches from ink to paper at 10/17 = 150/255.
           (create-element tag
                           (list ':type "discrete"
                                 ':tablevalues (format nil "0 0 0 0 0 0 0 0 0 0~{ ~a~}"
                                                      (make-list 7 :initial-element paper)))
                           nil)))
    (let* ((luminance (create-element ':fecolormatrix
                                      '(:values ".299 .587 .114 0 0 .299 .587 .114 0 0 .299 .587 .114 0 0 0 0 0 1 0")
                                      nil))
           (transfer  (create-element ':fecomponenttransfer nil
                                      (list (channel ':fefuncr "1")
                                            (channel ':fefuncg ".996078431")
                                            (channel ':fefuncb ".980392157"))))
           (filter    (create-element ':filter '(:id "ink-threshold" :color-interpolation-filters "sRGB")
                                      (list luminance transfer))))
      (hsx
        (svg :width "0" :height "0" :style "position:absolute" :aria-hidden "true"
          (create-element ':defs nil (list filter)))))))

(defun site-page ()
  "Compose the landing page from HSX components and editable copy."
  (let ((title       (content-text ':site ':title))
        (description (content-text ':site ':description))
        (url         (content-text ':site ':url)))
    (hsx
      (html :lang "en" :data-still (when *edit-mode* "1")
        (head
          (meta :charset "UTF-8")
          (meta :name "viewport" :content "width=device-width, initial-scale=1, viewport-fit=cover")
          (title title)
          (meta :name "description" :content description)
          (meta :name "theme-color" :content "#fffefa")
          (link :rel "canonical" :href url)
          (link :rel "icon" :href "logo/favicon.svg" :type "image/svg+xml")
          (meta :property "og:title" :content title)
          (meta :property "og:description" :content description)
          (meta :property "og:type" :content "website")
          (meta :property "og:url" :content url)
          (meta :property "og:image" :content (concatenate 'string url "/og.png"))
          (meta :property "og:image:width" :content "1200")
          (meta :property "og:image:height" :content "630")
          (meta :property "og:image:alt"
                :content  "Autolith, the self-modifying Common Lisp neurosymbolic agent, beside its rock mascot.")
          (meta :name "twitter:card" :content "summary_large_image")
          (meta :name "twitter:image" :content (concatenate 'string url "/og.png"))
          (link :rel "preload" :href "fonts/cmu-typewriter-regular.woff2"
                :as "font" :type "font/woff2" :crossorigin t)
          (link :rel "preload" :href "fonts/times-new-roman-regular.woff2"
                :as "font" :type "font/woff2" :crossorigin t)
          (link :rel "stylesheet" :href "css/site.css")
          (when *edit-mode*
            (hsx (link :rel "stylesheet" :href "edit/editor.css")))
          (script :type "module" :src "js/main.js")
          (when *edit-mode*
            (hsx (script :type "module" :src "edit/editor.js"))))
        (body
          (ink-threshold-filter)
          (a :class "skip" :href "#main" "Skip to content")
          (~navigation)
          (main :id "main"
            (span :id "top")
            (~section-hero)
            (~section-mutation)
            (~plate :kind "mobius")
            (~section-knowledge)
            (~plate :kind "corpus")
            (~section-tasks)
            (~plate :kind "branches")
            (~section-missions)
            (~plate :kind "moire")
            (~section-yours)
            (~plate :kind "layers")
            (~section-context)
            (~section-screenshots)
            (~section-install)
            (~section-friends))
          (div :class "swell" :aria-hidden "true" (canvas :id "swell"))
          (~section-footer)
          (when *edit-panel*
            (funcall *edit-panel*)))))))
