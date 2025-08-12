;; Basic Staking Platform
;; Reference: Simple Token Transfer Contract Structure

;; -------------------------
;; Constants
;; -------------------------
(define-constant err-invalid-amount (err u100))
(define-constant err-insufficient-stake (err u101))

;; -------------------------
;; Data Storage
;; -------------------------
(define-map stakes principal uint) ;; User address -> Staked amount
(define-data-var total-staked uint u0)

;; -------------------------
;; Stake Function
;; -------------------------
(define-public (stake (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    ;; Transfer STX from user to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    ;; Update user's stake
    (map-set stakes tx-sender (+ (default-to u0 (map-get? stakes tx-sender)) amount))
    ;; Update total staked
    (var-set total-staked (+ (var-get total-staked) amount))
    (ok true)
  )
)

;; -------------------------
;; Withdraw Function
;; -------------------------
(define-public (withdraw (amount uint))
  (let ((current-stake (default-to u0 (map-get? stakes tx-sender))))
    (begin
      (asserts! (> amount u0) err-invalid-amount)
      (asserts! (>= current-stake amount) err-insufficient-stake)
      ;; Send STX back to user
      (try! (stx-transfer? amount (as-contract tx-sender) tx-sender))
      ;; Update user's stake
      (map-set stakes tx-sender (- current-stake amount))
      ;; Update total staked
      (var-set total-staked (- (var-get total-staked) amount))
      (ok true)
    )
  )
)
