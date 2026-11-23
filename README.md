# Raise, Shrink or Hold? Price vs Volume at HUL and Britannia

When costs rise, an FMCG company can raise prices, shrink the pack or hold. This project uses 18 quarters of reported results (Q1 FY23 to Q2 FY27, Apr 2022 to Sep 2026) from Hindustan Unilever and Britannia to ask what happened to volume when each company pushed prices up.

## Method
**Price/mix gap = sales growth minus volume growth (year-on-year).** It estimates how much of growth came from higher prices or richer mix instead of selling more. Companies do not report this number; it is my own estimate from reported figures.

## Findings
| Company | Quarters with gap of 6 pp or more | Avg volume growth | Other quarters | Avg volume growth |
|---|---|---|---|---|
| Britannia | 8 | about 1.0% | 10 | about 6.7% |
| HUL | 5 | 5.2% | 13 | about 2.8% |

- Britannia lost volume in both price-hike cycles (FY23, and Q4 FY25 to Q2 FY26). When it cut prices in FY24 and FY25, volume grew 5% to 8%.
- HUL showed no such penalty: volume held at 4% to 6% through FY23's 7 to 13 point gaps.
- Plain year-on-year numbers mislead after the September 2025 GST change, which depressed Q2 FY26. **Two-year volume growth** (this quarter plus the same quarter last year) removes most of that base effect.

## What's in this repo
| Path | What it is |
|---|---|
| `data/hul_britannia_quarterly.csv` | 36 company-quarters, each with a source link and a verification note |
| `sql/01_schema_and_load.sql` | PostgreSQL table, quarter-ordering view, CSV load instructions |
| `sql/02_analysis.sql` | Sanity checks, high-gap vs low-gap split, correlation, two-year growth with `LAG`, Britannia's price cycles, a history-lookup simulator and a break-even volume calculation |
| `docs/BA_Document_Price_vs_Volume.docx` | Business analysis document: problem statement, stakeholders, KPIs, requirements and an Agile plan |

The SQL was tested on PostgreSQL 16 and reproduces the table above.

## Limits (read before quoting a number)
- 18 quarters for 2 companies: patterns are directional, not a measured elasticity.
- The 6 pp line was chosen after looking at the data. Treat it as a hypothesis to test on new data.
- Many Britannia volume figures come from press reports and analyst notes, and some are approximate where the company said only "low-single-digit" or "mid-single-digit". 7 of 18 Britannia rows are flagged `verify` in the data.
- Input costs, GST, weather and demand recovery moved at the same time as prices, so this shows association, not causation.

## Author
Vartika Yadav | [LinkedIn](https://www.linkedin.com/in/vartika-yadav-b39a23314) | [Portfolio](https://tortootech.github.io/vartika/)
