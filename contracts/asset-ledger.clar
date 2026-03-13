;; AssetNet - Blockchain Public Asset Ledger
;; A comprehensive system for tracking government-owned property on the blockchain
;; Provides transparency, accountability, and immutable records of public assets

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u1))
(define-constant ERR-ASSET-NOT-FOUND (err u2))
(define-constant ERR-ASSET-ALREADY-EXISTS (err u3))
(define-constant ERR-INVALID-ASSET-TYPE (err u4))
(define-constant ERR-INVALID-STATUS (err u5))
(define-constant ERR-INVALID-VALUE (err u6))
(define-constant ERR-INSUFFICIENT-PERMISSIONS (err u7))
(define-constant ERR-INVALID-LOCATION (err u8))
(define-constant ERR-TRANSFER-FAILED (err u9))
(define-constant ERR-INVALID-CONDITION (err u10))

;; Asset Status Constants
(define-constant STATUS-ACTIVE u1)
(define-constant STATUS-MAINTENANCE u2)
(define-constant STATUS-RETIRED u3)
(define-constant STATUS-DISPOSED u4)
(define-constant STATUS-LOST u5)
(define-constant STATUS-DAMAGED u6)

;; Asset Type Constants
(define-constant TYPE-BUILDING u1)
(define-constant TYPE-VEHICLE u2)
(define-constant TYPE-EQUIPMENT u3)
(define-constant TYPE-LAND u4)
(define-constant TYPE-INFRASTRUCTURE u5)
(define-constant TYPE-TECHNOLOGY u6)

;; Permission Level Constants
(define-constant PERMISSION-VIEW u1)
(define-constant PERMISSION-EDIT u2)
(define-constant PERMISSION-ADMIN u3)

;; Data Structures

;; Main asset record
(define-map assets
  { asset-id: uint }
  {
    name: (string-ascii 100),
    description: (string-ascii 500),
    asset-type: uint,
    value: uint,
    acquisition-date: uint,
    current-status: uint,
    condition-rating: uint,
    location: (string-ascii 200),
    department: (string-ascii 100),
    responsible-officer: (string-ascii 100),
    last-inspection: uint,
    warranty-expiry: uint,
    maintenance-schedule: uint,
    serial-number: (string-ascii 50),
    created-at: uint,
    updated-at: uint,
    created-by: principal
  }
)

;; Asset transfer history
(define-map asset-transfers
  { transfer-id: uint }
  {
    asset-id: uint,
    from-department: (string-ascii 100),
    to-department: (string-ascii 100),
    from-officer: (string-ascii 100),
    to-officer: (string-ascii 100),
    transfer-reason: (string-ascii 300),
    transfer-date: uint,
    approved-by: principal,
    transfer-value: uint
  }
)

;; Asset maintenance records
(define-map maintenance-records
  { maintenance-id: uint }
  {
    asset-id: uint,
    maintenance-type: (string-ascii 100),
    description: (string-ascii 500),
    cost: uint,
    performed-by: (string-ascii 100),
    maintenance-date: uint,
    next-maintenance: uint,
    parts-replaced: (string-ascii 300),
    condition-before: uint,
    condition-after: uint
  }
)

;; User permissions
(define-map user-permissions
  { user: principal }
  {
    permission-level: uint,
    department: (string-ascii 100),
    can-create: bool,
    can-transfer: bool,
    can-dispose: bool,
    assigned-by: principal,
    assigned-at: uint
  }
)

;; Department information
(define-map departments
  { department-name: (string-ascii 100) }
  {
    head-of-department: (string-ascii 100),
    budget-allocated: uint,
    total-assets: uint,
    active-assets: uint,
    contact-info: (string-ascii 200),
    established-date: uint
  }
)

;; Global counters
(define-data-var asset-counter uint u0)
(define-data-var transfer-counter uint u0)
(define-data-var maintenance-counter uint u0)

;; Statistics tracking
(define-data-var total-asset-value uint u0)
(define-data-var total-assets-registered uint u0)
(define-data-var total-transfers-completed uint u0)
(define-data-var total-maintenance-performed uint u0)

;; Private Functions

;; Check if user has sufficient permissions
(define-private (check-permission (user principal) (required-level uint))
  (let ((user-perms (map-get? user-permissions { user: user })))
    (match user-perms
      perms (>= (get permission-level perms) required-level)
      false
    )
  )
)

;; Validate asset type
(define-private (is-valid-asset-type (asset-type uint))
  (and (>= asset-type TYPE-BUILDING) (<= asset-type TYPE-TECHNOLOGY))
)

;; Validate asset status
(define-private (is-valid-status (status uint))
  (and (>= status STATUS-ACTIVE) (<= status STATUS-DAMAGED))
)

;; Validate condition rating (1-10)
(define-private (is-valid-condition (condition uint))
  (and (>= condition u1) (<= condition u10))
)

;; Get next asset ID
(define-private (get-next-asset-id)
  (let ((current-id (var-get asset-counter)))
    (var-set asset-counter (+ current-id u1))
    (+ current-id u1)
  )
)

;; Get next transfer ID
(define-private (get-next-transfer-id)
  (let ((current-id (var-get transfer-counter)))
    (var-set transfer-counter (+ current-id u1))
    (+ current-id u1)
  )
)

;; Get next maintenance ID
(define-private (get-next-maintenance-id)
  (let ((current-id (var-get maintenance-counter)))
    (var-set maintenance-counter (+ current-id u1))
    (+ current-id u1)
  )
)

;; Update statistics
(define-private (update-statistics (asset-value uint) (operation (string-ascii 20)))
  (if (is-eq operation "register")
    (begin
      (var-set total-asset-value (+ (var-get total-asset-value) asset-value))
      (var-set total-assets-registered (+ (var-get total-assets-registered) u1))
    )
    (if (is-eq operation "transfer")
      (var-set total-transfers-completed (+ (var-get total-transfers-completed) u1))
      (if (is-eq operation "maintenance")
        (var-set total-maintenance-performed (+ (var-get total-maintenance-performed) u1))
        true
      )
    )
  )
)

;; Public Functions

;; Initialize contract owner permissions
(define-public (initialize)
  (if (is-eq tx-sender CONTRACT-OWNER)
    (begin
      (map-set user-permissions 
        { user: CONTRACT-OWNER }
        {
          permission-level: PERMISSION-ADMIN,
          department: "Administration",
          can-create: true,
          can-transfer: true,
          can-dispose: true,
          assigned-by: CONTRACT-OWNER,
          assigned-at: stacks-block-height
        }
      )
      (ok "Contract initialized successfully")
    )
    ERR-UNAUTHORIZED
  )
)

;; Grant user permissions
(define-public (grant-permissions 
  (user principal) 
  (permission-level uint) 
  (department (string-ascii 100))
  (can-create bool)
  (can-transfer bool)
  (can-dispose bool)
)
  (if (check-permission tx-sender PERMISSION-ADMIN)
    (if (and (>= permission-level PERMISSION-VIEW) (<= permission-level PERMISSION-ADMIN))
      (begin
        (map-set user-permissions
          { user: user }
          {
            permission-level: permission-level,
            department: department,
            can-create: can-create,
            can-transfer: can-transfer,
            can-dispose: can-dispose,
            assigned-by: tx-sender,
            assigned-at: stacks-block-height
          }
        )
        (ok "Permissions granted successfully")
      )
      ERR-INSUFFICIENT-PERMISSIONS
    )
    ERR-UNAUTHORIZED
  )
)

;; Register a new asset
(define-public (register-asset
  (name (string-ascii 100))
  (description (string-ascii 500))
  (asset-type uint)
  (value uint)
  (location (string-ascii 200))
  (department (string-ascii 100))
  (responsible-officer (string-ascii 100))
  (serial-number (string-ascii 50))
  (warranty-expiry uint)
  (maintenance-schedule uint)
)
  (let ((asset-id (get-next-asset-id))
        (user-perms (map-get? user-permissions { user: tx-sender })))
    (if (and 
          (is-some user-perms)
          (get can-create (unwrap-panic user-perms))
          (is-valid-asset-type asset-type)
          (> value u0)
          (> (len name) u0)
        )
      (begin
        (map-set assets
          { asset-id: asset-id }
          {
            name: name,
            description: description,
            asset-type: asset-type,
            value: value,
            acquisition-date: stacks-block-height,
            current-status: STATUS-ACTIVE,
            condition-rating: u10,
            location: location,
            department: department,
            responsible-officer: responsible-officer,
            last-inspection: stacks-block-height,
            warranty-expiry: warranty-expiry,
            maintenance-schedule: maintenance-schedule,
            serial-number: serial-number,
            created-at: stacks-block-height,
            updated-at: stacks-block-height,
            created-by: tx-sender
          }
        )
        (update-statistics value "register")
        (ok asset-id)
      )
      ERR-UNAUTHORIZED
    )
  )
)

;; Update asset information
(define-public (update-asset
  (asset-id uint)
  (name (string-ascii 100))
  (description (string-ascii 500))
  (location (string-ascii 200))
  (responsible-officer (string-ascii 100))
  (condition-rating uint)
)
  (let ((asset-data (map-get? assets { asset-id: asset-id })))
    (if (and
          (is-some asset-data)
          (check-permission tx-sender PERMISSION-EDIT)
          (is-valid-condition condition-rating)
          (> (len name) u0)
        )
      (begin
        (map-set assets
          { asset-id: asset-id }
          (merge (unwrap-panic asset-data)
            {
              name: name,
              description: description,
              location: location,
              responsible-officer: responsible-officer,
              condition-rating: condition-rating,
              updated-at: stacks-block-height
            }
          )
        )
        (ok "Asset updated successfully")
      )
      (if (is-none asset-data)
        ERR-ASSET-NOT-FOUND
        ERR-UNAUTHORIZED
      )
    )
  )
)

;; Transfer asset between departments
(define-public (transfer-asset
  (asset-id uint)
  (to-department (string-ascii 100))
  (to-officer (string-ascii 100))
  (transfer-reason (string-ascii 300))
)
  (let ((asset-data (map-get? assets { asset-id: asset-id }))
        (transfer-id (get-next-transfer-id))
        (user-perms (map-get? user-permissions { user: tx-sender })))
    (if (and
          (is-some asset-data)
          (is-some user-perms)
          (get can-transfer (unwrap-panic user-perms))
          (> (len to-department) u0)
          (> (len to-officer) u0)
        )
      (let ((asset (unwrap-panic asset-data)))
        (begin
          ;; Record the transfer
          (map-set asset-transfers
            { transfer-id: transfer-id }
            {
              asset-id: asset-id,
              from-department: (get department asset),
              to-department: to-department,
              from-officer: (get responsible-officer asset),
              to-officer: to-officer,
              transfer-reason: transfer-reason,
              transfer-date: stacks-block-height,
              approved-by: tx-sender,
              transfer-value: (get value asset)
            }
          )
          ;; Update asset with new department and officer
          (map-set assets
            { asset-id: asset-id }
            (merge asset
              {
                department: to-department,
                responsible-officer: to-officer,
                updated-at: stacks-block-height
              }
            )
          )
          (update-statistics u0 "transfer")
          (ok transfer-id)
        )
      )
      (if (is-none asset-data)
        ERR-ASSET-NOT-FOUND
        ERR-UNAUTHORIZED
      )
    )
  )
)

;; Record maintenance activity
(define-public (record-maintenance
  (asset-id uint)
  (maintenance-type (string-ascii 100))
  (description (string-ascii 500))
  (cost uint)
  (performed-by (string-ascii 100))
  (next-maintenance uint)
  (parts-replaced (string-ascii 300))
  (condition-after uint)
)
  (let ((asset-data (map-get? assets { asset-id: asset-id }))
        (maintenance-id (get-next-maintenance-id)))
    (if (and
          (is-some asset-data)
          (check-permission tx-sender PERMISSION-EDIT)
          (is-valid-condition condition-after)
          (> (len maintenance-type) u0)
        )
      (let ((asset (unwrap-panic asset-data)))
        (begin
          ;; Record maintenance activity
          (map-set maintenance-records
            { maintenance-id: maintenance-id }
            {
              asset-id: asset-id,
              maintenance-type: maintenance-type,
              description: description,
              cost: cost,
              performed-by: performed-by,
              maintenance-date: stacks-block-height,
              next-maintenance: next-maintenance,
              parts-replaced: parts-replaced,
              condition-before: (get condition-rating asset),
              condition-after: condition-after
            }
          )
          ;; Update asset condition and last inspection
          (map-set assets
            { asset-id: asset-id }
            (merge asset
              {
                condition-rating: condition-after,
                last-inspection: stacks-block-height,
                maintenance-schedule: next-maintenance,
                updated-at: stacks-block-height
              }
            )
          )
          (update-statistics u0 "maintenance")
          (ok maintenance-id)
        )
      )
      (if (is-none asset-data)
        ERR-ASSET-NOT-FOUND
        ERR-UNAUTHORIZED
      )
    )
  )
)

;; Update asset status
(define-public (update-asset-status (asset-id uint) (new-status uint))
  (let ((asset-data (map-get? assets { asset-id: asset-id })))
    (if (and
          (is-some asset-data)
          (check-permission tx-sender PERMISSION-EDIT)
          (is-valid-status new-status)
        )
      (begin
        (map-set assets
          { asset-id: asset-id }
          (merge (unwrap-panic asset-data)
            {
              current-status: new-status,
              updated-at: stacks-block-height
            }
          )
        )
        (ok "Asset status updated successfully")
      )
      (if (is-none asset-data)
        ERR-ASSET-NOT-FOUND
        ERR-UNAUTHORIZED
      )
    )
  )
)

;; Register a new department
(define-public (register-department
  (department-name (string-ascii 100))
  (head-of-department (string-ascii 100))
  (budget-allocated uint)
  (contact-info (string-ascii 200))
)
  (if (check-permission tx-sender PERMISSION-ADMIN)
    (if (> (len department-name) u0)
      (begin
        (map-set departments
          { department-name: department-name }
          {
            head-of-department: head-of-department,
            budget-allocated: budget-allocated,
            total-assets: u0,
            active-assets: u0,
            contact-info: contact-info,
            established-date: stacks-block-height
          }
        )
        (ok "Department registered successfully")
      )
      ERR-INVALID-VALUE
    )
    ERR-UNAUTHORIZED
  )
)

;; Read-only functions

;; Get asset details
(define-read-only (get-asset (asset-id uint))
  (map-get? assets { asset-id: asset-id })
)

;; Get asset transfer history
(define-read-only (get-transfer (transfer-id uint))
  (map-get? asset-transfers { transfer-id: transfer-id })
)

;; Get maintenance record
(define-read-only (get-maintenance-record (maintenance-id uint))
  (map-get? maintenance-records { maintenance-id: maintenance-id })
)

;; Get user permissions
(define-read-only (get-user-permissions (user principal))
  (map-get? user-permissions { user: user })
)

;; Get department information
(define-read-only (get-department (department-name (string-ascii 100)))
  (map-get? departments { department-name: department-name })
)

;; Get system statistics
(define-read-only (get-system-stats)
  {
    total-asset-value: (var-get total-asset-value),
    total-assets-registered: (var-get total-assets-registered),
    total-transfers-completed: (var-get total-transfers-completed),
    total-maintenance-performed: (var-get total-maintenance-performed),
    current-block: stacks-block-height
  }
)

;; Get asset counter
(define-read-only (get-asset-count)
  (var-get asset-counter)
)

;; Get transfer counter  
(define-read-only (get-transfer-count)
  (var-get transfer-counter)
)

;; Get maintenance counter
(define-read-only (get-maintenance-count)
  (var-get maintenance-counter)
)

;; Check if user can perform action
(define-read-only (can-user-perform-action (user principal) (action (string-ascii 20)))
  (let ((user-perms (map-get? user-permissions { user: user })))
    (match user-perms
      perms (if (is-eq action "create")
              (get can-create perms)
              (if (is-eq action "transfer")
                (get can-transfer perms)
                (if (is-eq action "dispose")
                  (get can-dispose perms)
                  false
                )
              )
            )
      false
    )
  )
)

