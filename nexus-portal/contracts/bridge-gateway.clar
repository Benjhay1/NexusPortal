;; Contract owner and bridge operators
(define-constant BRIDGE-ADMIN tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-NETWORK (err u101))
(define-constant ERR-INSUFFICIENT-BALANCE (err u102))
(define-constant ERR-TRANSFER-ALREADY-PROCESSED (err u103))
(define-constant ERR-INVALID-SIGNATURE-COUNT (err u104))
(define-constant ERR-TRANSFER-NOT-FOUND (err u105))
(define-constant ERR-BRIDGE-PAUSED (err u106))

;; Supported networks and bridge configuration
(define-constant NETWORK-ETHEREUM u1)
(define-constant NETWORK-BITCOIN u2)
(define-constant NETWORK-POLYGON u3)
(define-constant MIN-CONFIRMATIONS u3)
(define-constant BRIDGE-FEE u100000) ;; 0.1 STX
(define-constant MAX-TRANSFER-AMOUNT u100000000000) ;; 100,000 STX

;; Cross-chain transfer tracking
(define-map bridge-transfers
  { transfer-id: uint }
  {
    sender: principal,
    recipient: (string-ascii 64),
    amount: uint,
    target-network: uint,
    source-tx-hash: (string-ascii 64),
    target-tx-hash: (string-ascii 64),
    confirmations: uint,
    is-processed: bool,
    timestamp: uint,
    fee-paid: uint
  }
)

;; Network validators and operators
(define-map network-validators
  { validator: principal, network: uint }
  { is-active: bool, reputation: uint, total-validated: uint }
)

;; Validator signatures for transfers
(define-map transfer-signatures
  { transfer-id: uint, validator: principal }
  { signature-hash: (string-ascii 128), signed-at: uint }
)

;; Network configuration and status
(define-map network-config
  { network: uint }
  {
    is-enabled: bool,
    min-validators: uint,
    transfer-limit: uint,
    fee-rate: uint,
    last-sync-block: uint
  }
)

;; Locked assets for outbound transfers
(define-map locked-assets
  { user: principal, network: uint }
  { amount: uint, lock-timestamp: uint, unlock-height: uint }
)

;; Contract state variables
(define-data-var next-transfer-id uint u1)
(define-data-var bridge-paused bool false)
(define-data-var total-transfers uint u0)
(define-data-var total-volume uint u0)
(define-data-var validator-threshold uint u3)

;; Initialize supported networks
(map-set network-config { network: NETWORK-ETHEREUM } 
         { is-enabled: true, min-validators: u3, transfer-limit: MAX-TRANSFER-AMOUNT, fee-rate: BRIDGE-FEE, last-sync-block: u0 })
(map-set network-config { network: NETWORK-BITCOIN } 
         { is-enabled: true, min-validators: u3, transfer-limit: MAX-TRANSFER-AMOUNT, fee-rate: BRIDGE-FEE, last-sync-block: u0 })

;; Helper function to check if validator has signed
(define-private (has-validator-signed (transfer-id uint) (validator principal))
  (is-some (map-get? transfer-signatures { transfer-id: transfer-id, validator: validator })))

;; Input validation functions
(define-private (validate-recipient-format (recipient (string-ascii 64)))
  (let ((recipient-len (len recipient)))
    (and 
      (> recipient-len u0)
      (< recipient-len u65)
      (not (is-eq (element-at recipient u0) (some " ")))
    )
  )
)

(define-private (validate-hash-format (hash (string-ascii 64)))
  (let ((hash-len (len hash)))
    (and 
      (> hash-len u0)
      (<= hash-len u64)
    )
  )
)

(define-private (validate-signature-format (signature (string-ascii 128)))
  (let ((sig-len (len signature)))
    (and 
      (> sig-len u0)
      (<= sig-len u128)
    )
  )
)

;; Helper function to validate network support
(define-private (is-network-supported (network uint))
  (match (map-get? network-config { network: network })
    config-data (get is-enabled config-data)
    false))

;; Initiate cross-chain transfer
(define-public (initiate-transfer (amount uint) (recipient (string-ascii 64)) (target-network uint))
  (let ((transfer-id (var-get next-transfer-id))
        (user-balance (stx-get-balance tx-sender))
        (total-cost (+ amount BRIDGE-FEE)))
    
    ;; Input validation
    (asserts! (validate-recipient-format recipient) ERR-INVALID-NETWORK)
    (asserts! (not (var-get bridge-paused)) ERR-BRIDGE-PAUSED)
    (asserts! (is-network-supported target-network) ERR-INVALID-NETWORK)
    (asserts! (>= user-balance total-cost) ERR-INSUFFICIENT-BALANCE)
    (asserts! (<= amount MAX-TRANSFER-AMOUNT) ERR-INSUFFICIENT-BALANCE)
    (asserts! (> amount u0) ERR-INSUFFICIENT-BALANCE)
    
    ;; Lock assets for transfer
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (try! (stx-transfer? BRIDGE-FEE tx-sender (as-contract tx-sender)))
    
    ;; Create transfer record
    (map-set bridge-transfers
      { transfer-id: transfer-id }
      {
        sender: tx-sender,
        recipient: recipient,
        amount: amount,
        target-network: target-network,
        source-tx-hash: "",
        target-tx-hash: "",
        confirmations: u0,
        is-processed: false,
        timestamp: block-height,
        fee-paid: BRIDGE-FEE
      })
    
    ;; Update contract state
    (var-set next-transfer-id (+ transfer-id u1))
    (var-set total-transfers (+ (var-get total-transfers) u1))
    (var-set total-volume (+ (var-get total-volume) amount))
    
    (ok transfer-id)))

;; Validator signs transfer confirmation
(define-public (validate-transfer (transfer-id uint) (signature-hash (string-ascii 128)) (target-tx-hash (string-ascii 64)))
  (let ((transfer-data (unwrap! (map-get? bridge-transfers { transfer-id: transfer-id }) ERR-TRANSFER-NOT-FOUND))
        (validator-data (map-get? network-validators { validator: tx-sender, network: (get target-network transfer-data) })))
    
    ;; Input validation
    (asserts! (validate-signature-format signature-hash) ERR-INVALID-SIGNATURE-COUNT)
    (asserts! (validate-hash-format target-tx-hash) ERR-INVALID-NETWORK)
    (asserts! (> transfer-id u0) ERR-TRANSFER-NOT-FOUND)
    (asserts! (is-some validator-data) ERR-NOT-AUTHORIZED)
    (asserts! (get is-active (unwrap! validator-data ERR-NOT-AUTHORIZED)) ERR-NOT-AUTHORIZED)
    (asserts! (not (get is-processed transfer-data)) ERR-TRANSFER-ALREADY-PROCESSED)
    
    ;; Record validator signature
    (map-set transfer-signatures
      { transfer-id: transfer-id, validator: tx-sender }
      { signature-hash: signature-hash, signed-at: block-height })
    
    ;; Update transfer with target transaction hash
    (map-set bridge-transfers
      { transfer-id: transfer-id }
      (merge transfer-data { 
        target-tx-hash: target-tx-hash,
        confirmations: (+ (get confirmations transfer-data) u1)
      }))
    
    ;; Update validator stats
    (map-set network-validators
      { validator: tx-sender, network: (get target-network transfer-data) }
      (merge (unwrap! validator-data ERR-NOT-AUTHORIZED) {
        total-validated: (+ (get total-validated (unwrap! validator-data ERR-NOT-AUTHORIZED)) u1)
      }))
    
    (ok true)))

;; Complete transfer after sufficient confirmations
(define-public (complete-transfer (transfer-id uint))
  (let ((transfer-data (unwrap! (map-get? bridge-transfers { transfer-id: transfer-id }) ERR-TRANSFER-NOT-FOUND)))
    ;; Input validation
    (asserts! (> transfer-id u0) ERR-TRANSFER-NOT-FOUND)
    (asserts! (not (get is-processed transfer-data)) ERR-TRANSFER-ALREADY-PROCESSED)
    (asserts! (>= (get confirmations transfer-data) (var-get validator-threshold)) ERR-INVALID-SIGNATURE-COUNT)
    
    ;; Mark transfer as processed
    (map-set bridge-transfers
      { transfer-id: transfer-id }
      (merge transfer-data { is-processed: true }))
    
    (ok true)))

;; Process inbound transfer from external network
(define-public (process-inbound-transfer (amount uint) (recipient principal) (source-network uint) (source-tx-hash (string-ascii 64)))
  (let ((transfer-id (var-get next-transfer-id)))
    ;; Input validation
    (asserts! (> amount u0) ERR-INSUFFICIENT-BALANCE)
    (asserts! (<= amount MAX-TRANSFER-AMOUNT) ERR-INSUFFICIENT-BALANCE)
    (asserts! (validate-hash-format source-tx-hash) ERR-INVALID-NETWORK)
    (asserts! (is-network-supported source-network) ERR-INVALID-NETWORK)
    
    ;; Create inbound transfer record
    (map-set bridge-transfers
      { transfer-id: transfer-id }
      {
        sender: recipient, ;; For inbound, recipient becomes sender in record
        recipient: "inbound-transfer", ;; Static string for inbound transfers
        amount: amount,
        target-network: u0, ;; 0 indicates inbound to current network
        source-tx-hash: source-tx-hash,
        target-tx-hash: "",
        confirmations: u1,
        is-processed: false,
        timestamp: block-height,
        fee-paid: u0
      })
    
    ;; Transfer assets to recipient
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    
    ;; Update state
    (var-set next-transfer-id (+ transfer-id u1))
    (var-set total-transfers (+ (var-get total-transfers) u1))
    
    (ok transfer-id)))

;; Admin function to add network validator
(define-public (add-validator (validator principal) (network uint))
  (begin
    (asserts! (is-eq tx-sender BRIDGE-ADMIN) ERR-NOT-AUTHORIZED)
    (asserts! (is-network-supported network) ERR-INVALID-NETWORK)
    (asserts! (not (is-eq validator BRIDGE-ADMIN)) ERR-NOT-AUTHORIZED)
    
    (map-set network-validators
      { validator: validator, network: network }
      { is-active: true, reputation: u100, total-validated: u0 })
    
    (ok true)))

;; Admin function to pause/unpause bridge
(define-public (set-bridge-status (paused bool))
  (begin
    (asserts! (is-eq tx-sender BRIDGE-ADMIN) ERR-NOT-AUTHORIZED)
    (var-set bridge-paused paused)
    (ok true)))

;; Get transfer information
(define-read-only (get-transfer (transfer-id uint))
  (map-get? bridge-transfers { transfer-id: transfer-id }))

;; Get validator information
(define-read-only (get-validator (validator principal) (network uint))
  (map-get? network-validators { validator: validator, network: network }))

;; Check if transfer has enough confirmations
(define-read-only (is-transfer-confirmed (transfer-id uint))
  (match (map-get? bridge-transfers { transfer-id: transfer-id })
    transfer-data (>= (get confirmations transfer-data) (var-get validator-threshold))
    false))

;; Get bridge statistics
(define-read-only (get-bridge-stats)
  {
    total-transfers: (var-get total-transfers),
    total-volume: (var-get total-volume),
    bridge-paused: (var-get bridge-paused),
    validator-threshold: (var-get validator-threshold),
    contract-balance: (stx-get-balance (as-contract tx-sender))
  })