(defpackage #:autolith-www
  (:documentation "Autolith's static site and its local copy editor, generated with HSX.")
  (:use #:cl)
  (:import-from #:hsx #:hsx #:defcomp #:render-to-string)
  (:import-from #:hsx/element #:create-element)
  (:export #:site-build
           #:edit-server-start
           #:edit-server-stop))
