;; token-system.clar
;; 
;; This contract implements the StudyToken, a SIP-010 compliant fungible token used for incentives
;; in the Decentralized Study Group Platform. It supports minting with metadata (e.g., for contribution types),
;; multiple minters managed by the admin, pausing, burning, and transfer with memos.
;; Additional features include a max supply cap, mint records for transparency, and ownership transfer.
;; Designed to be robust, secure, and extensible for educational incentives.

;; Constants
(define-constant ERR-UNAUTHORIZED u100) ;; Unauthorized caller
(define-constant ERR-PAUSED u101) ;; Contract is paused
(define-constant ERR-INVALID-AMOUNT u102) ;; Invalid amount (zero or negative)
(define-constant ERR-INVALID-RECIPIENT u103) ;; Invalid recipient address
(define-constant ERR-INVALID-MINTER u104) ;; Caller is not a minter
(define-constant ERR-ALREADY-REGISTERED u105) ;; Minter already registered
(define-constant ERR-METADATA-TOO-LONG u106) ;; Metadata exceeds maximum length
(define-constant ERR-INSUFFICIENT-BALANCE u107) ;; Insufficient balance for operation
(define-constant ERR-MAX-SUPPLY-REACHED u109) ;; Total supply would exceed max supply

(define-constant MAX-METADATA-LEN u500) ;; Maximum length for mint metadata
(define-constant MAX-SUPPLY u1000000000000000) ;; 1,000,000 tokens with 6 decimals (1e12 micro-units)

;; Data Variables
(define-data-var contract-owner principal tx-sender) ;; Contract admin/owner
(define-data-var paused bool false) ;; Pause state for emergency stops
(define-data-var total-supply uint u0) ;; Total token supply
(define-data-var token-name (string-ascii 32) "StudyToken") ;; Token name (SIP-010)
(define-data-var token-symbol (string-ascii 32) "STUDY") ;; Token symbol (SIP-010)
(define-data-var token-decimals uint u6) ;; Token decimals (SIP-010)
(define-data-var token-uri (optional (string-utf8 256)) none) ;; Token URI (SIP-010)
(define-data-var mint-counter uint u0) ;; Counter for mint record IDs

;; Data Maps
(define-map balances principal uint) ;; User balances
(define-map minters principal bool) ;; Authorized minters
(define-map mint-records
  uint ;; Mint ID
  {
    minter: principal, ;; Who minted
    recipient: principal, ;; Who received
    amount: uint, ;; Amount minted
    metadata: (string-utf8 500), ;; Contribution metadata (e.g., "Resource submission: hash123")
    timestamp: uint ;; Block height of mint
  }
)

;; Read-Only Functions (SIP-010 compliant)
(define-read-only (get-name)
  (ok (var-get token-name))
)

(define-read-only (get-symbol)
  (ok (var-get token-symbol))
)

(define-read-only (get-decimals)
  (ok (var-get token-decimals))
)

(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? balances account)))
)

(define-read-only (get-total-supply)
  (ok (var-get total-supply))
)

(define-read-only (get-token-uri)
  (ok (var-get token-uri))
)

;; Additional Read-Only Functions
(define-read-only (is-paused)
  (var-get paused)
)

(define-read-only (is-minter (account principal))
  (default-to false (map-get? minters account))
)

(define-read-only (get-mint-record (id uint))
  (map-get? mint-records id)
)

(define-read-only (get-max-supply)
  (ok MAX-SUPPLY)
)

(define-read-only (get-contract-owner)
  (ok (var-get contract-owner))
)

;; Public Functions
(define-public (transfer (recipient principal) (amount uint) (memo (optional (buff 34))))
  (let
    (
      (sender tx-sender)
      (sender-balance (default-to u0 (map-get? balances sender)))
    )
    (if (var-get paused)
      (err ERR-PAUSED)
      (if (or (<= amount u0) (is-eq recipient sender))
        (err ERR-INVALID-AMOUNT)
        (if (< sender-balance amount)
          (err ERR-INSUFFICIENT-BALANCE)
          (begin
            (map-set balances sender (- sender-balance amount))
            (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))
            (match memo value (print value) true)
            (ok true)
          )
        )
      )
    )
  )
)

(define-public (mint (amount uint) (recipient principal) (metadata (string-utf8 500)))
  (let
    (
      (current-supply (var-get total-supply))
      (new-supply (+ current-supply amount))
    )
    (if (var-get paused)
      (err ERR-PAUSED)
      (if (not (is-minter tx-sender))
        (err ERR-INVALID-MINTER)
        (if (<= amount u0)
          (err ERR-INVALID-AMOUNT)
          (if (> (len metadata) MAX-METADATA-LEN)
            (err ERR-METADATA-TOO-LONG)
            (if (> new-supply MAX-SUPPLY)
              (err ERR-MAX-SUPPLY-REACHED)
              (begin
                (map-set balances recipient (+ (default-to u0 (map-get? balances recipient)) amount))
                (var-set total-supply new-supply)
                (let
                  (
                    (id (+ (var-get mint-counter) u1))
                  )
                  (map-set mint-records id
                    {
                      minter: tx-sender,
                      recipient: recipient,
                      amount: amount,
                      metadata: metadata,
                      timestamp: block-height
                    }
                  )
                  (var-set mint-counter id)
                )
                (ok true)
              )
            )
          )
        )
      )
    )
  )
)

(define-public (burn (amount uint))
  (let
    (
      (sender tx-sender)
      (sender-balance (default-to u0 (map-get? balances sender)))
    )
    (if (var-get paused)
      (err ERR-PAUSED)
      (if (<= amount u0)
        (err ERR-INVALID-AMOUNT)
        (if (< sender-balance amount)
          (err ERR-INSUFFICIENT-BALANCE)
          (begin
            (map-set balances sender (- sender-balance amount))
            (var-set total-supply (- (var-get total-supply) amount))
            (ok true)
          )
        )
      )
    )
  )
)

;; Admin Functions
(define-public (add-minter (new-minter principal))
  (if (is-eq tx-sender (var-get contract-owner))
    (if (map-get? minters new-minter)
      (err ERR-ALREADY-REGISTERED)
      (begin
        (map-set minters new-minter true)
        (ok true)
      )
    )
    (err ERR-UNAUTHORIZED)
  )
)

(define-public (remove-minter (minter principal))
  (if (is-eq tx-sender (var-get contract-owner))
    (begin
      (map-set minters minter false)
      (ok true)
    )
    (err ERR-UNAUTHORIZED)
  )
)

(define-public (pause)
  (if (is-eq tx-sender (var-get contract-owner))
    (begin
      (var-set paused true)
      (ok true)
    )
    (err ERR-UNAUTHORIZED)
  )
)

(define-public (unpause)
  (if (is-eq tx-sender (var-get contract-owner))
    (begin
      (var-set paused false)
      (ok true)
    )
    (err ERR-UNAUTHORIZED)
  )
)

(define-public (set-token-uri (new-uri (optional (string-utf8 256))))
  (if (is-eq tx-sender (var-get contract-owner))
    (begin
      (var-set token-uri new-uri)
      (ok true)
    )
    (err ERR-UNAUTHORIZED)
  )
)

(define-public (transfer-ownership (new-owner principal))
  (if (is-eq tx-sender (var-get contract-owner))
    (begin
      (var-set contract-owner new-owner)
      (ok true)
    )
    (err ERR-UNAUTHORIZED)
  )
)

;; Initialize minters (deployer is initial minter)
(begin
  (map-set minters tx-sender true)
)