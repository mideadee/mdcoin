;; title: mdcoin
;; version: 1.0.0
;; summary: A fungible token representing MD Coin (MD) on the Stacks blockchain.
;; description: |
;;   mdcoin is a basic fungible token contract implementing SIP-010-style
;;   interfaces for a simple, fixed-supply token. The contract owner mints
;;   the initial supply on deployment and can distribute tokens to users.

(define-fungible-token mdcoin)

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INSUFFICIENT-BALANCE (err u101))
(define-constant ERR-INSUFFICIENT-ALLOWANCE (err u102))

(define-constant TOKEN-NAME (some "MD Coin"))
(define-constant TOKEN-SYMBOL (some "MD"))
(define-constant TOKEN-DECIMALS u6)

(define-data-var total-supply uint u0)
(define-constant CONTRACT-OWNER tx-sender)

(define-map allowances
  { owner: principal, spender: principal }
  { amount: uint })

(define-private (only-owner)
  (begin
    (if (is-eq tx-sender CONTRACT-OWNER)
        (ok true)
        ERR-NOT-AUTHORIZED)))

(define-private (get-allowance-internal (owner principal) (spender principal))
  (default-to u0
    (get amount (map-get? allowances { owner: owner, spender: spender }))))

(define-read-only (get-name)
  (ok TOKEN-NAME))

(define-read-only (get-symbol)
  (ok TOKEN-SYMBOL))

(define-read-only (get-decimals)
  (ok TOKEN-DECIMALS))

(define-read-only (get-balance (who principal))
  (ok (ft-get-balance mdcoin who)))

(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

(define-read-only (get-allowance (owner principal) (spender principal))
  (ok (get-allowance-internal owner spender)))

(define-public (mint-initial (amount uint))
  (begin
    (try! (only-owner))
    (if (> amount u0)
        (let ((current-supply (var-get total-supply)))
          (if (is-eq current-supply u0)
              (begin
                (var-set total-supply amount)
                (try! (ft-mint? mdcoin amount CONTRACT-OWNER))
                (ok amount))
              (err u200)))
        (err u201))))

(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (let ((sender-balance (ft-get-balance mdcoin sender)))
    (if (< sender-balance amount)
        ERR-INSUFFICIENT-BALANCE
        (match (ft-transfer? mdcoin amount sender recipient)
          result (ok { amount: amount, sender: sender, recipient: recipient, memo: memo })
          err-code (err err-code)))))

(define-public (approve (spender principal) (amount uint))
  (begin
    (map-set allowances { owner: tx-sender, spender: spender } { amount: amount })
    (ok amount)))

(define-public (transfer-from (amount uint) (owner principal) (recipient principal) (memo (optional (buff 34))))
  (let ((current-allowance (get-allowance-internal owner tx-sender)))
    (if (< current-allowance amount)
        ERR-INSUFFICIENT-ALLOWANCE
        (begin
          (map-set allowances { owner: owner, spender: tx-sender } { amount: (- current-allowance amount) })
          (match (ft-transfer? mdcoin amount owner recipient)
            result (ok { amount: amount, sender: owner, recipient: recipient, memo: memo })
            err-code (err err-code))))))
