CREATE OR REPLACE FUNCTION set_updated_at()
       RETURNS TRIGGER
       LANGUAGE plpgsql
       AS $func$
       BEGIN
       NEW.updated_at = CURRENT_TIMESTAMP;
                      RETURN NEW;
END;
$func$@@

CREATE TABLE trips (
                       trip_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                       trip_name VARCHAR(100) NOT NULL,
                       destination VARCHAR(100),
                       departure_date DATE,
                       return_date DATE,
                       departure_location VARCHAR(100),
                       transportation VARCHAR(100),
                       accommodation_name VARCHAR(200),
                       accommodation_address VARCHAR(255),
                       budget INTEGER CHECK (budget >= 0),
                       status VARCHAR(20) NOT NULL DEFAULT 'PLANNED',
                       notes TEXT,
                       created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

                       CONSTRAINT chk_trips_status
                           CHECK (status IN ('PLANNED', 'IN_PROGRESS', 'DONE')),

                       CONSTRAINT chk_trips_dates
                           CHECK (
                               return_date IS NULL
                                   OR departure_date IS NULL
                                   OR return_date >= departure_date
                               )
);

CREATE TABLE events (
                        event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                        event_name VARCHAR(200) NOT NULL,
                        artist_name VARCHAR(100),
                        event_type VARCHAR(50) NOT NULL DEFAULT 'OTHER',
                        venue VARCHAR(200),
                        address VARCHAR(255),
                        start_date DATE,
                        end_date DATE,
                        official_url TEXT,
                        description TEXT,
                        image_path VARCHAR(255),
                        created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

                        CONSTRAINT chk_events_type
                            CHECK (event_type IN (
                                                  'LIVE',
                                                  'COLLAB_CAFE',
                                                  'EXHIBITION',
                                                  'POPUP_STORE',
                                                  'OTHER'
                                )),

                        CONSTRAINT chk_events_dates
                            CHECK (
                                end_date IS NULL
                                    OR start_date IS NULL
                                    OR end_date >= start_date
                                )
);

CREATE TABLE trip_events (
                             trip_event_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                             trip_id BIGINT NOT NULL REFERENCES trips(trip_id) ON DELETE CASCADE,
                             event_id BIGINT NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
                             visit_order INTEGER,
                             notes TEXT,

                             CONSTRAINT uq_trip_events UNIQUE (trip_id, event_id)
);

CREATE TABLE expenses (
                          expense_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                          trip_id BIGINT NOT NULL REFERENCES trips(trip_id) ON DELETE CASCADE,
                          event_id BIGINT REFERENCES events(event_id) ON DELETE SET NULL,
                          category VARCHAR(50) NOT NULL DEFAULT 'OTHER',
                          description VARCHAR(200),
                          planned_amount INTEGER CHECK (planned_amount >= 0),
                          actual_amount INTEGER CHECK (actual_amount >= 0),
                          payment_date DATE,
                          payment_method VARCHAR(50),
                          notes TEXT,
                          created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

                          CONSTRAINT chk_expenses_category
                              CHECK (category IN (
                                                  'TRANSPORTATION',
                                                  'ACCOMMODATION',
                                                  'FOOD',
                                                  'TICKET',
                                                  'OTHER'
                                  ))
);

CREATE TABLE goods (
                       good_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                       event_id BIGINT NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
                       goods_name VARCHAR(200) NOT NULL,
                       category VARCHAR(50) NOT NULL DEFAULT 'OTHER',
                       price INTEGER CHECK (price >= 0),
                       desired_quantity INTEGER NOT NULL DEFAULT 0
                           CHECK (desired_quantity >= 0),
                       limit_per_person INTEGER CHECK (limit_per_person > 0),
                       is_sold_out BOOLEAN NOT NULL DEFAULT FALSE,
                       image_path VARCHAR(255),
                       product_code VARCHAR(100),
                       notes TEXT,
                       created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

                       CONSTRAINT chk_goods_category
                           CHECK (category IN (
                                               'ACRYLIC_STAND',
                                               'CAN_BADGE',
                                               'CLEAR_FILE',
                                               'KEYCHAIN',
                                               'OTHER'
                               ))
);

CREATE TABLE purchases (
                           purchase_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                           trip_id BIGINT REFERENCES trips(trip_id) ON DELETE SET NULL,
                           event_id BIGINT REFERENCES events(event_id) ON DELETE SET NULL,
                           purchased_at TIMESTAMPTZ,
                           shop_name VARCHAR(200),
                           notes TEXT,
                           created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                           updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE purchase_items (
                                purchase_item_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                                purchase_id BIGINT NOT NULL
                                    REFERENCES purchases(purchase_id) ON DELETE CASCADE,
                                good_id BIGINT NOT NULL
                                    REFERENCES goods(good_id) ON DELETE RESTRICT,
                                quantity INTEGER NOT NULL CHECK (quantity > 0),
                                unit_price INTEGER NOT NULL CHECK (unit_price >= 0),

                                CONSTRAINT uq_purchase_items UNIQUE (purchase_id, good_id)
);

CREATE TABLE memories (
                          memory_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                          trip_id BIGINT NOT NULL REFERENCES trips(trip_id) ON DELETE CASCADE,
                          event_id BIGINT NOT NULL REFERENCES events(event_id) ON DELETE CASCADE,
                          participation_date DATE NOT NULL,
                          satisfaction INTEGER CHECK (satisfaction BETWEEN 1 AND 5),
                          impression TEXT,
                          highlight TEXT,
                          created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

                          CONSTRAINT uq_memories
                              UNIQUE (trip_id, event_id, participation_date)
);

CREATE TABLE photos (
                        photo_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
                        memory_id BIGINT NOT NULL
                            REFERENCES memories(memory_id) ON DELETE CASCADE,
                        file_name VARCHAR(255) NOT NULL,
                        file_path VARCHAR(500) NOT NULL,
                        caption VARCHAR(255),
                        display_order INTEGER NOT NULL DEFAULT 0,
                        uploaded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER trg_trips_updated_at
    BEFORE UPDATE ON trips
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_events_updated_at
    BEFORE UPDATE ON events
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_expenses_updated_at
    BEFORE UPDATE ON expenses
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_goods_updated_at
    BEFORE UPDATE ON goods
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_purchases_updated_at
    BEFORE UPDATE ON purchases
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_memories_updated_at
    BEFORE UPDATE ON memories
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE INDEX idx_events_artist_name
    ON events (artist_name);

CREATE INDEX idx_trip_events_event_id
    ON trip_events (event_id);

CREATE INDEX idx_expenses_trip_id
    ON expenses (trip_id);

CREATE INDEX idx_expenses_event_id
    ON expenses (event_id);

CREATE INDEX idx_goods_event_id
    ON goods (event_id);

CREATE INDEX idx_purchases_trip_id
    ON purchases (trip_id);

CREATE INDEX idx_purchases_event_id
    ON purchases (event_id);

CREATE INDEX idx_purchase_items_good_id
    ON purchase_items (good_id);

CREATE INDEX idx_memories_event_id
    ON memories (event_id);

CREATE INDEX idx_photos_memory_id
    ON photos (memory_id, display_order);