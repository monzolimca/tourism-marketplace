;; Tourism Marketplace Smart Contract
;; A decentralized platform for tour guides to tokenize packages and tourists to leave verified ratings

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-price (err u104))
(define-constant err-invalid-rating (err u105))
(define-constant err-package-inactive (err u106))
(define-constant err-insufficient-payment (err u107))
(define-constant err-booking-not-found (err u108))
(define-constant err-already-completed (err u109))
(define-constant err-not-completed (err u110))
(define-constant err-already-rated (err u111))
(define-constant err-invalid-title (err u112))
(define-constant err-invalid-description (err u113))

;; Data Variables
(define-data-var package-id-nonce uint u0)
(define-data-var booking-id-nonce uint u0)

;; Data Maps

;; Tour package storage
(define-map packages
  { package-id: uint }
  {
    guide: principal,
    title: (string-ascii 100),
    description: (string-utf8 500),
    price: uint,
    is-active: bool,
    total-ratings: uint,
    rating-sum: uint,
    rating-count: uint,
    created-at: uint
  }
)

;; Booking records
(define-map bookings
  { booking-id: uint }
  {
    package-id: uint,
    tourist: principal,
    guide: principal,
    price-paid: uint,
    is-completed: bool,
    is-rated: bool,
    booked-at: uint,
    completed-at: (optional uint)
  }
)

;; Rating records
(define-map ratings
  { booking-id: uint }
  {
    package-id: uint,
    tourist: principal,
    guide: principal,
    rating: uint,
    comment: (string-utf8 300),
    rated-at: uint
  }
)

;; Guide package tracking
(define-map guide-packages
  { guide: principal, package-id: uint }
  { exists: bool }
)

;; Tourist booking tracking
(define-map tourist-bookings
  { tourist: principal, booking-id: uint }
  { exists: bool }
)

;; Package booking tracking
(define-map package-bookings
  { package-id: uint, booking-id: uint }
  { exists: bool }
)

;; Private Functions

;; Validate rating value (1-5)
(define-private (is-valid-rating (rating uint))
  (and (>= rating u1) (<= rating u5))
)

;; Validate price
(define-private (is-valid-price (price uint))
  (> price u0)
)

;; Validate title length
(define-private (is-valid-title (title (string-ascii 100)))
  (> (len title) u0)
)

;; Validate description length
(define-private (is-valid-description (description (string-utf8 500)))
  (> (len description) u0)
)

;; Calculate average rating
(define-private (calculate-average-rating (rating-sum uint) (rating-count uint))
  (if (is-eq rating-count u0)
    u0
    (/ rating-sum rating-count)
  )
)

;; Public Functions

;; Create a new tour package
(define-public (create-package (title (string-ascii 100)) (description (string-utf8 500)) (price uint))
  (let
    (
      (package-id (var-get package-id-nonce))
      (guide tx-sender)
    )
    (asserts! (is-valid-title title) err-invalid-title)
    (asserts! (is-valid-description description) err-invalid-description)
    (asserts! (is-valid-price price) err-invalid-price)
    
    (map-set packages
      { package-id: package-id }
      {
        guide: guide,
        title: title,
        description: description,
        price: price,
        is-active: true,
        total-ratings: u0,
        rating-sum: u0,
        rating-count: u0,
        created-at: stacks-block-height
      }
    )
    
    (map-set guide-packages
      { guide: guide, package-id: package-id }
      { exists: true }
    )
    
    (var-set package-id-nonce (+ package-id u1))
    (ok package-id)
  )
)

;; Update package price
(define-public (update-package-price (package-id uint) (new-price uint))
  (let
    (
      (package (unwrap! (map-get? packages { package-id: package-id }) err-not-found))
    )
    (asserts! (is-eq (get guide package) tx-sender) err-unauthorized)
    (asserts! (is-valid-price new-price) err-invalid-price)
    
    (map-set packages
      { package-id: package-id }
      (merge package { price: new-price })
    )
    (ok true)
  )
)

;; Toggle package availability
(define-public (toggle-package-status (package-id uint))
  (let
    (
      (package (unwrap! (map-get? packages { package-id: package-id }) err-not-found))
    )
    (asserts! (is-eq (get guide package) tx-sender) err-unauthorized)
    
    (map-set packages
      { package-id: package-id }
      (merge package { is-active: (not (get is-active package)) })
    )
    (ok true)
  )
)

;; Book a tour package
(define-public (book-package (package-id uint))
  (let
    (
      (package (unwrap! (map-get? packages { package-id: package-id }) err-not-found))
      (booking-id (var-get booking-id-nonce))
      (tourist tx-sender)
      (guide (get guide package))
      (price (get price package))
    )
    (asserts! (get is-active package) err-package-inactive)
    
    ;; Transfer payment from tourist to guide
    (try! (stx-transfer? price tourist guide))
    
    ;; Create booking record
    (map-set bookings
      { booking-id: booking-id }
      {
        package-id: package-id,
        tourist: tourist,
        guide: guide,
        price-paid: price,
        is-completed: false,
        is-rated: false,
        booked-at: stacks-block-height,
        completed-at: none
      }
    )
    
    ;; Track booking for tourist
    (map-set tourist-bookings
      { tourist: tourist, booking-id: booking-id }
      { exists: true }
    )
    
    ;; Track booking for package
    (map-set package-bookings
      { package-id: package-id, booking-id: booking-id }
      { exists: true }
    )
    
    (var-set booking-id-nonce (+ booking-id u1))
    (ok booking-id)
  )
)

;; Mark booking as completed
(define-public (complete-booking (booking-id uint))
  (let
    (
      (booking (unwrap! (map-get? bookings { booking-id: booking-id }) err-booking-not-found))
    )
    (asserts! (is-eq (get tourist booking) tx-sender) err-unauthorized)
    (asserts! (not (get is-completed booking)) err-already-completed)
    
    (map-set bookings
      { booking-id: booking-id }
      (merge booking { is-completed: true, completed-at: (some stacks-block-height) })
    )
    (ok true)
  )
)

;; Submit rating for completed booking
(define-public (submit-rating (booking-id uint) (rating uint) (comment (string-utf8 300)))
  (let
    (
      (booking (unwrap! (map-get? bookings { booking-id: booking-id }) err-booking-not-found))
      (package-id (get package-id booking))
      (package (unwrap! (map-get? packages { package-id: package-id }) err-not-found))
    )
    (asserts! (is-eq (get tourist booking) tx-sender) err-unauthorized)
    (asserts! (get is-completed booking) err-not-completed)
    (asserts! (not (get is-rated booking)) err-already-rated)
    (asserts! (is-valid-rating rating) err-invalid-rating)
    
    ;; Create rating record
    (map-set ratings
      { booking-id: booking-id }
      {
        package-id: package-id,
        tourist: tx-sender,
        guide: (get guide booking),
        rating: rating,
        comment: comment,
        rated-at: stacks-block-height
      }
    )
    
    ;; Update booking as rated
    (map-set bookings
      { booking-id: booking-id }
      (merge booking { is-rated: true })
    )
    
    ;; Update package ratings
    (let
      (
        (new-rating-sum (+ (get rating-sum package) rating))
        (new-rating-count (+ (get rating-count package) u1))
        (new-average (calculate-average-rating new-rating-sum new-rating-count))
      )
      (map-set packages
        { package-id: package-id }
        (merge package {
          rating-sum: new-rating-sum,
          rating-count: new-rating-count,
          total-ratings: new-average
        })
      )
    )
    
    (ok true)
  )
)

;; Read-only Functions

;; Get package details
(define-read-only (get-package (package-id uint))
  (map-get? packages { package-id: package-id })
)

;; Get booking details
(define-read-only (get-booking (booking-id uint))
  (map-get? bookings { booking-id: booking-id })
)

;; Get rating details
(define-read-only (get-rating (booking-id uint))
  (map-get? ratings { booking-id: booking-id })
)

;; Check if guide owns package
(define-read-only (is-guide-package (guide principal) (package-id uint))
  (default-to false (get exists (map-get? guide-packages { guide: guide, package-id: package-id })))
)

;; Check if tourist has booking
(define-read-only (is-tourist-booking (tourist principal) (booking-id uint))
  (default-to false (get exists (map-get? tourist-bookings { tourist: tourist, booking-id: booking-id })))
)

;; Get package average rating
(define-read-only (get-package-rating (package-id uint))
  (match (map-get? packages { package-id: package-id })
    package (ok (get total-ratings package))
    err-not-found
  )
)

;; Get total packages created
(define-read-only (get-total-packages)
  (ok (var-get package-id-nonce))
)

;; Get total bookings made
(define-read-only (get-total-bookings)
  (ok (var-get booking-id-nonce))
)

;; Get package guide
(define-read-only (get-package-guide (package-id uint))
  (match (map-get? packages { package-id: package-id })
    package (ok (get guide package))
    err-not-found
  )
)

;; Get package price
(define-read-only (get-package-price (package-id uint))
  (match (map-get? packages { package-id: package-id })
    package (ok (get price package))
    err-not-found
  )
)

;; Get package status
(define-read-only (get-package-status (package-id uint))
  (match (map-get? packages { package-id: package-id })
    package (ok (get is-active package))
    err-not-found
  )
)

;; Get booking completion status
(define-read-only (is-booking-completed (booking-id uint))
  (match (map-get? bookings { booking-id: booking-id })
    booking (ok (get is-completed booking))
    err-booking-not-found
  )
)

;; Get booking rating status
(define-read-only (is-booking-rated (booking-id uint))
  (match (map-get? bookings { booking-id: booking-id })
    booking (ok (get is-rated booking))
    err-booking-not-found
  )
)

;; Check if package belongs to booking
(define-read-only (is-package-booking (package-id uint) (booking-id uint))
  (default-to false (get exists (map-get? package-bookings { package-id: package-id, booking-id: booking-id })))
)

;; title: tourism-marketplace
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

