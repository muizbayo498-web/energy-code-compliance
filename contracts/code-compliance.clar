;; Energy Code Compliance Contract
;; Building platform for code interpretation and compliance management

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var review-counter uint u0)

;; Data Maps
(define-map compliance-projects
    { project-id: uint }
    {
        building-owner: principal,
        consultant: principal,
        project-name: (string-ascii 100),
        building-type: (string-ascii 50),
        code-version: (string-ascii 50),
        status: (string-ascii 20),
        created-at: uint
    }
)

(define-map code-requirements
    { project-id: uint, requirement-id: uint }
    {
        requirement-type: (string-ascii 100),
        description: (string-ascii 200),
        compliance-status: bool,
        documentation-hash: (string-ascii 64)
    }
)

(define-map plan-reviews
    { review-id: uint }
    {
        project-id: uint,
        reviewer: principal,
        review-type: (string-ascii 50),
        findings: (string-ascii 200),
        approved: bool,
        review-date: uint
    }
)

(define-map inspections
    { project-id: uint, inspection-number: uint }
    {
        inspector: principal,
        inspection-type: (string-ascii 50),
        passed: bool,
        notes: (string-ascii 200),
        inspection-date: uint
    }
)

(define-data-var requirement-counter uint u0)
(define-data-var inspection-counter uint u0)

;; Project Management Functions
(define-public (create-project
    (owner principal)
    (name (string-ascii 100))
    (building-type (string-ascii 50))
    (code-version (string-ascii 50)))
    (let
        (
            (project-id (+ (var-get project-counter) u1))
        )
        (map-set compliance-projects
            { project-id: project-id }
            {
                building-owner: owner,
                consultant: tx-sender,
                project-name: name,
                building-type: building-type,
                code-version: code-version,
                status: "initiated",
                created-at: stacks-block-height
            }
        )
        (var-set project-counter project-id)
        (ok project-id)
    )
)

(define-public (add-code-requirement
    (project-id uint)
    (req-type (string-ascii 100))
    (description (string-ascii 200))
    (doc-hash (string-ascii 64)))
    (let
        (
            (project (unwrap! (map-get? compliance-projects { project-id: project-id }) err-not-found))
            (req-id (+ (var-get requirement-counter) u1))
        )
        (asserts! (is-eq tx-sender (get consultant project)) err-unauthorized)
        (map-set code-requirements
            { project-id: project-id, requirement-id: req-id }
            {
                requirement-type: req-type,
                description: description,
                compliance-status: false,
                documentation-hash: doc-hash
            }
        )
        (var-set requirement-counter req-id)
        (ok req-id)
    )
)

(define-public (update-compliance-status
    (project-id uint)
    (requirement-id uint)
    (compliant bool))
    (let
        (
            (project (unwrap! (map-get? compliance-projects { project-id: project-id }) err-not-found))
            (requirement (unwrap! (map-get? code-requirements 
                { project-id: project-id, requirement-id: requirement-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get consultant project)) err-unauthorized)
        (map-set code-requirements
            { project-id: project-id, requirement-id: requirement-id }
            (merge requirement { compliance-status: compliant })
        )
        (ok true)
    )
)

;; Plan Review Functions
(define-public (submit-plan-review
    (project-id uint)
    (review-type (string-ascii 50))
    (findings (string-ascii 200))
    (approved bool))
    (let
        (
            (project (unwrap! (map-get? compliance-projects { project-id: project-id }) err-not-found))
            (review-id (+ (var-get review-counter) u1))
        )
        (map-set plan-reviews
            { review-id: review-id }
            {
                project-id: project-id,
                reviewer: tx-sender,
                review-type: review-type,
                findings: findings,
                approved: approved,
                review-date: stacks-block-height
            }
        )
        (var-set review-counter review-id)
        (ok review-id)
    )
)

;; Inspection Coordination Functions
(define-public (record-inspection
    (project-id uint)
    (inspection-type (string-ascii 50))
    (passed bool)
    (notes (string-ascii 200)))
    (let
        (
            (project (unwrap! (map-get? compliance-projects { project-id: project-id }) err-not-found))
            (inspection-num (+ (var-get inspection-counter) u1))
        )
        (map-set inspections
            { project-id: project-id, inspection-number: inspection-num }
            {
                inspector: tx-sender,
                inspection-type: inspection-type,
                passed: passed,
                notes: notes,
                inspection-date: stacks-block-height
            }
        )
        (var-set inspection-counter inspection-num)
        (ok inspection-num)
    )
)

(define-public (update-project-status
    (project-id uint)
    (new-status (string-ascii 20)))
    (let
        (
            (project (unwrap! (map-get? compliance-projects { project-id: project-id }) err-not-found))
        )
        (asserts! (or
            (is-eq tx-sender (get consultant project))
            (is-eq tx-sender (get building-owner project))) err-unauthorized)
        (map-set compliance-projects
            { project-id: project-id }
            (merge project { status: new-status })
        )
        (ok true)
    )
)

;; Read-only Functions
(define-read-only (get-project (project-id uint))
    (ok (map-get? compliance-projects { project-id: project-id }))
)

(define-read-only (get-requirement (project-id uint) (requirement-id uint))
    (ok (map-get? code-requirements { project-id: project-id, requirement-id: requirement-id }))
)

(define-read-only (get-review (review-id uint))
    (ok (map-get? plan-reviews { review-id: review-id }))
)

(define-read-only (get-inspection (project-id uint) (inspection-number uint))
    (ok (map-get? inspections { project-id: project-id, inspection-number: inspection-number }))
)

(define-read-only (get-project-count)
    (ok (var-get project-counter))
)

