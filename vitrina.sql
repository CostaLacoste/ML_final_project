WITH bookings_ranked AS (
    SELECT
        b.*,
        ROW_NUMBER() OVER (
            PARTITION BY b.booking_id
            ORDER BY b.rowid DESC
        ) AS duplicate_rank
    FROM bookings AS b
),
bookings_deduplicated AS (
    SELECT
        booking_id,
        listing_id,
        checkin_dt,
        checkout_dt,
        nights,
        total_eur,
        is_cancelled
    FROM bookings_ranked
    WHERE duplicate_rank = 1
),
joined AS (
    SELECT
        b.booking_id,
        b.listing_id,
        b.checkin_dt,
        b.checkout_dt,
        b.nights,
        b.total_eur,
        b.is_cancelled,
        l.neighborhood,
        l.room_type,
        l.has_ac,
        l.base_price_eur,
        l.superhost
    FROM bookings_deduplicated AS b
    INNER JOIN listings AS l
        ON b.listing_id = l.listing_id
)
SELECT
    joined.*,
    ROW_NUMBER() OVER (
        PARTITION BY listing_id
        ORDER BY checkin_dt, booking_id
    ) AS booking_sequence,
    COUNT(*) OVER (
        PARTITION BY listing_id
    ) AS bookings_per_listing,
    SUM(total_eur) OVER (
        PARTITION BY listing_id
        ORDER BY checkin_dt, booking_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS cumulative_revenue_eur
FROM joined
ORDER BY checkin_dt, booking_id;
