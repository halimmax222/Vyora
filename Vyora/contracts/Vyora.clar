;; Vyora - Decentralized Space Colony Management Protocol
;; A sophisticated smart contract system for managing succession protocols 
;; and resource allocation in space colony operations on the Stacks blockchain

;; Error codes
(define-constant ERR-ACCESS-DENIED (err u100))
(define-constant ERR-COLONY-ALREADY-ESTABLISHED (err u101))
(define-constant ERR-COLONY-NOT-FOUND (err u102))
(define-constant ERR-INVALID-COLONIST (err u103))
(define-constant ERR-PROTOCOL-ACTIVATED (err u104))
(define-constant ERR-INSUFFICIENT-RESOURCES (err u105))
(define-constant ERR-INVALID-MISSION-DURATION (err u106))
(define-constant ERR-ZERO-ALLOCATION (err u107))
(define-constant ERR-INVALID-COMMANDER (err u108))
(define-constant ERR-INVALID-RESOURCE-TYPE (err u109))
(define-constant ERR-INVALID-MISSION-LOG (err u110))
(define-constant ERR-INVALID-ALLOCATION-RATIO (err u111))

;; Constants for validation
(define-constant VALID-RESOURCE-TYPES (list 
    "FUSION-CORES"
    "LIFE-SUPPORT"
    "QUANTUM-METALS"
    "TERRAFORMING"
    "SHIELD-MODULES"
    "RESEARCH-DATA"
))

(define-constant MAX-ALLOCATION-RATIO u100)
(define-constant MIN-ALLOCATION-RATIO u1)
(define-constant MAX-MISSION-DURATION u31536000) ;; 365 days in seconds
(define-constant MIN-MISSION-DURATION u2592000) ;; 30 days in seconds

;; Data Maps - Core storage structures for Stellaris operations
(define-map stellaris-colonies
    principal
    {
        active: bool,
        mission-commander: principal,
        last-protocol-check: uint,
        protocol-activated: bool,
        total-allocations: uint
    }
)

(define-map stellaris-colonists
    { colony-governor: principal, colonist: principal }
    {
        resource-allocation: uint,
        resource-type: (string-ascii 14),
        mission-log: (optional (string-utf8 256))
    }
)

(define-map stellaris-governor-metrics
    principal
    {
        last-earth-contact: uint,
        mission-rotation: uint
    }
)

;; Define data variables
(define-data-var space-command principal tx-sender)
(define-data-var minimum-mission-rotation uint MIN-MISSION-DURATION)
(define-data-var maximum-mission-rotation uint MAX-MISSION-DURATION)

;; Private validation functions
(define-private (validate-mission-log (log (optional (string-utf8 256))))
    (match log
        mission-entry (and 
            (is-some log)
            (< (len mission-entry) u256)
            (> (len mission-entry) u0)
            (not (is-eq mission-entry u""))
        )
        true
    )
)

(define-private (validate-resource-type (resource (string-ascii 14)))
    (and
        (not (is-eq resource ""))
        (is-some (index-of VALID-RESOURCE-TYPES resource))
    )
)

(define-private (validate-allocation-ratio (allocation uint))
    (and 
        (>= allocation MIN-ALLOCATION-RATIO)
        (<= allocation MAX-ALLOCATION-RATIO)
    )
)

(define-private (validate-mission-duration (mission uint))
    (and 
        (>= mission MIN-MISSION-DURATION)
        (<= mission MAX-MISSION-DURATION)
        (> mission u0)
    )
)

(define-private (sanitize-log (input (string-utf8 256)))
    (let 
        (
            (default-log u"INVALID")
        )
        (if (> (len input) u0)
            input
            default-log
        )
    )
)

(define-private (sanitize-mission (mission uint))
    (if (and (>= mission MIN-MISSION-DURATION) (<= mission MAX-MISSION-DURATION))
        mission
        MIN-MISSION-DURATION
    )
)

(define-private (sanitize-allocation (allocation uint))
    (if (and (>= allocation MIN-ALLOCATION-RATIO) (<= allocation MAX-ALLOCATION-RATIO))
        allocation
        MIN-ALLOCATION-RATIO
    )
)

;; Public functions - Core Stellaris functionality

;; Establish new space colony with Stellaris protocol
(define-public (establish-colony (mission-commander principal))
    (let
        (
            (governor tx-sender)
        )
        (asserts! (not (is-eq mission-commander governor)) ERR-INVALID-COMMANDER)
        (asserts! (is-none (map-get? stellaris-colonies governor)) ERR-COLONY-ALREADY-ESTABLISHED)
        (ok (map-set stellaris-colonies
            governor
            {
                active: true,
                mission-commander: mission-commander,
                last-protocol-check: block-height,
                protocol-activated: false,
                total-allocations: u0
            }
        ))
    )
)

;; Assign colony colonist with comprehensive input validation
(define-public (assign-colonist (colonist principal) (allocation uint) (resource (string-ascii 14)) (log (optional (string-utf8 256))))
    (let
        (
            (governor tx-sender)
            (colony-data (unwrap! (map-get? stellaris-colonies governor) ERR-COLONY-NOT-FOUND))
            (current-colonist-data (map-get? stellaris-colonists { colony-governor: governor, colonist: colonist }))
            (current-allocation (default-to u0 (get resource-allocation current-colonist-data)))
            (sanitized-allocation (sanitize-allocation allocation))
            (is-valid-allocation (validate-allocation-ratio sanitized-allocation))
        )
        (asserts! (not (is-eq colonist governor)) ERR-INVALID-COLONIST)
        (asserts! (not (get protocol-activated colony-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! is-valid-allocation ERR-ZERO-ALLOCATION)
        (asserts! (validate-resource-type resource) ERR-INVALID-RESOURCE-TYPE)
        (asserts! (validate-mission-log log) ERR-INVALID-MISSION-LOG)
        (asserts! (<= (- (+ (get total-allocations colony-data) sanitized-allocation) current-allocation) MAX-ALLOCATION-RATIO) ERR-INVALID-ALLOCATION-RATIO)
        
        ;; Update total allocations in colony
        (map-set stellaris-colonies
            governor
            (merge colony-data { 
                total-allocations: (- (+ (get total-allocations colony-data) sanitized-allocation) current-allocation), 
                last-protocol-check: block-height
            })
        )
        
        ;; Set colonist data
        (ok (map-set stellaris-colonists
            { colony-governor: governor, colonist: colonist }
            {
                resource-allocation: sanitized-allocation,
                resource-type: resource,
                mission-log: log
            }
        ))
    )
)

;; Submit earth contact report with enhanced rotation validation
(define-public (submit-earth-report (optional-rotation (optional uint)))
    (let
        (
            (governor tx-sender)
            (current-time block-height)
            (raw-rotation (match optional-rotation
                rotation rotation
                (var-get minimum-mission-rotation)
            ))
            (sanitized-rotation (sanitize-mission raw-rotation))
        )
        (asserts! (validate-mission-duration sanitized-rotation) ERR-INVALID-MISSION-DURATION)
        
        (ok (map-set stellaris-governor-metrics
            governor
            {
                last-earth-contact: current-time,
                mission-rotation: sanitized-rotation
            }
        ))
    )
)

;; Execute Stellaris succession protocol
(define-public (execute-succession-protocol (colony-governor principal))
    (let
        (
            (commander tx-sender)
            (colony-data (unwrap! (map-get? stellaris-colonies colony-governor) ERR-COLONY-NOT-FOUND))
            (metrics-data (unwrap! (map-get? stellaris-governor-metrics colony-governor) ERR-COLONY-NOT-FOUND))
        )
        (asserts! (is-eq commander (get mission-commander colony-data)) ERR-ACCESS-DENIED)
        (asserts! (get active colony-data) ERR-ACCESS-DENIED)
        (asserts! (not (get protocol-activated colony-data)) ERR-PROTOCOL-ACTIVATED)
        (asserts! (> block-height (+ (get last-earth-contact metrics-data) (get mission-rotation metrics-data))) ERR-ACCESS-DENIED)
        (asserts! (> (get total-allocations colony-data) u0) ERR-INVALID-COLONIST)
        
        (ok (map-set stellaris-colonies
            colony-governor
            (merge colony-data { 
                protocol-activated: true,
                active: false,
                last-protocol-check: block-height
            })
        ))
    )
)

;; Deactivate colony from Stellaris network
(define-public (deactivate-colony)
    (let
        (
            (governor tx-sender)
            (colony-data (unwrap! (map-get? stellaris-colonies governor) ERR-COLONY-NOT-FOUND))
        )
        (asserts! (not (get protocol-activated colony-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set stellaris-colonies
            governor
            (merge colony-data { 
                active: false,
                last-protocol-check: block-height
            })
        ))
    )
)

;; Update mission commander in Stellaris system
(define-public (update-mission-commander (new-commander principal))
    (let
        (
            (governor tx-sender)
            (colony-data (unwrap! (map-get? stellaris-colonies governor) ERR-COLONY-NOT-FOUND))
        )
        (asserts! (not (is-eq new-commander governor)) ERR-INVALID-COMMANDER)
        (asserts! (not (get protocol-activated colony-data)) ERR-PROTOCOL-ACTIVATED)
        (ok (map-set stellaris-colonies
            governor
            (merge colony-data { 
                mission-commander: new-commander,
                last-protocol-check: block-height
            })
        ))
    )
)

;; Read-only functions - Stellaris data access

;; Get colony details from Stellaris registry
(define-read-only (get-colony (governor principal))
    (map-get? stellaris-colonies governor)
)

;; Get colonist details from Stellaris system
(define-read-only (get-colonist (colony-governor principal) (colonist principal))
    (map-get? stellaris-colonists { colony-governor: colony-governor, colonist: colonist })
)

;; Check if colony is active in Stellaris network
(define-read-only (is-colony-active (governor principal))
    (match (map-get? stellaris-colonies governor)
        colony-data (and (get active colony-data) (not (get protocol-activated colony-data)))
        false
    )
)

;; Get governor metrics from Stellaris monitoring
(define-read-only (get-governor-metrics (governor principal))
    (map-get? stellaris-governor-metrics governor)
)

;; Get valid resource types supported by Stellaris
(define-read-only (get-valid-resource-types)
    VALID-RESOURCE-TYPES
)

;; Calculate time since last earth contact
(define-private (time-since-last-earth-contact (governor principal))
    (match (map-get? stellaris-governor-metrics governor)
        metrics-data (- block-height  (get last-earth-contact metrics-data))
        u0
    )
)