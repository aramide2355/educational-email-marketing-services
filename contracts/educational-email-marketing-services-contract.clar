(define-constant PLATFORM_OWNER tx-sender)
(define-constant MAX_CAMPAIGNS u1000)

(define-data-var campaign-count uint u0)
(define-data-var total-conversions uint u0)

(define-map campaigns
    { campaign-id: uint }
    { creator: principal, name: (string-ascii 100), status: (string-ascii 20), created-at: uint }
)

(define-map campaign-metrics
    { campaign-id: uint }
    { sent: uint, opened: uint, converted: uint }
)

(define-map email-segments
    { segment-id: uint, user: principal }
    { email: (string-ascii 100), status: (string-ascii 20) }
)

(define-public (create-campaign (name (string-ascii 100)))
    (let ((new-id (var-get campaign-count)))
        (asserts! (< new-id MAX_CAMPAIGNS) (err u1))
        (map-set campaigns
            { campaign-id: new-id }
            { creator: tx-sender, name: name, status: "active", created-at: u1 }
        )
        (map-set campaign-metrics { campaign-id: new-id } { sent: u0, opened: u0, converted: u0 })
        (var-set campaign-count (+ new-id u1))
        (ok new-id)
    )
)

(define-public (record-conversion (campaign-id uint))
    (let ((metrics (map-get? campaign-metrics { campaign-id: campaign-id })))
        (match metrics
            entry (begin
                (map-set campaign-metrics
                    { campaign-id: campaign-id }
                    { sent: (get sent entry), opened: (get opened entry), converted: (+ (get converted entry) u1) }
                )
                (var-set total-conversions (+ (var-get total-conversions) u1))
                (ok true)
            )
            (err u2)
        )
    )
)

(define-read-only (get-campaign (id uint))
    (map-get? campaigns { campaign-id: id })
)

(define-read-only (get-campaign-metrics (id uint))
    (map-get? campaign-metrics { campaign-id: id })
)

(define-read-only (get-total-conversions)
    (var-get total-conversions)
)

