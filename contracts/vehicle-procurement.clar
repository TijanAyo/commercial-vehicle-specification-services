;; Commercial Vehicle Specification and Procurement Smart Contract
;; Manages vehicle needs assessment, specifications, vendor coordination

(define-constant ERR-UNAUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-INVALID-STATUS (err u102))
(define-constant ERR-QUOTE-EXISTS (err u103))

(define-data-var procurement-counter uint u0)
(define-data-var owner principal tx-sender)

(define-map procurements
  { id: uint }
  { client-name: (string-ascii 100),
    vehicle-type: (string-ascii 50),
    quantity: uint,
    specifications: (string-ascii 256),
    status: (string-ascii 20),
    created-by: principal,
    budget: uint }
)

(define-map vendor-quotes
  { procurement-id: uint }
  { vendor-name: (string-ascii 100),
    quote-price: uint,
    delivery-days: uint,
    quality-rating: uint,
    submitted-by: principal }
)

(define-map assessment-records
  { procurement-id: uint }
  { assessment-id: uint,
    needs-description: (string-ascii 256),
    assessment-completed: bool,
    verified-by: principal }
)

(define-public (initiate-procurement (client-name (string-ascii 100))
                                     (vehicle-type (string-ascii 50))
                                     (quantity uint)
                                     (specifications (string-ascii 256))
                                     (budget uint))
  (let ((proc-id (var-get procurement-counter)))
    (map-insert procurements
      { id: proc-id }
      { client-name: client-name,
        vehicle-type: vehicle-type,
        quantity: quantity,
        specifications: specifications,
        status: "assessment",
        created-by: tx-sender,
        budget: budget })
    (var-set procurement-counter (+ proc-id u1))
    (ok proc-id)))

(define-public (submit-vendor-quote (procurement-id uint)
                                    (vendor-name (string-ascii 100))
                                    (quote-price uint)
                                    (delivery-days uint)
                                    (quality-rating uint))
  (let ((procurement (map-get? procurements { id: procurement-id })))
    (if (is-some procurement)
      (begin
        (map-insert vendor-quotes
          { procurement-id: procurement-id }
          { vendor-name: vendor-name,
            quote-price: quote-price,
            delivery-days: delivery-days,
            quality-rating: quality-rating,
            submitted-by: tx-sender })
        (ok true))
      ERR-NOT-FOUND)))

(define-public (complete-assessment (procurement-id uint)
                                    (assessment-id uint)
                                    (needs-desc (string-ascii 256)))
  (let ((procurement (map-get? procurements { id: procurement-id })))
    (if (is-some procurement)
      (begin
        (map-insert assessment-records
          { procurement-id: procurement-id }
          { assessment-id: assessment-id,
            needs-description: needs-desc,
            assessment-completed: true,
            verified-by: tx-sender })
        (ok true))
      ERR-NOT-FOUND)))

(define-read-only (get-procurement (procurement-id uint))
  (map-get? procurements { id: procurement-id }))

(define-read-only (get-vendor-quote (procurement-id uint))
  (map-get? vendor-quotes { procurement-id: procurement-id }))

(define-read-only (get-assessment (procurement-id uint))
  (map-get? assessment-records { procurement-id: procurement-id }))

(define-read-only (get-procurement-count)
  (var-get procurement-counter))

