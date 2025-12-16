(fn get-lines [input-path]
  (icollect [line (io.lines input-path :l)]
    line))

(fn get-indicator-as-integer [line]
  (let [bracket-idx (string.find line "%]")
        indicator (string.sub line 2 (- bracket-idx 1))
        digits (icollect [char (string.gmatch indicator ".")]
                 (if (= char ".") :0 :1))
        number (table.concat digits)]
    (tonumber number 2)))

(fn get-button-as-integer [numbers indicator-length]
  (var digits [])
  (for [idx 1 indicator-length]
    (tset digits idx :0))
  (each [number (string.gmatch numbers "[^,]+")]
    (let [idx (+ (tonumber number) 1)]
      (tset digits idx :1)))
  (tonumber (table.concat digits) 2))

(fn get-buttons-as-integers [line]
  (let [bracket-idx (string.find line "%]")
        indicator-length (- bracket-idx 2)]
    (icollect [numbers (string.gmatch line "%(([,0-9]+)%)")]
      (get-button-as-integer numbers indicator-length))))

;; HACK: For a given set of button presses, there are indicator patterns that
;; cannot be reached. For example, consider the indicator [.#.#.]. If the
;; allowed button presses are (0), (0,2) and (2,4), then this problem has no
;; solution, since we cannot turn machines 1 and 3 on. As a result, there is no
;; guarantee that my recursive function (see below) will always reach the base
;; case and stop. To avoid this issue, I'm using the following function. It
;; computes the minimum value in a table. But it does so in a way that
;; introduces a stop condition for the recursion. The value of the recursion
;; for the unsolvable cases will increase until it hits `upper-bound', and then
;; this number is yielded as the result. Probably, there is a better way to
;; solve this problem, but my hacky approach works.

(fn min-value [vals upper-bound]
  (let [upper-bound (or upper-bound math.maxinteger)]
    (accumulate [acc (- upper-bound 1) _ val (ipairs vals)]
      (math.min acc val))))

(fn min-button-presses [indicator buttons upper-bound]
  ;; to avoid cycles
  (var computing {})
  (var memo {})

  (fn dp [x]
    (if (= 0 x)
        0
        (= (type (. memo x)) :number)
        (. memo x)
        (do
          (tset computing x true)
          (let [ys (icollect [_ b (ipairs buttons)]
                     (let [new-x (bxor b x)]
                       (when (not (. computing new-x))
                         (dp new-x))))
                res (+ 1 (min-value ys upper-bound))]
            (tset memo x res)
            (tset computing x false)
            res))))

  (dp indicator))

(fn total-button-presses [input-path upper-bound]
  (let [lines (get-lines input-path)
        presses (icollect [_ line (ipairs lines)]
                  (let [indicator (get-indicator-as-integer line)
                        buttons (get-buttons-as-integers line)]
                    (min-button-presses indicator buttons upper-bound)))]
    (accumulate [acc 0 _ p (ipairs presses)]
      (+ acc p))))

(let [input-path (. arg 1)
      upper-bound 50
      answer (total-button-presses input-path upper-bound)]
  (print (string.format "Total button presses: %d" answer)))
