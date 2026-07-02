DROP TABLE IF EXISTS route_kpis CASCADE;
DROP TABLE IF EXISTS weather CASCADE;
DROP TABLE IF EXISTS flights CASCADE;
DROP TABLE IF EXISTS airlines CASCADE;
DROP TABLE IF EXISTS airports CASCADE;

CREATE TABLE airports (
    code VARCHAR(4) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    city TEXT NOT NULL,
    lat  DOUBLE PRECISION NOT NULL,
    lon  DOUBLE PRECISION NOT NULL
);

CREATE TABLE airlines (
    code VARCHAR(3) PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE flights (
    flight_id       BIGSERIAL PRIMARY KEY,
    tail_number     VARCHAR(10),                          -- nullable: some DOT rows lack it
    airline_code    VARCHAR(3) REFERENCES airlines(code),
    origin          VARCHAR(4) REFERENCES airports(code),
    destination     VARCHAR(4) REFERENCES airports(code),
    scheduled_dep   TIMESTAMP NOT NULL,
    actual_dep      TIMESTAMP,                            -- nullable: cancellations
    scheduled_arr   TIMESTAMP NOT NULL,
    actual_arr      TIMESTAMP,                            -- nullable: cancellations
    delay_minutes   INTEGER,                              -- nullable: cancellations
    rotation_position INTEGER,                            -- nullable: computed later in ETL
    status          TEXT
);

CREATE TABLE weather (
    airport_code VARCHAR(4) REFERENCES airports(code),
    timestamp    TIMESTAMP NOT NULL,
    condition    TEXT,
    wind_speed   DOUBLE PRECISION,
    precip       DOUBLE PRECISION,
    visibility   DOUBLE PRECISION,
    PRIMARY KEY (airport_code, timestamp)                 -- composite key
);

CREATE TABLE route_kpis (
    origin                 VARCHAR(4) REFERENCES airports(code),
    destination            VARCHAR(4) REFERENCES airports(code),
    computed_date          DATE NOT NULL,
    avg_delay              DOUBLE PRECISION,
    on_time_pct            DOUBLE PRECISION,
    flight_count           INTEGER,
    weather_exposure_score DOUBLE PRECISION,
    PRIMARY KEY (origin, destination, computed_date)
);

-- Indexes for the queries we'll run constantly
CREATE INDEX idx_flights_route     ON flights (origin, destination);
CREATE INDEX idx_flights_sched_dep ON flights (scheduled_dep);
CREATE INDEX idx_flights_tail      ON flights (tail_number);