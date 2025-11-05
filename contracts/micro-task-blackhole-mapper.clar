;; Micro-Task-Blackhole-Mapper Contract
;; Maps entry points where small tasks gravitationally collapse entire afternoons

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-duration (err u103))
(define-constant err-task-not-started (err u104))
(define-constant err-task-already-completed (err u105))
(define-constant err-unauthorized (err u106))

;; Threshold for identifying blackhole tasks (in minutes)
(define-constant blackhole-threshold u120) ;; 2 hours

;; Data Variables
(define-data-var task-counter uint u0)
(define-data-var total-tasks-logged uint u0)
(define-data-var total-blackholes-identified uint u0)

;; Data Maps

;; Store task information
(define-map tasks
  { task-id: uint }
  {
    owner: principal,
    task-name: (string-ascii 100),
    start-time: uint,
    end-time: (optional uint),
    expected-duration: uint,
    actual-duration: (optional uint),
    is-blackhole: bool,
    status: (string-ascii 20),
    category: (string-ascii 50)
  }
)

;; Store user statistics
(define-map user-stats
  { user: principal }
  {
    total-tasks: uint,
    completed-tasks: uint,
    blackhole-count: uint,
    total-time-spent: uint,
    average-deviation: uint,
    productivity-score: uint
  }
)

;; Store user's active tasks
(define-map user-active-tasks
  { user: principal }
  { active-task-ids: (list 20 uint) }
)

;; Store blackhole patterns
(define-map blackhole-patterns
  { pattern-id: uint }
  {
    task-name: (string-ascii 100),
    occurrence-count: uint,
    average-overrun: uint,
    category: (string-ascii 50)
  }
)

;; Private Functions

(define-private (calculate-duration (start uint) (end uint))
  (if (> end start)
    (- end start)
    u0
  )
)

(define-private (is-blackhole-task (expected uint) (actual uint))
  (>= actual (+ expected blackhole-threshold))
)

(define-private (update-productivity-score (user principal) (blackhole-count uint) (total-tasks uint))
  (if (> total-tasks u0)
    (let ((score (/ (* (- total-tasks blackhole-count) u100) total-tasks)))
      score
    )
    u100
  )
)

;; Public Functions

;; Log the start of a task
(define-public (log-task-start (task-name (string-ascii 100)) (expected-duration uint) (category (string-ascii 50)))
  (let
    (
      (new-task-id (+ (var-get task-counter) u1))
      (current-time stacks-block-height)
    )
    (begin
      ;; Create new task
      (map-set tasks
        { task-id: new-task-id }
        {
          owner: tx-sender,
          task-name: task-name,
          start-time: current-time,
          end-time: none,
          expected-duration: expected-duration,
          actual-duration: none,
          is-blackhole: false,
          status: "active",
          category: category
        }
      )
      
      ;; Update counter
      (var-set task-counter new-task-id)
      (var-set total-tasks-logged (+ (var-get total-tasks-logged) u1))
      
      ;; Initialize or update user stats
      (match (map-get? user-stats { user: tx-sender })
        existing-stats
          (map-set user-stats
            { user: tx-sender }
            (merge existing-stats { total-tasks: (+ (get total-tasks existing-stats) u1) })
          )
        (map-set user-stats
          { user: tx-sender }
          {
            total-tasks: u1,
            completed-tasks: u0,
            blackhole-count: u0,
            total-time-spent: u0,
            average-deviation: u0,
            productivity-score: u100
          }
        )
      )
      
      (ok new-task-id)
    )
  )
)

;; Log the end of a task
(define-public (log-task-end (task-id uint))
  (let
    (
      (task (unwrap! (map-get? tasks { task-id: task-id }) err-not-found))
      (current-time stacks-block-height)
    )
    (begin
      ;; Verify ownership
      (asserts! (is-eq (get owner task) tx-sender) err-unauthorized)
      
      ;; Verify task is active
      (asserts! (is-eq (get status task) "active") err-task-already-completed)
      
      (let
        (
          (duration (calculate-duration (get start-time task) current-time))
          (is-blackhole (is-blackhole-task (get expected-duration task) duration))
        )
        (begin
          ;; Update task
          (map-set tasks
            { task-id: task-id }
            (merge task {
              end-time: (some current-time),
              actual-duration: (some duration),
              is-blackhole: is-blackhole,
              status: "completed"
            })
          )
          
          ;; Update user stats
          (match (map-get? user-stats { user: tx-sender })
            existing-stats
              (let
                (
                  (new-completed (+ (get completed-tasks existing-stats) u1))
                  (new-blackhole-count (if is-blackhole (+ (get blackhole-count existing-stats) u1) (get blackhole-count existing-stats)))
                  (new-time-spent (+ (get total-time-spent existing-stats) duration))
                  (new-score (update-productivity-score tx-sender new-blackhole-count new-completed))
                )
                (map-set user-stats
                  { user: tx-sender }
                  (merge existing-stats {
                    completed-tasks: new-completed,
                    blackhole-count: new-blackhole-count,
                    total-time-spent: new-time-spent,
                    productivity-score: new-score
                  })
                )
              )
            true
          )
          
          ;; Update global blackhole counter
          (if is-blackhole
            (var-set total-blackholes-identified (+ (var-get total-blackholes-identified) u1))
            true
          )
          
          (ok { task-id: task-id, duration: duration, is-blackhole: is-blackhole })
        )
      )
    )
  )
)

;; Get task details
(define-read-only (get-task (task-id uint))
  (ok (map-get? tasks { task-id: task-id }))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats { user: user }))
)

;; Check if a task is a blackhole
(define-read-only (check-blackhole-status (task-id uint))
  (match (map-get? tasks { task-id: task-id })
    task (ok (get is-blackhole task))
    err-not-found
  )
)

;; Get task duration
(define-read-only (get-task-duration (task-id uint))
  (match (map-get? tasks { task-id: task-id })
    task
      (match (get actual-duration task)
        duration (ok duration)
        err-task-not-started
      )
    err-not-found
  )
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-tasks: (var-get total-tasks-logged),
    total-blackholes: (var-get total-blackholes-identified),
    current-task-id: (var-get task-counter)
  })
)

;; Calculate productivity score for user
(define-read-only (calculate-user-productivity (user principal))
  (match (map-get? user-stats { user: user })
    stats (ok (get productivity-score stats))
    err-not-found
  )
)

;; Identify top blackhole tasks
(define-read-only (get-user-blackhole-count (user principal))
  (match (map-get? user-stats { user: user })
    stats (ok (get blackhole-count stats))
    (ok u0)
  )
)

;; Get average time spent per task
(define-read-only (get-average-task-time (user principal))
  (match (map-get? user-stats { user: user })
    stats
      (if (> (get completed-tasks stats) u0)
        (ok (/ (get total-time-spent stats) (get completed-tasks stats)))
        (ok u0)
      )
    err-not-found
  )
)

;; title: micro-task-blackhole-mapper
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

