# Analysis Summary

## Reconciliation

- Order header file: 560 rows including 60 blank records; 500 usable unique orders.
- Order details: 1,500 rows; all 1,500 match a valid order header.
- Sales target file: 36 rows (12 months × 3 categories).
- Sales: ₹431,502; profit: ₹23,955; margin: 5.55%; quantity: 5,615.
- Total target: ₹435,900; sales / target: 98.99%; target met in 16 of 36 month/category combinations.

## Category performance

| Category | Sales | Profit | Margin |
|---|---:|---:|---:|
| Clothing | ₹139,054 | ₹11,163 | 8.03% |
| Electronics | ₹165,267 | ₹10,494 | 6.35% |
| Furniture | ₹127,181 | ₹2,298 | 1.81% |

## Lowest margin sub-categories

| Sub-category | Sales | Profit | Margin |
|---|---:|---:|---:|
| Tables | ₹22,614 | −₹4,011 | −17.74% |
| Electronic Games | ₹39,168 | −₹1,236 | −3.16% |
| Saree | ₹53,511 | ₹352 | 0.66% |

Six months (April–September 2018) recorded losses in the line-level profit totals. The dataset only covers one year, so this does not establish a recurring seasonal pattern.

## Recommendation

Prioritize a margin-recovery review for Tables, then Electronic Games. Inspect price and promotion choices, test changes in a limited period, and monitor both profit and unit sales. Review monthly category target pacing because the total was close to plan while fewer than half of category-month targets were met.

The recommendation is bounded by the source: there are no unit-cost or discount fields, and customer names are not stable customer identifiers.
