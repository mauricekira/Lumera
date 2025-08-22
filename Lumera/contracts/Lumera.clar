;; Lumera
;; A decentralized movie production platform with scene-based releases and community-driven approval

;; Constants (film industry themed)
(define-constant EXECUTIVE_PRODUCER tx-sender)
(define-constant MIN_AUDIENCE_INVESTMENT u400)
(define-constant SCREENING_PERIOD u1200) ;; ~12.5 days in blocks
(define-constant AUDIENCE_APPROVAL u680) ;; 68.0% represented as 680/1000
(define-constant MAX_FILM_BUDGET u900000000)
(define-constant MIN_TITLE_LENGTH u8)
(define-constant MIN_SCREENPLAY_LENGTH u20)

;; Error codes (film industry semantics)
(define-constant ERR_DIRECTOR_ONLY (err u800))
(define-constant ERR_INVALID_SCREENPLAY (err u801))
(define-constant ERR_DUPLICATE_INVESTMENT (err u802))
(define-constant ERR_INSUFFICIENT_INVESTMENT (err u803))
(define-constant ERR_SCREENING_CLOSED (err u804))
(define-constant ERR_SCENE_INVALID (err u805))
(define-constant ERR_SCREENPLAY_NOT_GREENLIT (err u806))
(define-constant ERR_INVALID_BUDGET (err u807))
(define-constant ERR_INVALID_SCENE_COUNT (err u808))
(define-constant ERR_INVALID_TITLE (err u809))
(define-constant ERR_INVALID_SCREENPLAY_LENGTH (err u810))

;; Data Maps and Variables
(define-map LumeraFilms
    { film-id: uint }
    {
        director: principal,
        film-title: (string-ascii 100),
        genre-screenplay: (string-ascii 500),
        total-budget: uint,
        scene-count: uint,
        current-scene: uint,
        screening-burn-block: uint,
        screening-deadline: uint,
        status: (string-ascii 20),
        total-applauded: uint,
        total-booed: uint,
        total-audience-weight: uint
    }
)

(define-map LumeraScenes
    { film-id: uint, scene-id: uint }
    {
        scene-budget: uint,
        scene-script: (string-ascii 200),
        status: (string-ascii 20),
        footage-link: (optional (string-ascii 200))
    }
)

(define-map LumeraInvestments
    { film-id: uint, audience: principal }
    {
        investment-amount: uint,
        applauds-film: bool,
        committed-amount: uint
    }
)

(define-map LumeraAudience
    { audience: principal }
    { total-committed: uint }
)

(define-data-var lumera-film-counter uint u0)

;; Helper function to get current burn block height
(define-private (current-height)
    burn-block-height
)

;; Private functions
(define-private (is-executive-producer)
    (is-eq tx-sender EXECUTIVE_PRODUCER)
)

(define-private (influence-weight-from-investment (investment-amount uint))
    ;; Direct-proportional voting weight (can evolve later)
    investment-amount
)

(define-private (is-valid-film-id (film-id uint))
    (and (> film-id u0) (<= film-id (var-get lumera-film-counter)))
)

(define-private (is-valid-scene-id (scene-id uint) (scene-count uint))
    (< scene-id scene-count)
)

(define-private (is-valid-budget (amount uint))
    (and (> amount u0) (<= amount MAX_FILM_BUDGET))
)

(define-private (valid-title (title (string-ascii 100)))
    (>= (len title) MIN_TITLE_LENGTH)
)

(define-private (valid-screenplay (screenplay (string-ascii 500)))
    (>= (len screenplay) MIN_SCREENPLAY_LENGTH)
)

(define-private (validate-applause (applauds bool))
    (if applauds true false)
)

(define-private (accumulate-audience (applauds bool) (weight uint) (film-snapshot (tuple (total-applauded uint) (total-booed uint) (total-audience-weight uint))))
    (let (
        (safe-applause (validate-applause applauds))
        (applauded (get total-applauded film-snapshot))
        (booed (get total-booed film-snapshot))
        (total-weight (get total-audience-weight film-snapshot))
    )
        {
            total-applauded: (if safe-applause (+ applauded weight) applauded),
            total-booed: (if safe-applause booed (+ booed weight)),
            total-audience-weight: (+ total-weight weight)
        }
    )
)

(define-private (merge-film-tallies (film {
        director: principal,
        film-title: (string-ascii 100),
        genre-screenplay: (string-ascii 500),
        total-budget: uint,
        scene-count: uint,
        current-scene: uint,
        screening-burn-block: uint,
        screening-deadline: uint,
        status: (string-ascii 20),
        total-applauded: uint,
        total-booed: uint,
        total-audience-weight: uint
    })
    (updates {
        total-applauded: uint,
        total-booed: uint,
        total-audience-weight: uint
    }))
    (merge film
        {
            total-applauded: (get total-applauded updates),
            total-booed: (get total-booed updates),
            total-audience-weight: (get total-audience-weight updates)
        }
    )
)

;; Public entrypoints

(define-public (submit-film-treatment (film-title (string-ascii 100))
                                      (genre-screenplay (string-ascii 500))
                                      (total-budget uint)
                                      (scene-count uint))
    (begin
        (asserts! (valid-title film-title) ERR_INVALID_TITLE)
        (asserts! (valid-screenplay genre-screenplay) ERR_INVALID_SCREENPLAY_LENGTH)
        (asserts! (is-valid-budget total-budget) ERR_INVALID_BUDGET)
        (asserts! (and (> scene-count u0) (<= scene-count u12)) ERR_INVALID_SCENE_COUNT)

        (let (
              (new-id (+ (var-get lumera-film-counter) u1))
              (height (current-height))
        )
            (map-set LumeraFilms
                { film-id: new-id }
                {
                    director: tx-sender,
                    film-title: film-title,
                    genre-screenplay: genre-screenplay,
                    total-budget: total-budget,
                    scene-count: scene-count,
                    current-scene: u0,
                    screening-burn-block: height,
                    screening-deadline: (+ height SCREENING_PERIOD),
                    status: "SCREENING",
                    total-applauded: u0,
                    total-booed: u0,
                    total-audience-weight: u0
                }
            )
            (var-set lumera-film-counter new-id)
            (ok new-id)
        )
    )
)

(define-public (shoot-scene (film-id uint)
                            (scene-id uint)
                            (scene-budget uint)
                            (scene-script (string-ascii 200)))
    (begin
        (asserts! (>= (len scene-script) MIN_SCREENPLAY_LENGTH) ERR_INVALID_SCREENPLAY_LENGTH)
        (let ((film (unwrap! (map-get? LumeraFilms {film-id: film-id}) ERR_INVALID_SCREENPLAY)))
            (asserts! (is-valid-film-id film-id) ERR_INVALID_SCREENPLAY)
            (asserts! (is-valid-budget scene-budget) ERR_INVALID_BUDGET)
            (asserts! (is-valid-scene-id scene-id (get scene-count film)) ERR_SCENE_INVALID)
            (asserts! (is-eq (get director film) tx-sender) ERR_DIRECTOR_ONLY)

            (map-set LumeraScenes
                { film-id: film-id, scene-id: scene-id }
                {
                    scene-budget: scene-budget,
                    scene-script: scene-script,
                    status: "FILMING",
                    footage-link: none
                }
            )
            (ok true)
        )
    )
)

(define-public (cast-audience-review (film-id uint) (applaud bool) (investment-amount uint))
    (let (
        (film (unwrap! (map-get? LumeraFilms {film-id: film-id}) ERR_INVALID_SCREENPLAY))
        (height (current-height))
        (weight (influence-weight-from-investment investment-amount))
        (applause (validate-applause applaud))
    )
        (asserts! (is-valid-film-id film-id) ERR_INVALID_SCREENPLAY)
        (asserts! (>= investment-amount MIN_AUDIENCE_INVESTMENT) ERR_INSUFFICIENT_INVESTMENT)
        (asserts! (<= height (get screening-deadline film)) ERR_SCREENING_CLOSED)
        (asserts! (is-none (map-get? LumeraInvestments {film-id: film-id, audience: tx-sender})) ERR_DUPLICATE_INVESTMENT)

        (try! (stx-transfer? investment-amount tx-sender (as-contract tx-sender)))

        (map-set LumeraInvestments
            {film-id: film-id, audience: tx-sender}
            {
                investment-amount: investment-amount,
                applauds-film: applause,
                committed-amount: investment-amount
            }
        )

        (let (
            (tallies (accumulate-audience
                applause
                weight
                {
                    total-applauded: (get total-applauded film),
                    total-booed: (get total-booed film),
                    total-audience-weight: (get total-audience-weight film)
                }
            ))
        )
            (map-set LumeraFilms
                {film-id: film-id}
                (merge-film-tallies film tallies)
            )
            (ok true)
        )
    )
)

(define-public (upload-scene-footage (film-id uint) (scene-id uint) (footage (string-ascii 200)))
    (let (
        (film (unwrap! (map-get? LumeraFilms {film-id: film-id}) ERR_INVALID_SCREENPLAY))
        (scene (unwrap! (map-get? LumeraScenes {film-id: film-id, scene-id: scene-id}) ERR_SCENE_INVALID))
    )
        (asserts! (is-valid-film-id film-id) ERR_INVALID_SCREENPLAY)
        (asserts! (is-valid-scene-id scene-id (get scene-count film)) ERR_SCENE_INVALID)
        (asserts! (is-eq (get director film) tx-sender) ERR_DIRECTOR_ONLY)
        (asserts! (is-eq scene-id (get current-scene film)) ERR_SCENE_INVALID)

        (map-set LumeraScenes
            {film-id: film-id, scene-id: scene-id}
            (merge scene
                {
                    status: "EDITING",
                    footage-link: (some footage)
                }
            )
        )
        (ok true)
    )
)

(define-public (release-scene-payment (film-id uint) (scene-id uint))
    (let (
        (film (unwrap! (map-get? LumeraFilms {film-id: film-id}) ERR_INVALID_SCREENPLAY))
        (scene (unwrap! (map-get? LumeraScenes {film-id: film-id, scene-id: scene-id}) ERR_SCENE_INVALID))
    )
        (asserts! (is-valid-film-id film-id) ERR_INVALID_SCREENPLAY)
        (asserts! (is-valid-scene-id scene-id (get scene-count film)) ERR_SCENE_INVALID)
        (asserts! (is-executive-producer) ERR_DIRECTOR_ONLY)

        (try! (as-contract (stx-transfer? (get scene-budget scene) tx-sender (get director film))))

        (map-set LumeraScenes
            {film-id: film-id, scene-id: scene-id}
            (merge scene {status: "PREMIERED"})
        )

        (map-set LumeraFilms
            {film-id: film-id}
            (merge film
                {
                    current-scene: (+ scene-id u1),
                    status: (if (>= (+ scene-id u1) (get scene-count film))
                        "BLOCKBUSTER"
                        "PRODUCTION"
                    )
                }
            )
        )
        (ok true)
    )
)

;; Read-only view functions
(define-read-only (get-lumera-film (film-id uint))
    (map-get? LumeraFilms {film-id: film-id})
)

(define-read-only (get-lumera-scene (film-id uint) (scene-id uint))
    (map-get? LumeraScenes {film-id: film-id, scene-id: scene-id})
)

(define-read-only (get-lumera-investment (film-id uint) (audience principal))
    (map-get? LumeraInvestments {film-id: film-id, audience: audience})
)

(define-read-only (get-greenlight-decision (film-id uint))
    (let ((film (unwrap! (map-get? LumeraFilms {film-id: film-id}) ERR_INVALID_SCREENPLAY))
          (height (current-height)))
        (asserts! (is-valid-film-id film-id) ERR_INVALID_SCREENPLAY)
        (if (>= height (get screening-deadline film))
            (let (
                (total-weight (get total-audience-weight film))
                (applauded (get total-applauded film))
            )
                (if (and
                    (> total-weight u0)
                    (>= (* applauded u1000) (* total-weight AUDIENCE_APPROVAL))
                )
                    (ok "GREENLIT")
                    (ok "SHELVED")
                )
            )
            (ok "SCREENING_ACTIVE")
        )
    )
)

(define-read-only (get-lumera-film-counter)
    (var-get lumera-film-counter)
)

(define-read-only (get-lumera-audience-profile (audience principal))
    (default-to { total-committed: u0 } (map-get? LumeraAudience { audience: audience }))
)

;; Platform statistics and analytics
(define-read-only (get-platform-stats)
    {
        total-films: (var-get lumera-film-counter),
        screening-period-blocks: SCREENING_PERIOD,
        min-investment: MIN_AUDIENCE_INVESTMENT,
        approval-threshold: AUDIENCE_APPROVAL,
        max-budget: MAX_FILM_BUDGET
    }
)
