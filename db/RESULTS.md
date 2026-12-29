# SQL analysis results

Simulated data: these figures do not describe real trains.

## Q1. Which train types run latest?

| type | arrivals | avg_delay | late_over_15_pct |
| --- | --- | --- | --- |
| Superfast | 15360 | 12.5 | 37.5 |
| Express | 8160 | 11.0 | 31.9 |
| Rajdhani | 3168 | 8.8 | 25.5 |
| Passenger | 1920 | 6.7 | 16.1 |

## Q2. Which sections add the most delay?

| from_station | to_station | arrivals | added_delay |
| --- | --- | --- | --- |
| CSMT | BVI | 288 | 6.3 |
| SA | ED | 384 | 6.1 |
| MLDT | NFK | 288 | 5.8 |
| AND | ND | 288 | 5.3 |
| AII | KSG | 192 | 5.0 |
| JNU | ZBD | 384 | 4.9 |
| ASN | DGR | 384 | 4.6 |
| BBS | KUR | 384 | 4.4 |
| GCT | AMH | 384 | 4.4 |
| BRC | AND | 288 | 4.3 |

## Q3. Does congestion add delay? Split arrivals into four equal groups.

| quartile | arrivals | avg_congestion | added_delay |
| --- | --- | --- | --- |
| 1 | 7152 | 0.3 | -1.52 |
| 2 | 7152 | 0.5 | 0.44 |
| 3 | 7152 | 0.65 | 2.02 |
| 4 | 7152 | 0.85 | 4.27 |

## Q4. How do weather and speed restrictions combine?

| weather_flag | speed_restriction | arrivals | added_delay |
| --- | --- | --- | --- |
| rain | yes | 1305 | 11.26 |
| clear | yes | 3268 | 5.29 |
| rain | no | 5889 | 4.11 |
| clear | no | 18146 | -1.05 |

## Q5. Which train of each type arrives latest at its final station?

| type | train_no | name | avg_final_delay |
| --- | --- | --- | --- |
| Superfast | 12007 | MAS-MYS Shatabdi | 24.7 |
| Express | 14673 | Shaheed Express | 18.8 |
| Passenger | 54331 | Varanasi Passenger | 14.6 |
| Rajdhani | 12289 | Nagpur Duronto | 14.3 |

## Q6. How does average delay change month to month?

| month | days | avg_delay | change_from_prev |
| --- | --- | --- | --- |
| 5 | 31 | 3.8 |  |
| 6 | 30 | 14.9 | 11.1 |
| 7 | 31 | 14.9 | 0.0 |
| 8 | 4 | 14.4 | -0.5 |

## Q7. How often do trains 20+ minutes late at mid-route finish within 15 minutes?

| type | late_at_midpoint | recovered | recovered_pct |
| --- | --- | --- | --- |
| Passenger | 33 | 21 | 63.6 |
| Rajdhani | 48 | 16 | 33.3 |
| Express | 207 | 65 | 31.4 |
| Superfast | 391 | 69 | 17.6 |

## Q8. Data check: does distance always increase along a route?

No rows.
