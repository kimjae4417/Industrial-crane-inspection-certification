;; Crane Inspection Manager
;; Construction safety platform for crane equipment inspections and operator certification

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))
(define-constant err-invalid-input (err u105))
(define-constant err-not-inspector (err u106))
(define-constant err-expired (err u107))
(define-constant err-equipment-not-active (err u108))
(define-constant err-invalid-capacity (err u109))

;; Equipment status constants
(define-constant status-active u1)
(define-constant status-inactive u2)
(define-constant status-under-inspection u3)
(define-constant status-failed-inspection u4)
(define-constant status-out-of-service u5)

;; Certification status constants
(define-constant cert-valid u1)
(define-constant cert-expired u2)
(define-constant cert-suspended u3)
(define-constant cert-revoked u4)
(define-constant cert-pending-renewal u5)

;; Inspection type constants
(define-constant inspection-annual u1)
(define-constant inspection-quarterly u2)
(define-constant inspection-monthly u3)
(define-constant inspection-load-test u4)
(define-constant inspection-incident u5)

;; Data Variables
(define-data-var equipment-nonce uint u0)
(define-data-var inspection-nonce uint u0)
(define-data-var operator-nonce uint u0)
(define-data-var load-test-nonce uint u0)
(define-data-var total-equipment uint u0)
(define-data-var total-inspections uint u0)
(define-data-var total-operators uint u0)

;; Data Maps

;; Equipment registry
(define-map equipment
  uint
  {
    equipment-type: (string-ascii 64),
    manufacturer: (string-ascii 128),
    model: (string-ascii 128),
    serial-number: (string-ascii 64),
    max-load-capacity: uint,
    registration-date: uint,
    status: uint,
    owner: principal,
    current-location: (string-ascii 256),
    last-inspection-date: (optional uint),
    next-inspection-due: (optional uint)
  }
)

;; Authorized inspectors
(define-map inspectors
  principal
  {
    name: (string-ascii 128),
    certification-number: (string-ascii 64),
    certification-expiry: uint,
    authorized-date: uint,
    total-inspections: uint,
    active: bool
  }
)

;; Inspection records
(define-map inspections
  uint
  {
    equipment-id: uint,
    inspector: principal,
    inspection-type: uint,
    inspection-date: uint,
    findings: (string-utf8 500),
    passed: bool,
    next-inspection-date: uint,
    notes: (optional (string-utf8 500))
  }
)

;; Operator certifications
(define-map operators
  uint
  {
    operator-address: principal,
    name: (string-ascii 128),
    license-number: (string-ascii 64),
    certification-date: uint,
    expiration-date: uint,
    certification-status: uint,
    equipment-types: (list 10 (string-ascii 64)),
    medical-clearance-date: (optional uint),
    training-hours: uint
  }
)

;; Load test records
(define-map load-tests
  uint
  {
    equipment-id: uint,
    test-date: uint,
    test-load-weight: uint,
    max-capacity-tested: uint,
    passed: bool,
    inspector: principal,
    test-duration: uint,
    notes: (optional (string-utf8 500))
  }
)

;; Equipment inspection history tracking
(define-map equipment-inspection-count
  uint
  uint
)

;; Inspector performance stats
(define-map inspector-stats
  principal
  {
    total-inspections: uint,
    passed-inspections: uint,
    failed-inspections: uint,
    load-tests-conducted: uint
  }
)

;; Compliance tracking
(define-map compliance-records
  uint
  {
    equipment-id: uint,
    last-osha-audit: (optional uint),
    compliance-status: bool,
    violations: uint,
    last-violation-date: (optional uint)
  }
)

;; Read-only functions

(define-read-only (get-equipment (equipment-id uint))
  (map-get? equipment equipment-id)
)

(define-read-only (get-inspector (inspector principal))
  (map-get? inspectors inspector)
)

(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections inspection-id)
)

(define-read-only (get-operator (operator-id uint))
  (map-get? operators operator-id)
)

(define-read-only (get-load-test (test-id uint))
  (map-get? load-tests test-id)
)

(define-read-only (get-equipment-inspection-count (equipment-id uint))
  (default-to u0 (map-get? equipment-inspection-count equipment-id))
)

(define-read-only (get-inspector-stats (inspector principal))
  (default-to 
    { total-inspections: u0, passed-inspections: u0, failed-inspections: u0, load-tests-conducted: u0 }
    (map-get? inspector-stats inspector)
  )
)

(define-read-only (get-compliance-record (equipment-id uint))
  (map-get? compliance-records equipment-id)
)

(define-read-only (get-total-equipment)
  (var-get total-equipment)
)

(define-read-only (get-total-inspections)
  (var-get total-inspections)
)

(define-read-only (get-total-operators)
  (var-get total-operators)
)

(define-read-only (is-inspector (address principal))
  (match (map-get? inspectors address)
    inspector (get active inspector)
    false
  )
)

(define-read-only (is-equipment-compliant (equipment-id uint))
  (match (map-get? equipment equipment-id)
    equip
      (match (get next-inspection-due equip)
        due-date (>= due-date block-height)
        false
      )
    false
  )
)

;; Private functions

(define-private (update-inspector-stat (inspector principal) (stat-type (string-ascii 20)) (passed bool))
  (let
    (
      (current-stats (get-inspector-stats inspector))
    )
    (if (is-eq stat-type "inspection")
      (map-set inspector-stats inspector 
        (merge current-stats {
          total-inspections: (+ (get total-inspections current-stats) u1),
          passed-inspections: (if passed (+ (get passed-inspections current-stats) u1) (get passed-inspections current-stats)),
          failed-inspections: (if (not passed) (+ (get failed-inspections current-stats) u1) (get failed-inspections current-stats))
        })
      )
      (if (is-eq stat-type "load-test")
        (map-set inspector-stats inspector
          (merge current-stats {
            load-tests-conducted: (+ (get load-tests-conducted current-stats) u1)
          })
        )
        true
      )
    )
  )
)

;; Public functions

;; Register an authorized inspector
(define-public (register-inspector 
  (inspector principal)
  (name (string-ascii 128))
  (cert-number (string-ascii 64))
  (cert-expiry uint)
)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? inspectors inspector)) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len cert-number) u0) err-invalid-input)
    (asserts! (> cert-expiry block-height) err-invalid-input)
    
    (ok (map-set inspectors inspector {
      name: name,
      certification-number: cert-number,
      certification-expiry: cert-expiry,
      authorized-date: block-height,
      total-inspections: u0,
      active: true
    }))
  )
)

;; Deactivate an inspector
(define-public (deactivate-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? inspectors inspector)
      inspector-data
        (ok (map-set inspectors inspector (merge inspector-data { active: false })))
      err-not-found
    )
  )
)

;; Register crane equipment
(define-public (register-equipment
  (equipment-type (string-ascii 64))
  (manufacturer (string-ascii 128))
  (model (string-ascii 128))
  (serial-number (string-ascii 64))
  (max-load-capacity uint)
  (current-location (string-ascii 256))
)
  (let
    (
      (equipment-id (var-get equipment-nonce))
    )
    (asserts! (> (len equipment-type) u0) err-invalid-input)
    (asserts! (> (len manufacturer) u0) err-invalid-input)
    (asserts! (> (len model) u0) err-invalid-input)
    (asserts! (> (len serial-number) u0) err-invalid-input)
    (asserts! (> max-load-capacity u0) err-invalid-capacity)
    
    (map-set equipment equipment-id {
      equipment-type: equipment-type,
      manufacturer: manufacturer,
      model: model,
      serial-number: serial-number,
      max-load-capacity: max-load-capacity,
      registration-date: block-height,
      status: status-active,
      owner: tx-sender,
      current-location: current-location,
      last-inspection-date: none,
      next-inspection-due: none
    })
    
    ;; Initialize compliance record
    (map-set compliance-records equipment-id {
      equipment-id: equipment-id,
      last-osha-audit: none,
      compliance-status: true,
      violations: u0,
      last-violation-date: none
    })
    
    (var-set equipment-nonce (+ equipment-id u1))
    (var-set total-equipment (+ (var-get total-equipment) u1))
    
    (ok equipment-id)
  )
)

;; Update equipment location
(define-public (update-equipment-location (equipment-id uint) (new-location (string-ascii 256)))
  (let
    (
      (equip (unwrap! (map-get? equipment equipment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner equip)) err-unauthorized)
    (asserts! (> (len new-location) u0) err-invalid-input)
    
    (ok (map-set equipment equipment-id
      (merge equip { current-location: new-location })
    ))
  )
)

;; Perform inspection
(define-public (perform-inspection
  (equipment-id uint)
  (inspection-type uint)
  (findings (string-utf8 500))
  (passed bool)
  (next-inspection-date uint)
  (notes (optional (string-utf8 500)))
)
  (let
    (
      (inspection-id (var-get inspection-nonce))
      (equip (unwrap! (map-get? equipment equipment-id) err-not-found))
      (inspector-data (unwrap! (map-get? inspectors tx-sender) err-not-inspector))
    )
    (asserts! (get active inspector-data) err-not-inspector)
    (asserts! (> (get certification-expiry inspector-data) block-height) err-expired)
    (asserts! (> next-inspection-date block-height) err-invalid-input)
    
    ;; Record inspection
    (map-set inspections inspection-id {
      equipment-id: equipment-id,
      inspector: tx-sender,
      inspection-type: inspection-type,
      inspection-date: block-height,
      findings: findings,
      passed: passed,
      next-inspection-date: next-inspection-date,
      notes: notes
    })
    
    ;; Update equipment status and inspection dates
    (map-set equipment equipment-id
      (merge equip {
        status: (if passed status-active status-failed-inspection),
        last-inspection-date: (some block-height),
        next-inspection-due: (some next-inspection-date)
      })
    )
    
    ;; Update inspection count
    (let
      (
        (current-count (get-equipment-inspection-count equipment-id))
      )
      (map-set equipment-inspection-count equipment-id (+ current-count u1))
    )
    
    ;; Update inspector stats
    (update-inspector-stat tx-sender "inspection" passed)
    
    ;; Update compliance if failed
    (if (not passed)
      (match (map-get? compliance-records equipment-id)
        compliance
          (map-set compliance-records equipment-id
            (merge compliance {
              compliance-status: false,
              violations: (+ (get violations compliance) u1),
              last-violation-date: (some block-height)
            })
          )
        true
      )
      true
    )
    
    (var-set inspection-nonce (+ inspection-id u1))
    (var-set total-inspections (+ (var-get total-inspections) u1))
    
    (ok inspection-id)
  )
)

;; Register operator
(define-public (register-operator
  (operator-address principal)
  (name (string-ascii 128))
  (license-number (string-ascii 64))
  (expiration-date uint)
  (equipment-types (list 10 (string-ascii 64)))
  (training-hours uint)
)
  (let
    (
      (operator-id (var-get operator-nonce))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> (len license-number) u0) err-invalid-input)
    (asserts! (> expiration-date block-height) err-invalid-input)
    (asserts! (> (len equipment-types) u0) err-invalid-input)
    
    (map-set operators operator-id {
      operator-address: operator-address,
      name: name,
      license-number: license-number,
      certification-date: block-height,
      expiration-date: expiration-date,
      certification-status: cert-valid,
      equipment-types: equipment-types,
      medical-clearance-date: none,
      training-hours: training-hours
    })
    
    (var-set operator-nonce (+ operator-id u1))
    (var-set total-operators (+ (var-get total-operators) u1))
    
    (ok operator-id)
  )
)

;; Update operator medical clearance
(define-public (update-medical-clearance (operator-id uint) (clearance-date uint))
  (let
    (
      (operator (unwrap! (map-get? operators operator-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get operator-address operator)) err-unauthorized)
    (asserts! (>= clearance-date block-height) err-invalid-input)
    
    (ok (map-set operators operator-id
      (merge operator { medical-clearance-date: (some clearance-date) })
    ))
  )
)

;; Perform load test
(define-public (perform-load-test
  (equipment-id uint)
  (test-load-weight uint)
  (max-capacity-tested uint)
  (passed bool)
  (test-duration uint)
  (notes (optional (string-utf8 500)))
)
  (let
    (
      (test-id (var-get load-test-nonce))
      (equip (unwrap! (map-get? equipment equipment-id) err-not-found))
      (inspector-data (unwrap! (map-get? inspectors tx-sender) err-not-inspector))
    )
    (asserts! (get active inspector-data) err-not-inspector)
    (asserts! (<= max-capacity-tested (get max-load-capacity equip)) err-invalid-capacity)
    (asserts! (<= test-load-weight max-capacity-tested) err-invalid-capacity)
    
    (map-set load-tests test-id {
      equipment-id: equipment-id,
      test-date: block-height,
      test-load-weight: test-load-weight,
      max-capacity-tested: max-capacity-tested,
      passed: passed,
      inspector: tx-sender,
      test-duration: test-duration,
      notes: notes
    })
    
    ;; Update inspector stats
    (update-inspector-stat tx-sender "load-test" passed)
    
    ;; Update equipment status if failed
    (if (not passed)
      (map-set equipment equipment-id
        (merge equip { status: status-failed-inspection })
      )
      true
    )
    
    (var-set load-test-nonce (+ test-id u1))
    (ok test-id)
  )
)

;; Update equipment status
(define-public (update-equipment-status (equipment-id uint) (new-status uint))
  (let
    (
      (equip (unwrap! (map-get? equipment equipment-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-status status-out-of-service) err-invalid-status)
    (asserts! (>= new-status status-active) err-invalid-status)
    
    (ok (map-set equipment equipment-id
      (merge equip { status: new-status })
    ))
  )
)

;; Suspend operator certification
(define-public (suspend-operator (operator-id uint))
  (let
    (
      (operator (unwrap! (map-get? operators operator-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (ok (map-set operators operator-id
      (merge operator { certification-status: cert-suspended })
    ))
  )
)

;; Record OSHA audit
(define-public (record-osha-audit (equipment-id uint) (audit-passed bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (match (map-get? compliance-records equipment-id)
      compliance
        (ok (map-set compliance-records equipment-id
          (merge compliance {
            last-osha-audit: (some block-height),
            compliance-status: audit-passed
          })
        ))
      err-not-found
    )
  )
)

