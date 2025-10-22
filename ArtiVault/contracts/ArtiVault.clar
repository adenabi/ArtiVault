;; ArtiVault - Digital Art Provenance & Authentication Platform
;; A decentralized platform for managing and verifying digital artwork authenticity

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-gallery-exists (err u102))
(define-constant err-gallery-not-found (err u103))
(define-constant err-artist-not-found (err u104))
(define-constant err-artwork-exists (err u105))
(define-constant err-artwork-not-found (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-already-validated (err u108))
(define-constant err-not-gallery (err u109))

;; Data Variables
(define-data-var gallery-count uint u0)
(define-data-var artwork-count uint u0)
(define-data-var artist-count uint u0)

;; Data Maps
(define-map galleries
  principal
  {
    gallery-name: (string-ascii 100),
    accreditation-id: (string-ascii 50),
    validated: bool,
    established-at: uint
  }
)

(define-map artists
  principal
  {
    full-name: (string-ascii 100),
    artist-id: (string-ascii 50),
    represented-by: principal,
    debuted-at: uint
  }
)

(define-map artworks
  uint
  {
    artist: principal,
    gallery: principal,
    artwork-type: (string-ascii 50),
    title: (string-ascii 100),
    medium: (string-ascii 100),
    creation-date: uint,
    authentication-date: uint,
    condition: (string-ascii 10),
    validated: bool,
    ipfs-hash: (string-ascii 100)
  }
)

(define-map artist-artworks
  principal
  (list 100 uint)
)

(define-map gallery-artworks
  principal
  (list 1000 uint)
)

;; Private Functions
(define-private (is-gallery (address principal))
  (is-some (map-get? galleries address))
)

(define-private (is-validated-gallery (address principal))
  (match (map-get? galleries address)
    gallery (get validated gallery)
    false
  )
)

;; Public Functions

;; Register a gallery
(define-public (register-gallery (gallery-name (string-ascii 100)) (accreditation-id (string-ascii 50)))
  (let
    (
      (gallery-exists (is-some (map-get? galleries tx-sender)))
    )
    (asserts! (not gallery-exists) err-gallery-exists)
    (map-set galleries tx-sender
      {
        gallery-name: gallery-name,
        accreditation-id: accreditation-id,
        validated: false,
        established-at: stacks-block-height
      }
    )
    (var-set gallery-count (+ (var-get gallery-count) u1))
    (ok true)
  )
)

;; Validate a gallery (only contract owner)
(define-public (validate-gallery (gallery principal))
  (let
    (
      (gallery-data (map-get? galleries gallery))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some gallery-data) err-gallery-not-found)
    (map-set galleries gallery
      (merge (unwrap-panic gallery-data) {validated: true})
    )
    (ok true)
  )
)

;; Register an artist
(define-public (register-artist 
  (artist principal)
  (full-name (string-ascii 100))
  (artist-id (string-ascii 50))
)
  (let
    (
      (is-validated (is-validated-gallery tx-sender))
    )
    (asserts! is-validated err-not-gallery)
    (map-set artists artist
      {
        full-name: full-name,
        artist-id: artist-id,
        represented-by: tx-sender,
        debuted-at: stacks-block-height
      }
    )
    (var-set artist-count (+ (var-get artist-count) u1))
    (ok true)
  )
)

;; Authenticate an artwork
(define-public (authenticate-artwork
  (artist principal)
  (artwork-type (string-ascii 50))
  (title (string-ascii 100))
  (medium (string-ascii 100))
  (authentication-date uint)
  (condition (string-ascii 10))
  (ipfs-hash (string-ascii 100))
)
  (let
    (
      (is-validated (is-validated-gallery tx-sender))
      (artist-data (map-get? artists artist))
      (new-artwork-id (+ (var-get artwork-count) u1))
      (current-artist-artworks (default-to (list) (map-get? artist-artworks artist)))
      (current-gallery-artworks (default-to (list) (map-get? gallery-artworks tx-sender)))
    )
    (asserts! is-validated err-not-gallery)
    (asserts! (is-some artist-data) err-artist-not-found)
    (map-set artworks new-artwork-id
      {
        artist: artist,
        gallery: tx-sender,
        artwork-type: artwork-type,
        title: title,
        medium: medium,
        creation-date: stacks-block-height,
        authentication-date: authentication-date,
        condition: condition,
        validated: true,
        ipfs-hash: ipfs-hash
      }
    )
    (map-set artist-artworks artist
      (unwrap-panic (as-max-len? (append current-artist-artworks new-artwork-id) u100))
    )
    (map-set gallery-artworks tx-sender
      (unwrap-panic (as-max-len? (append current-gallery-artworks new-artwork-id) u1000))
    )
    (var-set artwork-count new-artwork-id)
    (ok new-artwork-id)
  )
)

;; Read-only Functions

;; Get gallery details
(define-read-only (get-gallery (gallery principal))
  (ok (map-get? galleries gallery))
)

;; Get artist details
(define-read-only (get-artist (artist principal))
  (ok (map-get? artists artist))
)

;; Get artwork details
(define-read-only (get-artwork (artwork-id uint))
  (ok (map-get? artworks artwork-id))
)

;; Get all artworks for an artist
(define-read-only (get-artist-artworks (artist principal))
  (ok (map-get? artist-artworks artist))
)

;; Get all artworks authenticated by a gallery
(define-read-only (get-gallery-artworks (gallery principal))
  (ok (map-get? gallery-artworks gallery))
)

;; Get total counts
(define-read-only (get-gallery-count)
  (ok (var-get gallery-count))
)

(define-read-only (get-artwork-count)
  (ok (var-get artwork-count))
)

(define-read-only (get-artist-count)
  (ok (var-get artist-count))
)

;; Verify if an address is a validated gallery
(define-read-only (check-gallery-validated (gallery principal))
  (ok (is-validated-gallery gallery))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok contract-owner)
)