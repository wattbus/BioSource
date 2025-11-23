;; title: BioSource
;; version: 1.0.0
;; summary: Mints tokens representing biomaterial sourcing data with on-chain verification
;; description: This contract enables minting of NFTs that represent biomaterial sourcing data,
;;              ensuring transparency and verification of sustainability and ethical practices.

;; traits
;;

;; token definitions
;; Define the NFT for biomaterial sourcing tokens
(define-non-fungible-token biomaterial-token uint)

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-invalid-certification (err u104))
(define-constant err-not-authorized (err u105))

;; data vars
;;
(define-data-var last-token-id uint u0)
(define-data-var contract-paused bool false)

;; data maps
;;
;; Store biomaterial sourcing data for each token
(define-map biomaterial-data
  uint
  {
    material-type: (string-ascii 50),
    source-location: (string-ascii 100),
    harvest-date: uint,
    certifier: principal,
    sustainability-score: uint,
    ethical-verified: bool,
    carbon-footprint: uint,
    metadata-uri: (string-ascii 256)
  }
)

;; Track authorized certifiers
(define-map authorized-certifiers principal bool)

;; Track certification history for audit trail
(define-map certification-history
  {token-id: uint, certifier: principal}
  {
    certified-at: uint,
    notes: (string-ascii 256)
  }
)

;; public functions
;;

;; Add or remove authorized certifiers (owner only)
(define-public (set-certifier (certifier principal) (authorized bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-certifiers certifier authorized))
  )
)

;; Pause/unpause contract (owner only)
(define-public (set-contract-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set contract-paused paused))
  )
)

;; Mint a new biomaterial token
(define-public (mint-biomaterial
    (material-type (string-ascii 50))
    (source-location (string-ascii 100))
    (harvest-date uint)
    (sustainability-score uint)
    (ethical-verified bool)
    (carbon-footprint uint)
    (metadata-uri (string-ascii 256))
    (recipient principal)
  )
  (let
    (
      (token-id (+ (var-get last-token-id) u1))
    )
    (asserts! (not (var-get contract-paused)) (err u106))
    (asserts! (is-authorized-certifier tx-sender) err-not-authorized)

    ;; Mint the NFT
    (try! (nft-mint? biomaterial-token token-id recipient))

    ;; Store biomaterial data
    (map-set biomaterial-data token-id {
      material-type: material-type,
      source-location: source-location,
      harvest-date: harvest-date,
      certifier: tx-sender,
      sustainability-score: sustainability-score,
      ethical-verified: ethical-verified,
      carbon-footprint: carbon-footprint,
      metadata-uri: metadata-uri
    })

    ;; Record certification history
    (map-set certification-history
      {token-id: token-id, certifier: tx-sender}
      {
        certified-at: stacks-block-height,
        notes: "Initial certification"
      }
    )

    ;; Update last token ID
    (var-set last-token-id token-id)
    (ok token-id)
  )
)

;; Update biomaterial data (only by original certifier or contract owner)
(define-public (update-biomaterial-data
    (token-id uint)
    (sustainability-score uint)
    (ethical-verified bool)
    (carbon-footprint uint)
    (notes (string-ascii 256))
  )
  (let
    (
      (current-data (unwrap! (map-get? biomaterial-data token-id) err-token-not-found))
    )
    (asserts!
      (or
        (is-eq tx-sender contract-owner)
        (is-eq tx-sender (get certifier current-data))
      )
      err-not-authorized
    )

    ;; Update the data
    (map-set biomaterial-data token-id (merge current-data {
      sustainability-score: sustainability-score,
      ethical-verified: ethical-verified,
      carbon-footprint: carbon-footprint
    }))

    ;; Record the update in certification history
    (map-set certification-history
      {token-id: token-id, certifier: tx-sender}
      {
        certified-at: stacks-block-height,
        notes: notes
      }
    )

    (ok true)
  )
)

;; Transfer token
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
  (begin
    (asserts! (is-eq tx-sender sender) err-not-token-owner)
    (try! (nft-transfer? biomaterial-token token-id sender recipient))
    (ok true)
  )
)

;; Burn token (owner only)
(define-public (burn (token-id uint))
  (let
    (
      (token-owner (unwrap! (nft-get-owner? biomaterial-token token-id) err-token-not-found))
    )
    (asserts! (is-eq tx-sender token-owner) err-not-token-owner)
    (try! (nft-burn? biomaterial-token token-id token-owner))
    (ok true)
  )
)

;; read only functions
;;

;; Get biomaterial data for a token
(define-read-only (get-biomaterial-data (token-id uint))
  (map-get? biomaterial-data token-id)
)

;; Get token owner
(define-read-only (get-owner (token-id uint))
  (ok (nft-get-owner? biomaterial-token token-id))
)

;; Get last token ID
(define-read-only (get-last-token-id)
  (ok (var-get last-token-id))
)

;; Check if address is authorized certifier
(define-read-only (is-authorized-certifier (certifier principal))
  (default-to false (map-get? authorized-certifiers certifier))
)

;; Get certification history
(define-read-only (get-certification-history (token-id uint) (certifier principal))
  (map-get? certification-history {token-id: token-id, certifier: certifier})
)

;; Check if contract is paused
(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)

;; Check if material meets sustainability threshold
(define-read-only (is-sustainable (token-id uint) (threshold uint))
  (match (map-get? biomaterial-data token-id)
    data (ok (>= (get sustainability-score data) threshold))
    (err err-token-not-found)
  )
)

;; Check if material is ethically verified
(define-read-only (is-ethically-verified (token-id uint))
  (match (map-get? biomaterial-data token-id)
    data (ok (get ethical-verified data))
    (err err-token-not-found)
  )
)

;; private functions
;;

;; Initialize contract owner as first certifier
(map-set authorized-certifiers contract-owner true)
