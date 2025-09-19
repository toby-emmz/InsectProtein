
;; title: InsectProtein
;; version: 1.0.0
;; summary: Synthetic assets smart contract tracking alternative protein and insect farming industry growth
;; description: This contract allows users to create, trade, and track synthetic assets representing
;;              the growth and performance of the alternative protein and insect farming industry.

;; traits
;;

;; token definitions
(define-fungible-token insect-protein-token)

;; constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_AMOUNT (err u101))
(define-constant ERR_INSUFFICIENT_BALANCE (err u102))
(define-constant ERR_ASSET_NOT_FOUND (err u103))
(define-constant ERR_INVALID_MULTIPLIER (err u104))
(define-constant ERR_PRICE_TOO_OLD (err u105))

;; Price update frequency (blocks)
(define-constant PRICE_UPDATE_FREQUENCY u144) ;; ~24 hours at 10min/block

;; data vars
(define-data-var total-supply uint u0)
(define-data-var base-price uint u1000000) ;; Base price in microSTX (1 STX)
(define-data-var last-price-update uint u0)
(define-data-var growth-multiplier uint u1000000) ;; 1.0 in fixed point (6 decimals)

;; data maps
(define-map asset-holders principal uint)
(define-map industry-metrics
  uint
  {
    farming-capacity: uint,
    production-volume: uint,
    market-adoption: uint,
    sustainability-score: uint,
    timestamp: uint
  }
)

(define-map user-positions
  principal
  {
    tokens-held: uint,
    avg-purchase-price: uint,
    total-invested: uint,
    last-activity: uint
  }
)

;; public functions

;; Initialize contract with initial metrics
(define-public (initialize-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (map-set industry-metrics u0 {
      farming-capacity: u100,
      production-volume: u100,
      market-adoption: u100,
      sustainability-score: u100,
      timestamp: block-height
    })
    (var-set last-price-update block-height)
    (ok true)
  )
)

;; Update industry metrics (only contract owner)
(define-public (update-industry-metrics
  (farming-capacity uint)
  (production-volume uint)
  (market-adoption uint)
  (sustainability-score uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (let ((current-block block-height)
          (metric-id current-block))
      (map-set industry-metrics metric-id {
        farming-capacity: farming-capacity,
        production-volume: production-volume,
        market-adoption: market-adoption,
        sustainability-score: sustainability-score,
        timestamp: current-block
      })
      (update-growth-multiplier farming-capacity production-volume market-adoption sustainability-score)
      (var-set last-price-update current-block)
      (ok true)
    )
  )
)

;; Mint synthetic asset tokens based on STX deposit
(define-public (mint-tokens (stx-amount uint))
  (let ((current-price (get-current-token-price))
        (tokens-to-mint (/ (* stx-amount u1000000) current-price))
        (current-position (default-to
          {tokens-held: u0, avg-purchase-price: u0, total-invested: u0, last-activity: u0}
          (map-get? user-positions tx-sender))))
    (asserts! (> stx-amount u0) ERR_INVALID_AMOUNT)
    (try! (stx-transfer? stx-amount tx-sender (as-contract tx-sender)))
    (try! (ft-mint? insect-protein-token tokens-to-mint tx-sender))

    ;; Update user position
    (let ((new-total-tokens (+ (get tokens-held current-position) tokens-to-mint))
          (new-total-invested (+ (get total-invested current-position) stx-amount))
          (new-avg-price (/ new-total-invested new-total-tokens)))
      (map-set user-positions tx-sender {
        tokens-held: new-total-tokens,
        avg-purchase-price: new-avg-price,
        total-invested: new-total-invested,
        last-activity: block-height
      })
    )

    (var-set total-supply (+ (var-get total-supply) tokens-to-mint))
    (ok tokens-to-mint)
  )
)

;; Burn tokens and withdraw STX
(define-public (burn-tokens (token-amount uint))
  (let ((current-price (get-current-token-price))
        (stx-to-return (/ (* token-amount current-price) u1000000))
        (current-position (unwrap! (map-get? user-positions tx-sender) ERR_ASSET_NOT_FOUND)))
    (asserts! (> token-amount u0) ERR_INVALID_AMOUNT)
    (asserts! (>= (get tokens-held current-position) token-amount) ERR_INSUFFICIENT_BALANCE)

    (try! (ft-burn? insect-protein-token token-amount tx-sender))
    (try! (as-contract (stx-transfer? stx-to-return tx-sender tx-sender)))

    ;; Update user position
    (let ((new-total-tokens (- (get tokens-held current-position) token-amount))
          (new-total-invested (if (is-eq new-total-tokens u0)
                               u0
                               (- (get total-invested current-position)
                                  (/ (* (get total-invested current-position) token-amount)
                                     (get tokens-held current-position))))))
      (map-set user-positions tx-sender {
        tokens-held: new-total-tokens,
        avg-purchase-price: (if (> new-total-tokens u0)
                             (/ new-total-invested new-total-tokens)
                             u0),
        total-invested: new-total-invested,
        last-activity: block-height
      })
    )

    (var-set total-supply (- (var-get total-supply) token-amount))
    (ok stx-to-return)
  )
)

;; Transfer tokens between users
(define-public (transfer-tokens (amount uint) (recipient principal))
  (begin
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (try! (ft-transfer? insect-protein-token amount tx-sender recipient))
    (ok true)
  )
)

;; read only functions

;; Get current token price based on industry growth
(define-read-only (get-current-token-price)
  (/ (* (var-get base-price) (var-get growth-multiplier)) u1000000)
)

;; Get latest industry metrics
(define-read-only (get-latest-metrics)
  (map-get? industry-metrics (var-get last-price-update))
)

;; Get user position
(define-read-only (get-user-position (user principal))
  (map-get? user-positions user)
)

;; Get user token balance
(define-read-only (get-user-balance (user principal))
  (ft-get-balance insect-protein-token user)
)

;; Get total token supply
(define-read-only (get-total-supply)
  (var-get total-supply)
)

;; Get contract STX balance
(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

;; Calculate user profit/loss
(define-read-only (calculate-user-pnl (user principal))
  (match (map-get? user-positions user)
    user-pos
    (let ((current-price (get-current-token-price))
          (current-value (/ (* (get tokens-held user-pos) current-price) u1000000))
          (invested (get total-invested user-pos)))
      (if (>= current-value invested)
        (some {profit: (- current-value invested), loss: u0})
        (some {profit: u0, loss: (- invested current-value)})))
    none
  )
)

;; Get industry growth score (0-400 scale)
(define-read-only (get-industry-growth-score)
  (match (get-latest-metrics)
    metrics
    (+ (+ (get farming-capacity metrics) (get production-volume metrics))
       (+ (get market-adoption metrics) (get sustainability-score metrics)))
    u0
  )
)

;; private functions

;; Update growth multiplier based on industry metrics
(define-private (update-growth-multiplier
  (farming-capacity uint)
  (production-volume uint)
  (market-adoption uint)
  (sustainability-score uint))
  (let ((total-score (+ (+ farming-capacity production-volume)
                       (+ market-adoption sustainability-score)))
        ;; Scale: 400 = baseline (1.0x), 800 = 2.0x multiplier
        (new-multiplier (/ (* total-score u1000000) u400)))
    (var-set growth-multiplier new-multiplier)
    new-multiplier
  )
)
