CREATE SCHEMA IF NOT EXISTS railway;
CREATE TABLE IF NOT EXISTS railway.stg_railway_csv (
    transaction_id text,
    date_of_purchase text,
    time_of_purchase text,
    purchase_type text,
    payment_method text,
    railcard text,
    ticket_class text,
    ticket_type  text,
    price text,
    departure_station text,
    arrival_destination text,
    date_of_journey text,
    departure_time text,
    arrival_time text,
    actual_arrival_time text,
    journey_status text,
    reason_for_delay text,
    refund_request text
);

CREATE TABLE IF NOT EXISTS railway.stations (
    station_name text PRIMARY KEY CHECK (btrim(station_name) <> '')
);
CREATE TABLE IF NOT EXISTS railway.purchase_types (
    purchase_type text PRIMARY KEY CHECK (btrim(purchase_type) <> '')
);
CREATE TABLE IF NOT EXISTS railway.payment_methods (
    payment_method text PRIMARY KEY CHECK (btrim(payment_method) <> '')
);
CREATE TABLE IF NOT EXISTS railway.railcards (
    railcard text PRIMARY KEY CHECK (btrim(railcard) <> '')
);
CREATE TABLE IF NOT EXISTS railway.ticket_classes (
    ticket_class text PRIMARY KEY CHECK (btrim(ticket_class) <> '')
);
CREATE TABLE IF NOT EXISTS railway.ticket_types (
    ticket_type text PRIMARY KEY CHECK (btrim(ticket_type) <> '')
);
CREATE TABLE IF NOT EXISTS railway.journey_statuses (
    journey_status text PRIMARY KEY CHECK (btrim(journey_status) <> '')
);
CREATE TABLE IF NOT EXISTS railway.refund_statuses (
    refund_request text PRIMARY KEY CHECK (btrim(refund_request) <> '')
);
CREATE TABLE IF NOT EXISTS railway.delay_reasons (
    reason_for_delay text PRIMARY KEY CHECK (btrim(reason_for_delay) <> '')
);

CREATE TABLE IF NOT EXISTS railway.transactions (
    transaction_id text PRIMARY KEY CHECK (btrim(transaction_id) <> ''),
    purchase_date date NOT NULL,purchase_time time NOT NULL,
    purchase_type text NOT NULL REFERENCES railway.purchase_types,
    payment_method text NOT NULL REFERENCES railway.payment_methods,
    railcard text NOT NULL REFERENCES railway.railcards,
    ticket_class text NOT NULL REFERENCES railway.ticket_classes,
    ticket_type text NOT NULL REFERENCES railway.ticket_types,
    price numeric(10, 2) NOT NULL CHECK (price >= 0),
    departure_station text NOT NULL REFERENCES railway.stations (station_name),
    arrival_destination text NOT NULL REFERENCES railway.stations (station_name),
    journey_date date NOT NULL,departure_time time NOT NULL,
    arrival_time time NOT NULL,actual_arrival_time time,
    journey_status text NOT NULL REFERENCES railway.journey_statuses,
    reason_for_delay text REFERENCES railway.delay_reasons,
    refund_request text NOT NULL REFERENCES railway.refund_statuses
);

CREATE OR REPLACE PROCEDURE railway.load_railway_data()
LANGUAGE plpgsql
AS $procedure$
BEGIN
    INSERT INTO railway.stations (station_name)
    SELECT DISTINCT btrim(station_name)
    FROM (
        SELECT departure_station AS station_name
        FROM railway.stg_railway_csv
        UNION ALL
        SELECT arrival_destination
        FROM railway.stg_railway_csv
    ) AS station_values
    WHERE nullif(btrim(station_name), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.purchase_types (purchase_type)
    SELECT DISTINCT btrim(purchase_type)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(purchase_type), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.payment_methods (payment_method)
    SELECT DISTINCT btrim(payment_method)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(payment_method), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.railcards (railcard)
    SELECT DISTINCT btrim(railcard)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(railcard), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.ticket_classes (ticket_class)
    SELECT DISTINCT btrim(ticket_class)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(ticket_class), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.ticket_types (ticket_type)
    SELECT DISTINCT btrim(ticket_type)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(ticket_type), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.journey_statuses (journey_status)
    SELECT DISTINCT btrim(journey_status)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(journey_status), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.refund_statuses (refund_request)
    SELECT DISTINCT btrim(refund_request)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(refund_request), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.delay_reasons (reason_for_delay)
    SELECT DISTINCT btrim(reason_for_delay)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(reason_for_delay), '') IS NOT NULL
    ON CONFLICT DO NOTHING;

    INSERT INTO railway.transactions (
        transaction_id, purchase_date, purchase_time, purchase_type, payment_method,
        railcard, ticket_class, ticket_type, price, departure_station,
        arrival_destination, journey_date, departure_time, arrival_time,
        actual_arrival_time, journey_status, reason_for_delay, refund_request
    )
    SELECT
        btrim(transaction_id),
        btrim(date_of_purchase)::date,
        btrim(time_of_purchase)::time,
        btrim(purchase_type),
        btrim(payment_method),
        btrim(railcard),
        btrim(ticket_class),
        btrim(ticket_type),
        btrim(price)::numeric(10, 2),
        btrim(departure_station),
        btrim(arrival_destination),
        btrim(date_of_journey)::date,
        btrim(departure_time)::time,
        btrim(arrival_time)::time,
        nullif(btrim(actual_arrival_time), '')::time,
        btrim(journey_status),
        nullif(btrim(reason_for_delay), ''),
        btrim(refund_request)
    FROM railway.stg_railway_csv
    WHERE nullif(btrim(transaction_id), '') IS NOT NULL
    ON CONFLICT (transaction_id) DO UPDATE SET
        purchase_date = EXCLUDED.purchase_date,
        purchase_time = EXCLUDED.purchase_time,
        purchase_type = EXCLUDED.purchase_type,
        payment_method = EXCLUDED.payment_method,
        railcard = EXCLUDED.railcard,
        ticket_class = EXCLUDED.ticket_class,
        ticket_type = EXCLUDED.ticket_type,
        price = EXCLUDED.price,
        departure_station = EXCLUDED.departure_station,
        arrival_destination = EXCLUDED.arrival_destination,
        journey_date = EXCLUDED.journey_date,
        departure_time = EXCLUDED.departure_time,
        arrival_time = EXCLUDED.arrival_time,
        actual_arrival_time = EXCLUDED.actual_arrival_time,
        journey_status = EXCLUDED.journey_status,
        reason_for_delay = EXCLUDED.reason_for_delay,
        refund_request = EXCLUDED.refund_request;
END;
$procedure$;

--------------------------
-- Load railway.csv into the staging table before calling this procedure.
CALL railway.load_railway_data();

-------------------------------
CREATE INDEX IF NOT EXISTS idx_transactions_purchase_date
    ON railway.transactions (purchase_date);
CREATE INDEX IF NOT EXISTS idx_transactions_journey_date
    ON railway.transactions (journey_date);
CREATE INDEX IF NOT EXISTS idx_transactions_route
    ON railway.transactions (departure_station, arrival_destination);
CREATE INDEX IF NOT EXISTS idx_transactions_status_journey_date
    ON railway.transactions (journey_status, journey_date);
CREATE INDEX IF NOT EXISTS idx_transactions_payment_purchase_date
    ON railway.transactions (payment_method, purchase_date);
CREATE INDEX IF NOT EXISTS idx_transactions_refund
    ON railway.transactions (refund_request);

CREATE OR REPLACE VIEW railway.v_transaction_detail AS
SELECT
    t.transaction_id,
    t.purchase_date,
    t.purchase_time,
    t.purchase_type,
    t.payment_method,
    t.railcard,
    t.ticket_class,
    t.ticket_type,
    t.price,
    t.departure_station,
    t.arrival_destination,
    t.journey_date,
    t.departure_time,
    t.arrival_time,
    t.actual_arrival_time,
    t.journey_status,
    t.reason_for_delay,
    t.refund_request,
    CASE
        WHEN t.journey_status = 'Delayed' AND t.actual_arrival_time IS NOT NULL
        THEN greatest(
            0,
            ceil(extract(epoch FROM (
                (t.actual_arrival_time - t.arrival_time)
                + CASE
                    WHEN t.actual_arrival_time < t.arrival_time THEN interval '24 hours'
                    ELSE interval '0 hours'
                  END
            )) / 60)::integer
        )
        ELSE NULL
    END AS delay_minutes
FROM railway.transactions AS t;

---------------------------------------
CREATE OR REPLACE VIEW railway.v_monthly_sales AS
SELECT
    date_trunc('month', purchase_date)::date AS purchase_month,
    count(*) AS transaction_count,
    sum(price) AS gross_revenue,
    round(avg(price), 2) AS average_ticket_price,
    count(*) FILTER (WHERE refund_request = 'Yes') AS refund_requests
FROM railway.transactions
GROUP BY date_trunc('month', purchase_date)::date;

CREATE OR REPLACE VIEW railway.v_route_performance AS
SELECT
    departure_station,
    arrival_destination,
    count(*) AS journey_count,
    sum(price) AS ticket_revenue,
    count(*) FILTER (WHERE journey_status = 'On Time') AS on_time_count,
    count(*) FILTER (WHERE journey_status = 'Delayed') AS delayed_count,
    count(*) FILTER (WHERE journey_status = 'Cancelled') AS cancelled_count,
    round(
        100.0 * count(*) FILTER (WHERE journey_status = 'On Time')
        / nullif(count(*), 0),
        2
    ) AS on_time_percentage,
    round(avg(delay_minutes), 1) AS average_delay_minutes
FROM railway.v_transaction_detail
GROUP BY departure_station, arrival_destination;

CREATE OR REPLACE VIEW railway.v_delay_reason_summary AS
SELECT
    CASE lower(btrim(reason_for_delay))
        WHEN 'signal failure' THEN 'Signal failure'
        WHEN 'weather' THEN 'Weather conditions'
        WHEN 'weather conditions' THEN 'Weather conditions'
        WHEN 'staffing' THEN 'Staffing'
        WHEN 'staff shortage' THEN 'Staffing'
        WHEN 'technical issue' THEN 'Technical issue'
        WHEN 'traffic' THEN 'Traffic'
        ELSE coalesce(reason_for_delay, 'Not provided')
    END AS delay_reason,
    count(*) AS delayed_journeys,
    round(avg(delay_minutes), 1) AS average_delay_minutes
FROM railway.v_transaction_detail
WHERE journey_status = 'Delayed'
GROUP BY
    CASE lower(btrim(reason_for_delay))
        WHEN 'signal failure' THEN 'Signal failure'
        WHEN 'weather' THEN 'Weather conditions'
        WHEN 'weather conditions' THEN 'Weather conditions'
        WHEN 'staffing' THEN 'Staffing'
        WHEN 'staff shortage' THEN 'Staffing'
        WHEN 'technical issue' THEN 'Technical issue'
        WHEN 'traffic' THEN 'Traffic'
        ELSE coalesce(reason_for_delay, 'Not provided')
    END;

CREATE OR REPLACE VIEW railway.v_sales_by_payment_method AS
SELECT
    payment_method,
    count(*) AS transaction_count,
    sum(price) AS gross_revenue,
    round(avg(price), 2) AS average_ticket_price
FROM railway.transactions
GROUP BY payment_method;

CREATE OR REPLACE VIEW railway.v_refund_summary AS
SELECT
    refund_request,
    count(*) AS transaction_count,
    sum(price) AS ticket_value
FROM railway.transactions
GROUP BY refund_request;

-----------------------------
SELECT 'staging rows' AS metric, count(*)::bigint AS value
FROM railway.stg_railway_csv
UNION ALL
SELECT 'loaded transactions', count(*)::bigint
FROM railway.transactions
UNION ALL
SELECT
    'duplicate source transaction IDs',
    (count(*) - count(DISTINCT btrim(transaction_id)))::bigint
FROM railway.stg_railway_csv
WHERE nullif(btrim(transaction_id), '') IS NOT NULL
UNION ALL
SELECT 'source transactions not loaded', count(*)::bigint
FROM railway.stg_railway_csv AS s
LEFT JOIN railway.transactions AS t
    ON t.transaction_id = btrim(s.transaction_id)
WHERE nullif(btrim(s.transaction_id), '') IS NOT NULL
  AND t.transaction_id IS NULL
UNION ALL
SELECT 'transactions missing actual arrival times', count(*)::bigint
FROM railway.transactions
WHERE actual_arrival_time IS NULL
UNION ALL
SELECT 'delayed without actual arrival', count(*)::bigint
FROM railway.transactions
WHERE journey_status = 'Delayed'
  AND actual_arrival_time IS NULL
UNION ALL
SELECT 'delayed without reason', count(*)::bigint
FROM railway.transactions
WHERE journey_status = 'Delayed'
  AND nullif(btrim(reason_for_delay), '') IS NULL;

SELECT s.transaction_id
FROM railway.stg_railway_csv AS s
LEFT JOIN railway.transactions AS t
    ON t.transaction_id = btrim(s.transaction_id)
WHERE nullif(btrim(s.transaction_id), '') IS NOT NULL
  AND t.transaction_id IS NULL
LIMIT 100;

-- Overall KPIs:
SELECT
    count(*) AS total_transactions,
    sum(price) AS gross_ticket_revenue,
    round(avg(price), 2) AS average_ticket_price,
    round(100.0 * count(*) FILTER (WHERE journey_status = 'On Time') / nullif(count(*), 0), 2) AS on_time_pct,
    round(100.0 * count(*) FILTER (WHERE journey_status = 'Delayed') / nullif(count(*), 0), 2) AS delayed_pct,
    round(100.0 * count(*) FILTER (WHERE journey_status = 'Cancelled') / nullif(count(*), 0), 2) AS cancelled_pct,
    count(*) FILTER (WHERE refund_request = 'Yes') AS refund_requests
FROM railway.transactions;

-- Monthly ticket sales:
SELECT * FROM railway.v_monthly_sales ORDER BY purchase_month;

-- Sales by purchase channel:
SELECT purchase_type, count(*) AS transactions, sum(price) AS revenue
FROM railway.transactions
GROUP BY purchase_type
ORDER BY revenue DESC;

-- Sales by ticket class and ticket type:
SELECT ticket_class, ticket_type, count(*) AS transactions, sum(price) AS revenue
FROM railway.transactions
GROUP BY ticket_class, ticket_type
ORDER BY revenue DESC;

-- Performance by railcard:
SELECT railcard, count(*) AS transactions, sum(price) AS revenue, round(avg(price), 2) AS average_fare
FROM railway.transactions
GROUP BY railcard
ORDER BY transactions DESC;

-- Daily journey status:
SELECT
    journey_date,
    count(*) AS total_journeys,
    count(*) FILTER (WHERE journey_status = 'On Time') AS on_time,
    count(*) FILTER (WHERE journey_status = 'Delayed') AS delayed,
    count(*) FILTER (WHERE journey_status = 'Cancelled') AS cancelled
FROM railway.transactions
GROUP BY journey_date
ORDER BY journey_date;

-- Refund requests by route:
SELECT
    departure_station,
    arrival_destination,
    count(*) FILTER (WHERE refund_request = 'Yes') AS refund_requests,
    count(*) AS transactions,
    sum(price) FILTER (WHERE refund_request = 'Yes') AS requested_refund_value
FROM railway.transactions
GROUP BY departure_station, arrival_destination
HAVING count(*) FILTER (WHERE refund_request = 'Yes') > 0
ORDER BY refund_requests DESC, requested_refund_value DESC;

-- 10) Additional operational and commercial analysis

-- Busiest routes by transaction count (the CSV has no passenger-count field):
SELECT *
FROM railway.v_route_performance
ORDER BY journey_count DESC
LIMIT 20;

-- Routes with the lowest punctuality (inspect journey_count alongside the rate):
SELECT
    departure_station,
    arrival_destination,
    journey_count,
    on_time_percentage,
    delayed_count,
    cancelled_count,
    average_delay_minutes
FROM railway.v_route_performance
ORDER BY on_time_percentage ASC NULLS LAST, journey_count DESC
LIMIT 20;

-- Delay causes after grouping spelling/case variants:
SELECT *
FROM railway.v_delay_reason_summary
ORDER BY delayed_journeys DESC, average_delay_minutes DESC NULLS LAST;

-- Revenue and average fare by payment method:
SELECT *
FROM railway.v_sales_by_payment_method
ORDER BY gross_revenue DESC;

-- Monthly revenue trend and change from the previous month:
SELECT
    purchase_month,
    gross_revenue,
    lag(gross_revenue) OVER (ORDER BY purchase_month) AS previous_month_revenue,
    gross_revenue - lag(gross_revenue) OVER (ORDER BY purchase_month) AS revenue_change
FROM railway.v_monthly_sales
ORDER BY purchase_month;

-- Journey volume and service outcomes by day of week:
SELECT
    extract(isodow FROM journey_date)::integer AS weekday_number,
    trim(to_char(journey_date, 'FMDay')) AS weekday_name,
    count(*) AS journeys,
    count(*) FILTER (WHERE journey_status = 'On Time') AS on_time,
    count(*) FILTER (WHERE journey_status = 'Delayed') AS delayed,
    count(*) FILTER (WHERE journey_status = 'Cancelled') AS cancelled,
    round(
        100.0 * count(*) FILTER (WHERE journey_status = 'On Time')
        / nullif(count(*), 0),
        2
    ) AS on_time_percentage
FROM railway.transactions
GROUP BY
    extract(isodow FROM journey_date)::integer,
    trim(to_char(journey_date, 'FMDay'))
ORDER BY weekday_number;

-- Journey volume and delay rate by scheduled departure hour:
SELECT
    extract(hour FROM departure_time)::integer AS departure_hour,
    count(*) AS journeys,
    count(*) FILTER (WHERE journey_status = 'Delayed') AS delayed,
    count(*) FILTER (WHERE journey_status = 'Cancelled') AS cancelled,
    round(
        100.0 * count(*) FILTER (WHERE journey_status = 'Delayed')
        / nullif(count(*), 0),
        2
    ) AS delayed_percentage
FROM railway.transactions
GROUP BY extract(hour FROM departure_time)::integer
ORDER BY departure_hour;

-- How far in advance tickets were purchased:
SELECT
    CASE
        WHEN journey_date - purchase_date < 0 THEN 'Invalid: purchased after journey'
        WHEN journey_date - purchase_date = 0 THEN 'Same day'
        WHEN journey_date - purchase_date <= 7 THEN '1-7 days'
        WHEN journey_date - purchase_date <= 30 THEN '8-30 days'
        ELSE '31+ days'
    END AS booking_lead_time,
    count(*) AS transactions,
    round(avg(price), 2) AS average_ticket_price,
    sum(price) AS ticket_revenue
FROM railway.transactions
GROUP BY
    CASE
        WHEN journey_date - purchase_date < 0 THEN 'Invalid: purchased after journey'
        WHEN journey_date - purchase_date = 0 THEN 'Same day'
        WHEN journey_date - purchase_date <= 7 THEN '1-7 days'
        WHEN journey_date - purchase_date <= 30 THEN '8-30 days'
        ELSE '31+ days'
    END
ORDER BY min(journey_date - purchase_date);

-- Fare range and median by ticket class and type:
SELECT
    ticket_class,
    ticket_type,
    count(*) AS tickets_sold,
    min(price) AS minimum_fare,
    round(avg(price), 2) AS average_fare,
    round((percentile_cont(0.5) WITHIN GROUP (ORDER BY price))::numeric, 2) AS median_fare,
    max(price) AS maximum_fare
FROM railway.transactions
GROUP BY ticket_class, ticket_type
ORDER BY ticket_class, ticket_type;

-- Refund requests by ticket class and payment method:
SELECT
    ticket_class,
    payment_method,
    count(*) FILTER (WHERE refund_request = 'Yes') AS refund_requests,
    count(*) AS total_transactions,
    sum(price) FILTER (WHERE refund_request = 'Yes') AS requested_ticket_value
FROM railway.transactions
GROUP BY ticket_class, payment_method
ORDER BY refund_requests DESC, requested_ticket_value DESC NULLS LAST;

-- Top 1% of recorded fares (exploratory high-fare review, not an error rule):
WITH fare_cutoff AS (
    SELECT percentile_cont(0.99) WITHIN GROUP (ORDER BY price) AS p99
    FROM railway.transactions
)
SELECT
    t.transaction_id,
    t.purchase_date,
    t.departure_station,
    t.arrival_destination,
    t.ticket_class,
    t.ticket_type,
    t.price
FROM railway.transactions AS t
CROSS JOIN fare_cutoff AS f
WHERE t.price >= f.p99
ORDER BY t.price DESC
LIMIT 100;

-- Data quality: delayed trips without an actual arrival time or delay reason:
SELECT
    count(*) FILTER (WHERE actual_arrival_time IS NULL) AS delayed_without_actual_arrival,
    count(*) FILTER (WHERE nullif(btrim(reason_for_delay), '') IS NULL) AS delayed_without_reason
FROM railway.transactions
WHERE journey_status = 'Delayed';
