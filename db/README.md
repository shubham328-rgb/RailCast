# RailCast database

| File | Purpose |
|---|---|
| `schema.sql` | Postgres tables, access rules and indexes |
| `seed.py` | Loads the data into Supabase |
| `analysis.sql` | Eight analysis queries on `trains`, `stations` and `runs` |
| `run_analysis.py` | Runs the queries locally, with no Supabase account |
| `RESULTS.md` | Output of every query |

Run locally from the repository root:

```bash
python3 db/run_analysis.py
```

Or paste any query from `analysis.sql` into the Supabase SQL Editor.

## Findings (simulated data)

- **Congestion:** the most congested quarter of arrivals added 4.27 minutes per stop; the least congested recovered 1.52.
- **Weather and speed restrictions:** together they added 11.26 minutes per stop. With neither, trains recovered 1.05.
- **Recovery:** of trains 20+ minutes late at mid-route, 63.6% of Passenger and 17.6% of Superfast journeys finished within 15 minutes. Only 33 Passenger journeys qualified.
- **Trend:** average delay rose from 3.8 minutes in May to 14.9 in June, when the simulated monsoon starts.

The runs are simulated, so these findings reflect rules in `data/generate.js`, not real trains.

## Data issue found and fixed

Query 8 originally returned four trains (12007, 12295, 16022, 22625). Their route listed Salem, which is not on the Chennai–Bengaluru line, so distance fell from 335 km to 290 km. Salem was replaced with Kuppam (256 km), then the data was regenerated and the model retrained. Query 8 now returns no rows, and `data/generate.js` stops if a route's distances do not increase.
