# Synthetic IRT responses

Run only the preparation for the example you want. Both generate 1,200 independent response patterns on ten items, with one standard-normal trait and conditional independence. The inputs to `simdata()` use the slope–intercept metric. [mirt simulation reference](https://philchalmers.github.io/mirt/docs/reference/simdata.html).

## Binary responses

Create `binary_items` for the [binary fit](models.md#binary-responses). The generating slopes and difficulties vary by item.

```r
set.seed(72101)
slope <- seq(0.8, 1.7, length.out = 10)
difficulty <- seq(-1.5, 1.5, length.out = 10)
binary_items <- mirt::simdata(
  slope,
  -slope * difficulty,
  1200,
  itemtype = "2PL"
)
```

## Ordered responses

Create `ordered_items` for the [ordered fit](models.md#ordered-responses). Each item has four categories (0–3) with three cumulative thresholds.

```r
set.seed(72102)
slope <- seq(0.8, 1.7, length.out = 10)
shift <- seq(-0.7, 0.7, length.out = 10)
thresholds <- cbind(shift - 1.4, shift, shift + 1.4)
ordered_items <- mirt::simdata(
  slope,
  -slope * thresholds,
  1200,
  itemtype = "graded"
)
```
