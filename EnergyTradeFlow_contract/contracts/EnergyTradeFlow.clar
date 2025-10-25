;; title: EnergyTradeFlow
;; version: 1.0.0
;; summary: Tokenization platform for renewable energy power purchase agreement invoices
;; description: This contract enables renewable energy producers to tokenize PPA invoices,
;;              allowing them to be traded and settled on the Stacks blockchain.

;; traits
;;

;; token definitions
;; Semi-fungible token representing tokenized invoices
(define-non-fungible-token invoice-nft uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-invoice-settled (err u105))
(define-constant err-invoice-not-settled (err u106))
(define-constant err-transfer-failed (err u107))

;; data vars
(define-data-var next-invoice-id uint u1)

;; data maps
;; Invoice details
(define-map invoices
    uint
    {
        producer: principal,
        buyer: principal,
        energy-amount: uint, ;; in kWh
        invoice-amount: uint, ;; in micro-STX
        issue-date: uint,
        due-date: uint,
        settled: bool,
        settlement-date: (optional uint)
    }
)

;; Producer registry
(define-map registered-producers
    principal
    {
        name: (string-ascii 50),
        registered-date: uint,
        total-invoices: uint,
        active: bool
    }
)

;; Buyer registry
(define-map registered-buyers
    principal
    {
        name: (string-ascii 50),
        registered-date: uint,
        active: bool
    }
)

;; Invoice metadata
(define-map invoice-metadata
    uint
    {
        ppa-reference: (string-ascii 100),
        facility-location: (string-ascii 100),
        energy-type: (string-ascii 20) ;; solar, wind, hydro, etc.
    }
)

;; public functions

;; Register as a renewable energy producer
(define-public (register-producer (name (string-ascii 50)))
    (let ((producer tx-sender))
        (asserts! (is-none (map-get? registered-producers producer)) err-already-exists)
        (ok (map-set registered-producers
            producer
            {
                name: name,
                registered-date: stacks-block-height,
                total-invoices: u0,
                active: true
            }
        ))
    )
)

;; Register as an energy buyer
(define-public (register-buyer (name (string-ascii 50)))
    (let ((buyer tx-sender))
        (asserts! (is-none (map-get? registered-buyers buyer)) err-already-exists)
        (ok (map-set registered-buyers
            buyer
            {
                name: name,
                registered-date: stacks-block-height,
                active: true
            }
        ))
    )
)

;; Create and tokenize a new invoice
(define-public (create-invoice
    (buyer principal)
    (energy-amount uint)
    (invoice-amount uint)
    (due-date uint)
    (ppa-reference (string-ascii 100))
    (facility-location (string-ascii 100))
    (energy-type (string-ascii 20)))
    (let
        (
            (invoice-id (var-get next-invoice-id))
            (producer tx-sender)
            (producer-data (unwrap! (map-get? registered-producers producer) err-unauthorized))
        )
        ;; Verify producer is registered and active
        (asserts! (get active producer-data) err-unauthorized)

        ;; Verify valid amounts
        (asserts! (> energy-amount u0) err-invalid-amount)
        (asserts! (> invoice-amount u0) err-invalid-amount)

        ;; Create invoice record
        (map-set invoices
            invoice-id
            {
                producer: producer,
                buyer: buyer,
                energy-amount: energy-amount,
                invoice-amount: invoice-amount,
                issue-date: stacks-block-height,
                due-date: due-date,
                settled: false,
                settlement-date: none
            }
        )

        ;; Set invoice metadata
        (map-set invoice-metadata
            invoice-id
            {
                ppa-reference: ppa-reference,
                facility-location: facility-location,
                energy-type: energy-type
            }
        )

        ;; Mint NFT representing the invoice
        (try! (nft-mint? invoice-nft invoice-id producer))

        ;; Update producer statistics
        (map-set registered-producers
            producer
            (merge producer-data { total-invoices: (+ (get total-invoices producer-data) u1) })
        )

        ;; Increment invoice ID
        (var-set next-invoice-id (+ invoice-id u1))

        (ok invoice-id)
    )
)

;; Transfer invoice ownership
(define-public (transfer-invoice (invoice-id uint) (recipient principal))
    (let
        (
            (invoice (unwrap! (map-get? invoices invoice-id) err-not-found))
        )
        ;; Ensure invoice is not settled
        (asserts! (not (get settled invoice)) err-invoice-settled)

        ;; Transfer the NFT
        (try! (nft-transfer? invoice-nft invoice-id tx-sender recipient))

        (ok true)
    )
)

;; Settle an invoice (buyer pays the invoice amount)
(define-public (settle-invoice (invoice-id uint))
    (let
        (
            (invoice (unwrap! (map-get? invoices invoice-id) err-not-found))
            (buyer tx-sender)
            (current-owner (unwrap! (nft-get-owner? invoice-nft invoice-id) err-not-found))
        )
        ;; Verify caller is the buyer
        (asserts! (is-eq buyer (get buyer invoice)) err-unauthorized)

        ;; Verify invoice is not already settled
        (asserts! (not (get settled invoice)) err-invoice-settled)

        ;; Transfer payment from buyer to current invoice owner
        (try! (stx-transfer? (get invoice-amount invoice) buyer current-owner))

        ;; Mark invoice as settled
        (map-set invoices
            invoice-id
            (merge invoice {
                settled: true,
                settlement-date: (some stacks-block-height)
            })
        )

        (ok true)
    )
)

;; Deactivate a producer (admin only)
(define-public (deactivate-producer (producer principal))
    (let ((producer-data (unwrap! (map-get? registered-producers producer) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set registered-producers
            producer
            (merge producer-data { active: false })
        ))
    )
)

;; Reactivate a producer (admin only)
(define-public (reactivate-producer (producer principal))
    (let ((producer-data (unwrap! (map-get? registered-producers producer) err-not-found)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set registered-producers
            producer
            (merge producer-data { active: true })
        ))
    )
)

;; read only functions

;; Get invoice details
(define-read-only (get-invoice (invoice-id uint))
    (ok (map-get? invoices invoice-id))
)

;; Get invoice metadata
(define-read-only (get-invoice-metadata (invoice-id uint))
    (ok (map-get? invoice-metadata invoice-id))
)

;; Get producer information
(define-read-only (get-producer-info (producer principal))
    (ok (map-get? registered-producers producer))
)

;; Get buyer information
(define-read-only (get-buyer-info (buyer principal))
    (ok (map-get? registered-buyers buyer))
)

;; Get current invoice owner
(define-read-only (get-invoice-owner (invoice-id uint))
    (ok (nft-get-owner? invoice-nft invoice-id))
)

;; Check if invoice is settled
(define-read-only (is-invoice-settled (invoice-id uint))
    (match (map-get? invoices invoice-id)
        invoice (ok (get settled invoice))
        err-not-found
    )
)

;; Get next invoice ID
(define-read-only (get-next-invoice-id)
    (ok (var-get next-invoice-id))
)

;; Get contract owner
(define-read-only (get-contract-owner)
    (ok contract-owner)
)

;; private functions
;;
