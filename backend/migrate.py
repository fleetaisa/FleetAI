import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()
DATABASE_URL = os.getenv("DATABASE_URL")

ddl_script = """
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS postgis;

DO $$ BEGIN
    CREATE TYPE user_role AS ENUM ('admin', 'manager', 'driver', 'dispatcher');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE shift_status_type AS ENUM ('off_duty', 'on_duty', 'in_transit', 'break');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE vehicle_status AS ENUM ('available', 'in_transit', 'maintenance', 'decommissioned');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE shipment_priority AS ENUM ('standard', 'priority_bullet');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE shipment_status AS ENUM ('draft', 'assigned', 'picked_up', 'in_transit', 'delivered', 'failed', 'delayed', 'cancelled');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE stop_category AS ENUM ('warehouse', 'store', 'customer', 'cod_customer');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

CREATE OR REPLACE FUNCTION trigger_set_timestamp()
RETURNS TRIGGER AS $$
BEGIN
NEW.updated_at = NOW();
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE IF NOT EXISTS users (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
email VARCHAR(255) UNIQUE NOT NULL,
password_hash VARCHAR(255) NOT NULL,
full_name VARCHAR(150) NOT NULL,
phone_number VARCHAR(20) UNIQUE NOT NULL,
role user_role NOT NULL,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMPTZ DEFAULT NOW(),
updated_at TIMESTAMPTZ DEFAULT NOW(),
deleted_at TIMESTAMPTZ NULL
);

DO $$ BEGIN
    CREATE TRIGGER set_timestamp_users BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

CREATE TABLE IF NOT EXISTS drivers (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
user_id UUID UNIQUE REFERENCES users(id) ON DELETE RESTRICT,
shift_status shift_status_type DEFAULT 'off_duty',
is_on_return_trip BOOLEAN DEFAULT FALSE,
current_location GEOGRAPHY(POINT, 4326),
current_heading NUMERIC(5,2) CHECK (current_heading >= 0.00 AND current_heading <= 360.00),
last_ping_at TIMESTAMPTZ NULL,
updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_drivers_loc ON drivers USING GIST(current_location);

CREATE TABLE IF NOT EXISTS vehicles (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
license_plate VARCHAR(30) UNIQUE NOT NULL,
vin VARCHAR(17) UNIQUE NOT NULL,
make VARCHAR(50) NOT NULL,
model VARCHAR(50) NOT NULL,
year INT NOT NULL,
status vehicle_status DEFAULT 'available',
created_at TIMESTAMPTZ DEFAULT NOW(),
updated_at TIMESTAMPTZ DEFAULT NOW(),
deleted_at TIMESTAMPTZ NULL
);

CREATE TABLE IF NOT EXISTS vehicle_telemetry (
id BIGSERIAL,
driver_id UUID REFERENCES drivers(id) ON DELETE CASCADE,
vehicle_id UUID REFERENCES vehicles(id) ON DELETE CASCADE,
location GEOGRAPHY(POINT, 4326),
speed_kmh NUMERIC(5,2) DEFAULT 0.00,
heading_degrees NUMERIC(5,2) NULL,
recorded_at TIMESTAMPTZ NOT NULL,
PRIMARY KEY (id, recorded_at)
) PARTITION BY RANGE (recorded_at);

CREATE INDEX IF NOT EXISTS idx_telemetry_loc ON vehicle_telemetry USING GIST(location);

CREATE TABLE IF NOT EXISTS shipments (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
logestechs_order_id VARCHAR(100) UNIQUE NULL,
tracking_number VARCHAR(100) UNIQUE NOT NULL,
barcode VARCHAR(100) UNIQUE NULL,
saudi_short_code VARCHAR(15) NULL,
priority shipment_priority DEFAULT 'standard',
status shipment_status DEFAULT 'draft',
pickup_address TEXT NOT NULL,
delivery_address TEXT NOT NULL,
pickup_geom GEOMETRY(Point, 4326) NOT NULL,
delivery_geom GEOMETRY(Point, 4326) NOT NULL,
assigned_driver_id UUID REFERENCES drivers(id) ON DELETE RESTRICT NULL,
committed_delivery_window_end TIMESTAMPTZ NOT NULL,
stop_type stop_category DEFAULT 'customer',
estimated_stop_duration_min INT DEFAULT 4,
delivery_duration_sec INT NULL,
cod_amount NUMERIC(10,2) DEFAULT 0.00,
logestechs_metadata JSONB DEFAULT '{}',
created_at TIMESTAMPTZ DEFAULT NOW(),
updated_at TIMESTAMPTZ DEFAULT NOW(),
deleted_at TIMESTAMPTZ NULL
);

DO $$ BEGIN
    CREATE TRIGGER set_timestamp_shipments BEFORE UPDATE ON shipments FOR EACH ROW EXECUTE FUNCTION trigger_set_timestamp();
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

CREATE INDEX IF NOT EXISTS idx_shipments_pickup_geom ON shipments USING GIST(pickup_geom);
CREATE INDEX IF NOT EXISTS idx_shipments_delivery_geom ON shipments USING GIST(delivery_geom);
CREATE INDEX IF NOT EXISTS idx_shipments_short_code ON shipments(saudi_short_code);
CREATE INDEX IF NOT EXISTS idx_shipments_dispatch ON shipments(status, priority, assigned_driver_id);
CREATE INDEX IF NOT EXISTS idx_shipments_metadata_gin ON shipments USING GIN(logestechs_metadata);

CREATE TABLE IF NOT EXISTS logestechs_payload_logs (
id UUID DEFAULT uuid_generate_v4(),
shipment_id UUID REFERENCES shipments(id) ON DELETE CASCADE,
event_type VARCHAR(50) NOT NULL,
raw_payload JSONB NOT NULL,
response_code INT NOT NULL,
created_at TIMESTAMPTZ DEFAULT NOW(),
PRIMARY KEY (id, created_at)
) PARTITION BY RANGE (created_at);

CREATE INDEX IF NOT EXISTS idx_logestechs_json ON logestechs_payload_logs USING GIN(raw_payload);

CREATE TABLE IF NOT EXISTS mission_plans (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
driver_id UUID NOT NULL REFERENCES drivers(id) ON DELETE CASCADE,
total_stops INT DEFAULT 0,
estimated_total_time_min NUMERIC(6,2) DEFAULT 0.00,
is_active BOOLEAN DEFAULT TRUE,
created_at TIMESTAMPTZ DEFAULT NOW(),
updated_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS mission_plan_stops (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
mission_plan_id UUID NOT NULL REFERENCES mission_plans(id) ON DELETE CASCADE,
shipment_id UUID NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
stop_sequence INT NOT NULL,
stop_type stop_category NOT NULL,
allocated_stop_duration_min INT NOT NULL,
expected_arrival TIMESTAMPTZ NOT NULL,
expected_departure TIMESTAMPTZ NOT NULL,
is_completed BOOLEAN DEFAULT FALSE,
completed_at TIMESTAMPTZ NULL
);

CREATE INDEX IF NOT EXISTS idx_mission_stops_seq ON mission_plan_stops(mission_plan_id, stop_sequence);

CREATE TABLE IF NOT EXISTS ai_decision_logs (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
shipment_id UUID REFERENCES shipments(id) ON DELETE SET NULL,
assigned_driver_id UUID REFERENCES drivers(id) ON DELETE SET NULL,
decision_type VARCHAR(100) NOT NULL,
decision_reason TEXT NOT NULL,
deliveries_gained INT NOT NULL,
time_added_minutes NUMERIC(5,2) NOT NULL,
created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS historical_delivery_metrics (
id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
driver_id UUID REFERENCES drivers(id) ON DELETE SET NULL,
shipment_id UUID REFERENCES shipments(id) ON DELETE SET NULL,
district_name VARCHAR(100) NOT NULL,
actual_travel_time_min NUMERIC(6,2) NOT NULL,
actual_stop_duration_min NUMERIC(6,2) NOT NULL,
traffic_density_level VARCHAR(50) NOT NULL,
recorded_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE shipments ENABLE ROW LEVEL SECURITY;
ALTER TABLE mission_plans ENABLE ROW LEVEL SECURITY;
"""

def main():
    if not DATABASE_URL:
        print("DATABASE_URL not found in .env")
        return

    print("Connecting to the database...")
    try:
        conn = psycopg2.connect(DATABASE_URL)
        conn.autocommit = True
        cur = conn.cursor()
        print("Executing DDL script...")
        cur.execute(ddl_script)
        print("DDL script executed successfully.")
        
        print("\\n--- Verifying Tables and Types ---")
        cur.execute("SELECT table_name FROM information_schema.tables WHERE table_schema = 'public';")
        tables = [r[0] for r in cur.fetchall()]
        print(f"Tables in public schema: {tables}")
        
        cur.execute("SELECT extname FROM pg_extension;")
        extensions = [r[0] for r in cur.fetchall()]
        print(f"Extensions installed: {extensions}")
        if 'postgis' in extensions:
            print("PostGIS is installed.")
        else:
            print("PostGIS is NOT installed.")
            
        print("\\n--- Triggers Verification ---")
        cur.execute("SELECT trigger_name, event_object_table FROM information_schema.triggers WHERE event_object_schema = 'public';")
        triggers = cur.fetchall()
        for t in triggers:
            print(f"Trigger {t[0]} on table {t[1]}")

        cur.close()
        conn.close()
    except Exception as e:
        print(f"Error: {e}")

if __name__ == "__main__":
    main()
